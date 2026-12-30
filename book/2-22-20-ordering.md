<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Advice on Advice</li>
</ol>

## Extra Credit Exercise 2.22.20

# Advice on Advice


Two aspects at the same join point can interfere.  With the weaving of this chapter, two `:around` aspects on the same generic function and class make methods with the same qualifiers and specializers, so the second replaces the first, silently, and unweaving the first then fails, since its method, replaced, no longer belongs to any generic function, while the second stays.  AspectJ has the same problem in a different form, and solves it with *precedence* declarations, which say which aspect's advice runs outermost.

A method combination can give aspects the same thing.  A method can have more than one qualifier, written one after another, `:around :outer`, so methods qualified `:around :outer` and `:around :inner` are different methods, which can coexist, and a long-form combination can put each in a *layer*, a method group of its own, and wrap the primary methods in the layers in a fixed order, outermost first.  Each layer needs its own group, because SBCL refuses two methods with the same specializers in one group, so the layers are named, and fixed: here, three of them, `:outer`, `:middle` and `:inner`.

Create `layers.lisp`:

```lisp
;;;; layers.lisp --- a method combination with named layers of :around advice

(define-method-combination layered ()
  ((outer (:around :outer))
   (middle (:around :middle))
   (inner (:around :inner))
   (primaries () :required t))
  "Call the primary methods, most specific first, wrapped in the :AROUND :INNER methods, then the
:AROUND :MIDDLE methods, then the :AROUND :OUTER methods, outermost."
  (let ((layers (append outer middle inner)))
    (if layers
        `(call-method ,(first layers) (,@(rest layers) (make-method (call-method ,(first primaries) ,(rest primaries)))))
        `(call-method ,(first primaries) ,(rest primaries)))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "drill.lisp")

(load "aspects.lisp")

(load "layers.lisp")

(defparameter *first* (aspect "first" (:on crewman) (:pointcut (named fire))
                        (:around (order arguments next) (declare (ignore order arguments)) (list :first (funcall next)))))

(defparameter *second* (aspect "second" (:on crewman) (:pointcut (named fire))
                         (:around (order arguments next) (declare (ignore order arguments)) (list :second (funcall next)))))

(weave-aspect *first*)

(weave-aspect *second*)

(fire (make-instance 'crewman :name "Tom") "the natives")

(unweave-aspect *first*)

(fire (make-instance 'crewman :name "Tom") "the natives")

(unweave-aspect *second*)

(defgeneric patrol (crewman)
  (:method-combination layered)
  (:documentation "Order CREWMAN to patrol, with any number of layers of advice."))

(defmethod patrol ((crewman crewman)) (list :patrol (name crewman)))

(defmethod patrol :around :inner ((crewman crewman)) (list :checked (call-next-method)))

(defmethod patrol :around :outer ((crewman crewman)) (list :logged (call-next-method)))

(patrol (make-instance 'crewman :name "Tom"))

(length (c2mop:generic-function-methods #'patrol))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "drill.lisp")
T

* (load "aspects.lisp")
T

* (load "layers.lisp")
T

* (defparameter *first* (aspect "first" (:on crewman) (:pointcut (named fire))
                          (:around (order arguments next) (declare (ignore order arguments)) (list :first (funcall next)))))
*FIRST*

* (defparameter *second* (aspect "second" (:on crewman) (:pointcut (named fire))
                           (:around (order arguments next) (declare (ignore order arguments)) (list :second (funcall next)))))
*SECOND*

* (weave-aspect *first*)
#<ASPECT first, woven at 1 join point>

* (weave-aspect *second*)
#<ASPECT second, woven at 1 join point>

* (fire (make-instance 'crewman :name "Tom") "the natives")
(:SECOND "Tom fires at the natives.")

* (unweave-aspect *first*)
;; Error (ERROR): There is no applicable method for the generic function #<STANDARD-GENERIC-FUNCTION COMMON-LISP:REMOVE-METHOD (1)> when called with arguments (NIL #<STANDARD-METHOD :AROUND (#<STANDARD-CLASS COMMON-LISP-USER::CREWMAN> #<SB-PCL:SYSTEM-CLASS COMMON-LISP:T>) {120544EBB3}>). See also: The ANSI Standard, Section 7.6.6

* (fire (make-instance 'crewman :name "Tom") "the natives")
(:SECOND "Tom fires at the natives.")

* (unweave-aspect *second*)
#<ASPECT second, unwoven>

* (defgeneric patrol (crewman)
    (:method-combination layered)
    (:documentation "Order CREWMAN to patrol, with any number of layers of advice."))
#<STANDARD-GENERIC-FUNCTION PATROL (0)>

* (defmethod patrol ((crewman crewman)) (list :patrol (name crewman)))
#<STANDARD-METHOD PATROL (CREWMAN) {12056EB873}>

* (defmethod patrol :around :inner ((crewman crewman)) (list :checked (call-next-method)))
#<STANDARD-METHOD PATROL :AROUND :INNER (CREWMAN) {12057B3CA3}>

* (defmethod patrol :around :outer ((crewman crewman)) (list :logged (call-next-method)))
#<STANDARD-METHOD PATROL :AROUND :OUTER (CREWMAN) {120580E083}>

* (patrol (make-instance 'crewman :name "Tom"))
(:LOGGED (:CHECKED (:PATROL "Tom")))

* (length (c2mop:generic-function-methods #'patrol))
3
```

Weaving the second aspect replaced the first's method, so firing showed only `:second`; unweaving the first failed, since `remove-method` was given a method that belongs to no generic function any more, and the second's advice was still there, which is the silent interference this exercise is about, made loud only by accident.  With the `layered` combination, `patrol` carries two `:around` methods at once, in the outer and inner layers, and runs them in that order, whatever order they were defined in: the logging layer wraps the checking layer, which wraps the patrol.

A weaver built for the `layered` combination would give each aspect a layer, and the layers would be the aspects' precedence, written down where it can be read and changed; three fixed layers is a limit, and a fuller version would compute its groups from a list given to the combination as an argument, which the long form allows.  That's the general lesson of the chapter, and of aspect-oriented programming: separating concerns is only half the work, and the other half is stating, somewhere visible, how the separated concerns combine.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-19-slots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-00-reflective/">Next &raquo;</a><li>
</ul>
