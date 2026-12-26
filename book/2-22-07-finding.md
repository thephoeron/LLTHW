<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Finding Join Points</li>
</ol>

## Exercise 2.22.7

# Finding Join Points


A pointcut needs generic functions to choose from, and the MOP can find them: every symbol in a package that names a function whose object is a `generic-function` is a candidate, and each one's methods can be listed and examined, as in Exercise 2.21.6.  Searching a package, rather than a list written by hand, is what lets an aspect apply to generic functions defined after the aspect was written, as long as they're in the package searched.

`do-symbols` goes through every symbol accessible in a package, including the ones inherited from packages it uses, so the search keeps only the symbols whose home package is the one searched; otherwise every generic function in Common Lisp itself, such as `print-object`, would be a candidate for every aspect.

Add to the end of `aspects.lisp`:

```lisp
(defun generic-functions-in (package)
  "Return the generic functions named by symbols whose home package is PACKAGE, sorted by name."
  (let ((package (find-package package))
        (functions '()))
    (do-symbols (symbol package)
      (when (and (eq (symbol-package symbol) package)
                 (fboundp symbol)
                 (typep (fdefinition symbol) 'generic-function))
        (pushnew (fdefinition symbol) functions)))
    (sort functions #'string< :key (lambda (function) (symbol-name (c2mop:generic-function-name function))))))

(defun join-points (pointcut package)
  "Return the generic functions in PACKAGE that POINTCUT chooses."
  (remove-if-not pointcut (generic-functions-in package)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(mapcar #'c2mop:generic-function-name (generic-functions-in *package*))

(mapcar #'c2mop:generic-function-name (join-points (specializes-on 'trooper) *package*))

(defgeneric dig-in (trooper)
  (:documentation "Order TROOPER to dig a foxhole."))

(defmethod dig-in ((trooper trooper))
  (format nil "~A digs in." (name trooper)))

(mapcar #'c2mop:generic-function-name (join-points (specializes-on 'trooper) *package*))

(mapcar (lambda (function)
          (list (c2mop:generic-function-name function) (length (c2mop:generic-function-methods function))))
        (generic-functions-in *package*))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (mapcar #'c2mop:generic-function-name (generic-functions-in *package*))
(ADVANCE AMMUNITION FIRE NAME RANK TAKE-COVER)

* (mapcar #'c2mop:generic-function-name (join-points (specializes-on 'trooper) *package*))
(ADVANCE AMMUNITION FIRE NAME RANK TAKE-COVER)

* (defgeneric dig-in (trooper)
    (:documentation "Order TROOPER to dig a foxhole."))
#<STANDARD-GENERIC-FUNCTION DIG-IN (0)>

* (defmethod dig-in ((trooper trooper))
    (format nil "~A digs in." (name trooper)))
#<STANDARD-METHOD DIG-IN (TROOPER) {1201122A23}>

* (mapcar #'c2mop:generic-function-name (join-points (specializes-on 'trooper) *package*))
(ADVANCE AMMUNITION DIG-IN FIRE NAME RANK TAKE-COVER)

* (mapcar (lambda (function)
            (list (c2mop:generic-function-name function) (length (c2mop:generic-function-methods function))))
          (generic-functions-in *package*))
((ADVANCE 1) (AMMUNITION 1) (DIG-IN 1) (FIRE 1) (NAME 1) (RANK 1)
 (TAKE-COVER 1))
```

The package's own generic functions are the drill's three orders and the readers and writer `defclass` made for troopers, `name`, `rank`, `ammunition` and its `setf`, which is a generic function named by a list, `(setf ammunition)`, and so is missed by a search of symbols' functions; `print-object` isn't there, since it's Common Lisp's.  The pointcut on `trooper` chose the orders and the readers.  A new order, `dig-in`, defined after the first search, was found by the second, which is the point: a pointcut applied to a package covers what the package holds now.

The readers being chosen is the fragile pointcut again.  An aspect meant for orders, given `specializes-on 'trooper`, would advise `name` and `rank` too, and run on every access to them, including the ones its own advice makes, which for a logging aspect that prints a trooper's name would be an endless loop.  The drill's aspects will name their functions, or exclude the readers.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-06-pointcuts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-08-weaving/">Next &raquo;</a><li>
</ul>
