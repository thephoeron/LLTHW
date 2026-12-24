<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Redefining Conditions and Methods</li>
</ol>

## Exercise 2.10.9

# Redefining Conditions and Methods


Conditions are classes too, so `define-condition` can be evaluated again with new slots or a new report, and generic functions can gain and lose methods while a program runs.  The catapult needs both: a limit on the mass of a load, with a condition that says what went wrong, and a way to let the people watching decide how to report it.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(define-condition overload (error)
  ((cargo :initarg :cargo :reader overload-cargo :documentation "The load that was too heavy."))
  (:documentation "Signalled when a load is too heavy for the catapult.")
  (:report (lambda (condition stream)
             (format stream "~A is too heavy." (overload-cargo condition)))))

(defvar *limit* 120
  "The heaviest load the catapult can throw, in tonnes.")

(defun check-load (cargo)
  "Signal an OVERLOAD if CARGO is heavier than *LIMIT*, and return it if not."
  (if (> (mass cargo) *limit*)
      (error 'overload :cargo cargo)
      cargo))

(handler-case (check-load (make-instance 'cargo :what "ore" :mass 150))
  (overload (condition) (princ-to-string condition)))

(define-condition overload (error)
  ((cargo :initarg :cargo :reader overload-cargo :documentation "The load that was too heavy.")
   (limit :initarg :limit :initform *limit* :reader overload-limit
          :documentation "The limit it broke."))
  (:documentation "Signalled when a load is too heavy for the catapult.")
  (:report (lambda (condition stream)
             (format stream "~A is ~A t over the limit of ~A t."
                     (overload-cargo condition)
                     (- (mass (overload-cargo condition)) (overload-limit condition))
                     (overload-limit condition)))))

(handler-case (check-load (make-instance 'cargo :what "ore" :mass 150))
  (overload (condition) (princ-to-string condition)))

(defmethod print-object :around ((cargo cargo) stream)
  "Print CARGO as usual, marking it HEAVY when it's over the limit."
  (if (> (mass cargo) *limit*)
      (progn (write-string "HEAVY " stream) (call-next-method))
      (call-next-method)))

(list (make-instance 'cargo :what "ore" :mass 150) (make-instance 'cargo :what "rice" :mass 50))

(remove-method #'print-object (find-method #'print-object '(:around) (list (find-class 'cargo) (find-class t))))

(make-instance 'cargo :what "ore" :mass 150)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (define-condition overload (error)
    ((cargo :initarg :cargo :reader overload-cargo :documentation "The load that was too heavy."))
    (:documentation "Signalled when a load is too heavy for the catapult.")
    (:report (lambda (condition stream)
               (format stream "~A is too heavy." (overload-cargo condition)))))
OVERLOAD

* (defvar *limit* 120
    "The heaviest load the catapult can throw, in tonnes.")
*LIMIT*

* (defun check-load (cargo)
    "Signal an OVERLOAD if CARGO is heavier than *LIMIT*, and return it if not."
    (if (> (mass cargo) *limit*)
        (error 'overload :cargo cargo)
        cargo))
CHECK-LOAD

* (handler-case (check-load (make-instance 'cargo :what "ore" :mass 150))
    (overload (condition) (princ-to-string condition)))
"#<CARGO ore, 150 t> is too heavy."

* (define-condition overload (error)
    ((cargo :initarg :cargo :reader overload-cargo :documentation "The load that was too heavy.")
     (limit :initarg :limit :initform *limit* :reader overload-limit
            :documentation "The limit it broke."))
    (:documentation "Signalled when a load is too heavy for the catapult.")
    (:report (lambda (condition stream)
               (format stream "~A is ~A t over the limit of ~A t."
                       (overload-cargo condition)
                       (- (mass (overload-cargo condition)) (overload-limit condition))
                       (overload-limit condition)))))
OVERLOAD

* (handler-case (check-load (make-instance 'cargo :what "ore" :mass 150))
    (overload (condition) (princ-to-string condition)))
"#<CARGO ore, 150 t> is 30 t over the limit of 120 t."

* (defmethod print-object :around ((cargo cargo) stream)
    "Print CARGO as usual, marking it HEAVY when it's over the limit."
    (if (> (mass cargo) *limit*)
        (progn (write-string "HEAVY " stream) (call-next-method))
        (call-next-method)))
#<STANDARD-METHOD COMMON-LISP:PRINT-OBJECT :AROUND (CARGO T) {1205C46423}>

* (list (make-instance 'cargo :what "ore" :mass 150) (make-instance 'cargo :what "rice" :mass 50))
(HEAVY #<CARGO ore, 150 t> #<CARGO rice, 50 t>)

* (remove-method #'print-object (find-method #'print-object '(:around) (list (find-class 'cargo) (find-class t))))
#<STANDARD-GENERIC-FUNCTION COMMON-LISP:PRINT-OBJECT (216)>

* (make-instance 'cargo :what "ore" :mass 150)
#<CARGO ore, 150 t>
```

The second `define-condition` replaced the first, and the next `overload` had a limit and a more useful report, without changing `check-load`, which only makes the condition.  Handlers that catch `overload` by its class, like the `handler-case` here, keep working through the change, because the class's name stays the same.

The `:around` method on `print-object` changed how every cargo prints, including ones that already existed, and `remove-method` took it away again.  `find-method` needs the method's qualifiers and the classes it specializes on, which for `print-object` includes the class `t` of the stream argument.  Adding a method to try something, and removing it when you're done, is an everyday move in interactive programming; it changes the behaviour of every object of a class at once, and leaves the rest of the program alone.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-08-change-class/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-10-restarts/">Next &raquo;</a><li>
</ul>
