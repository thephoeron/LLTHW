<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Join Points and Pointcuts</li>
</ol>

## Exercise 2.22.6

# Join Points and Pointcuts


A *join point* is a place in a program's execution where advice can run: in AspectJ, a method call, a field access, an object's construction; in this chapter, a call to a generic function, on arguments of a given class.  A *pointcut* is a description of a set of join points: "every call to a generic function whose name starts with `fire`", "every call on a trooper", "every order but `take-cover`".  An aspect is a pointcut and its advice, and that combination, rather than the advice alone, is what lets an aspect apply to code it doesn't list, including code written after it.

Pointcuts here are predicates on generic functions: functions that take a generic function and return true if it's in the set.  Small ones are made by functions that return predicates, and combined by `all-of`, `any-of` and `none-of`, so that pointcuts are built the way Chapter 1.10 built functions from functions.  This exercise writes the pointcuts; the next finds the generic functions to test them on.

Create `aspects.lisp`:

```lisp
;;;; aspects.lisp --- pointcuts, weaving and unweaving, with the Metaobject Protocol

(defun named-like (fragment)
  "Return a pointcut: true of generic functions whose names contain FRAGMENT, ignoring case."
  (lambda (function)
    (search (string-upcase fragment) (symbol-name (c2mop:generic-function-name function)))))

(defun named (&rest names)
  "Return a pointcut: true of the generic functions named by NAMES."
  (lambda (function)
    (member (c2mop:generic-function-name function) names)))

(defun specializes-on (class-name)
  "Return a pointcut: true of generic functions with a method whose first specializer is the class named CLASS-NAME."
  (lambda (function)
    (some (lambda (method)
            (eq (first (c2mop:method-specializers method)) (find-class class-name)))
          (c2mop:generic-function-methods function))))

(defun all-of (&rest pointcuts)
  "Return a pointcut true of the generic functions every one of POINTCUTS is true of."
  (lambda (function) (every (lambda (pointcut) (funcall pointcut function)) pointcuts)))

(defun any-of (&rest pointcuts)
  "Return a pointcut true of the generic functions any of POINTCUTS is true of."
  (lambda (function) (some (lambda (pointcut) (funcall pointcut function)) pointcuts)))

(defun none-of (&rest pointcuts)
  "Return a pointcut true of the generic functions none of POINTCUTS is true of."
  (lambda (function) (notany (lambda (pointcut) (funcall pointcut function)) pointcuts)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(defparameter *orders* (list #'advance #'take-cover #'fire #'print-object))

(defun chosen (pointcut)
  "Return the names of the generic functions in *ORDERS* POINTCUT chooses."
  (mapcar #'c2mop:generic-function-name (remove-if-not pointcut *orders*)))

(chosen (named-like "fire"))

(chosen (specializes-on 'trooper))

(chosen (all-of (specializes-on 'trooper) (none-of (named 'take-cover))))

(chosen (any-of (named 'fire) (named-like "cover")))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (defparameter *orders* (list #'advance #'take-cover #'fire #'print-object))
*ORDERS*

* (defun chosen (pointcut)
    "Return the names of the generic functions in *ORDERS* POINTCUT chooses."
    (mapcar #'c2mop:generic-function-name (remove-if-not pointcut *orders*)))
CHOSEN

* (chosen (named-like "fire"))
(FIRE)

* (chosen (specializes-on 'trooper))
(ADVANCE TAKE-COVER FIRE PRINT-OBJECT)

* (chosen (all-of (specializes-on 'trooper) (none-of (named 'take-cover))))
(ADVANCE FIRE PRINT-OBJECT)

* (chosen (any-of (named 'fire) (named-like "cover")))
(TAKE-COVER FIRE)
```

Each pointcut picked its set from the four generic functions.  `specializes-on` chose all four, including `print-object`, since `drill.lisp` defined a `print-object` method for troopers; combined with `none-of`, it excluded `take-cover`, but not `print-object`, which is the kind of surprise pointcuts produce: a predicate written with "orders" in mind matched something else that happens to fit it.

That's the central difficulty of aspect-oriented programming, sometimes called the *fragile pointcut* problem.  A pointcut by name pattern matches new functions whose names happen to fit, and misses ones that don't; a pointcut by structure, such as specializing on `trooper`, matches anything that touches troopers.  The safest pointcuts name their functions explicitly, which gives up some of the paradigm's reach, and the next exercises make choosing visible before advice is woven in.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-05-cl-advice/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-07-finding/">Next &raquo;</a><li>
</ul>
