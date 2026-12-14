<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Extra Credit: Funcallable Objects</li>
</ol>

## Extra Credit Exercise 1.9.16

# Funcallable Objects

<!-- To be verified (2026-12-06): the ocicl route follows ocicl's README and Exercise 1.13.17; it has not been run here, because ocicl can't be built in the workspace that drafted this exercise. -->

So far, everything you've called has been a function or a symbol naming one.  But the *Metaobject Protocol*, the part of the Common Lisp Object System that lets you customize the Object System itself, defines *funcallable instances*: objects that are also functions.  A funcallable instance carries its own state in slots, like any object, and it can still be called with `funcall` or `apply`, or passed anywhere a function is expected.  The Metaobject Protocol isn't part of the ANSI Standard---it was published separately, in the book *The Art of the Metaobject Protocol*---and implementations differ in how closely they follow it, so portable code uses the Closer to MOP library, whose package nickname is `c2mop`.

Load it with Quicklisp, as the first form below does.  Ultralisp and ocicl, which you'll meet in Exercise 1.13.17, carry it too: with ocicl set up, `(asdf:load-system :closer-mop)` downloads and loads it.  This exercise is only a glimpse of what the Metaobject Protocol can do; you'll meet classes and objects properly in Chapter 2.3.

### In the REPL

```lisp
(ql:quickload :closer-mop)

(defclass scorekeeper ()
  ((points :initform 0 :accessor points))
  (:metaclass c2mop:funcallable-standard-class))

(defparameter *score* (make-instance 'scorekeeper))

(c2mop:set-funcallable-instance-function
 *score*
 (lambda (tricks)
   (incf (points *score*) (* tricks 30))))

(funcall *score* 3)

(funcall *score* 4)

(points *score*)

(functionp *score*)

(apply *score* '(1))
```

### What You Should See

```lisp
* (ql:quickload :closer-mop)
To load "closer-mop":
  Load 1 ASDF system:
    closer-mop
; Loading "closer-mop"

(:CLOSER-MOP)

* (defclass scorekeeper ()
    ((points :initform 0 :accessor points))
    (:metaclass c2mop:funcallable-standard-class))
#<SB-MOP:FUNCALLABLE-STANDARD-CLASS COMMON-LISP-USER::SCOREKEEPER>

* (defparameter *score* (make-instance 'scorekeeper))
*SCORE*

* (c2mop:set-funcallable-instance-function
   *score*
   (lambda (tricks)
     (incf (points *score*) (* tricks 30))))
#<FUNCTION (LAMBDA (TRICKS)) {B800CE129B}>

* (funcall *score* 3)
90

* (funcall *score* 4)
210

* (points *score*)
210

* (functionp *score*)
T

* (apply *score* '(1))
240
```

Quicklisp loads Closer to MOP, after downloading it first if this is the first time you've used it, in which case you'll see a few more lines.  `defclass` defines a class, `scorekeeper`, with one slot, `points`, which starts at 0 and is read with the accessor `points`.  The `:metaclass` option is what makes its instances funcallable.  `set-funcallable-instance-function` gives `*score*` the function to run when it's called: an anonymous function that adds 30 points a trick to the object's own `points` slot.  It returns that function, printed with an address that will be different for you.

From then on, `*score*` is both things at once.  Calling it with `funcall` or `apply` runs its function, and the points pile up in its slot, where the accessor reads them.  `functionp` says it's a function, because it is one, so anything that accepts a function designator accepts `*score*`.  A closure, which you'll meet in the next chapter, can carry state too; a funcallable instance adds everything that objects can do, like classes, slots and methods specialized on its class.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-15-lambda-lists-everywhere/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-00-closures/">Next &raquo;</a><li>
</ul>
