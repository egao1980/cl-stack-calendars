(in-package #:cl-stack-calendars)

;;;; Shared tables: a hash table behind an atomic reference (atomic-protocol),
;;;; copied on write. A published hash table is never modified, so readers
;;;; need no lock on any Lisp; a writer whose copy lost a race copies again.
;;;; Meant for small tables that are read often and written rarely: the
;;;; caches and registries of this system.

(defstruct (shared-table (:constructor %make-shared-table (ref))
                         (:copier nil))
  (ref nil :read-only t))

(defun make-shared-table (&key (test 'eql))
  "A new, empty SHARED-TABLE whose keys compare with TEST."
  (%make-shared-table
   (stack-atomic:make-atomic-reference :value (make-hash-table :test test))))

(defun shared-table-snapshot (table)
  "TABLE's current hash table. Never modified once published: read it only."
  (stack-atomic:atomic-reference-value (shared-table-ref table)))

(defun shared-get (key table &optional default)
  "GETHASH of KEY in TABLE's current hash table."
  (gethash key (shared-table-snapshot table) default))

(defun shared-count (table)
  (hash-table-count (shared-table-snapshot table)))

(defun shared-keys (table)
  (loop for key being the hash-keys of (shared-table-snapshot table) collect key))

(defun %copy-hash-table (old)
  (let ((new (make-hash-table :test (hash-table-test old)
                              :size (1+ (hash-table-count old)))))
    (maphash (lambda (k v) (setf (gethash k new) v)) old)
    new))

(defun %shared-update (table function)
  "Publish (FUNCALL FUNCTION old-hash-table) as TABLE's hash table. FUNCTION
returns OLD itself for no change, else a fresh hash table; it may run more
than once. → the published hash table"
  (stack-atomic:atomic-reference-update (shared-table-ref table) function))

(defun shared-put (key table value)
  "Store VALUE under KEY in TABLE. → VALUE"
  (%shared-update table (lambda (old)
                          (let ((new (%copy-hash-table old)))
                            (setf (gethash key new) value)
                            new)))
  value)

(defun shared-ensure (key table compute &key (valid-p (constantly t)))
  "KEY's value in TABLE when VALID-P accepts it, else (FUNCALL COMPUTE) stored
under KEY. COMPUTE runs outside any lock: when threads race on a missing KEY,
the first value stored wins and every thread returns it."
  (multiple-value-bind (value hit) (shared-get key table)
    (if (and hit (funcall valid-p value))
        value
        (let ((computed (funcall compute)))
          (values
           (gethash key
                    (%shared-update
                     table
                     (lambda (old)
                       (multiple-value-bind (v h) (gethash key old)
                         (if (and h (funcall valid-p v))
                             old
                             (let ((new (%copy-hash-table old)))
                               (setf (gethash key new) computed)
                               new)))))))))))

(defun %generation-cached (key table load)
  "(GENERATION . (FUNCALL LOAD)) under KEY in TABLE, loaded again when
CLEAR-DATA-CACHES ran since it was stored."
  (let ((generation (%data-generation)))
    (shared-ensure key table (lambda () (cons generation (funcall load)))
                   :valid-p (lambda (hit) (eql (car hit) generation)))))

(defun shared-remove (key table)
  "Remove KEY from TABLE. → T when it was there"
  (let ((found nil))
    (%shared-update table (lambda (old)
                            (setf found (nth-value 1 (gethash key old)))
                            (if found
                                (let ((new (%copy-hash-table old)))
                                  (remhash key new)
                                  new)
                                old)))
    found))

(defun shared-replace (table hash-table)
  "Publish HASH-TABLE, which nobody modifies after this, as TABLE's contents."
  (setf (stack-atomic:atomic-reference-value (shared-table-ref table)) hash-table))

(defun shared-clear (table)
  "Empty TABLE."
  (shared-replace table (make-hash-table
                         :test (hash-table-test (shared-table-snapshot table)))))
