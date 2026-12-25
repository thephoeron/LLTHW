<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Reflective and Aspect-Oriented Programming</li>
</ol>

## Exercise 2.1.24

# Reflective and Aspect-Oriented Programming


A *reflective* program can look at itself while it runs, and change itself: ask a function for its documentation or its lambda list, find every class in a package, or replace a definition with a new one.  *Aspect-oriented programming* uses that power for one particular job, adding behaviour that cuts across many functions, such as logging, timing or security checks, without editing any of the functions themselves.  The added behaviour is the *aspect*, and the places where it applies are where it's *woven* in.

Common Lisp is reflective all the way down: `describe`, `documentation` and `fdefinition` are ordinary functions.  Here is a function asked about itself, and then a small aspect, a log of every call, woven around it by replacing its definition with a wrapper that calls the original.

### In the REPL

```lisp
(defun cost (quantity price)
  "Return the cost of QUANTITY items at PRICE each."
  (* quantity price))

(documentation 'cost 'function)

(functionp (fdefinition 'cost))

(defun weave-log (name)
  "Wrap the function called NAME so that every call to it is logged.
Return a function that unweaves it again."
  (let ((original (fdefinition name)))
    (setf (fdefinition name)
          (lambda (&rest arguments)
            (let ((result (apply original arguments)))
              (format t "~&;; (~(~A~)~{ ~S~}) => ~S~%" name arguments result)
              result)))
    (lambda () (setf (fdefinition name) original))))

(defparameter *unweave* (weave-log 'cost))

(+ (cost 2 3) (cost 12 1/2))

(funcall *unweave*)

(cost 2 3)
```

### What You Should See

```lisp
* (defun cost (quantity price)
    "Return the cost of QUANTITY items at PRICE each."
    (* quantity price))
COST

* (documentation 'cost 'function)
"Return the cost of QUANTITY items at PRICE each."

* (functionp (fdefinition 'cost))
T

* (defun weave-log (name)
    "Wrap the function called NAME so that every call to it is logged.
Return a function that unweaves it again."
    (let ((original (fdefinition name)))
      (setf (fdefinition name)
            (lambda (&rest arguments)
              (let ((result (apply original arguments)))
                (format t "~&;; (~(~A~)~{ ~S~}) => ~S~%" name arguments result)
                result)))
      (lambda () (setf (fdefinition name) original))))
WEAVE-LOG

* (defparameter *unweave* (weave-log 'cost))
*UNWEAVE*

* (+ (cost 2 3) (cost 12 1/2))
;; (cost 2 3) => 6
;; (cost 12 1/2) => 6
12

* (funcall *unweave*)
#<FUNCTION COST>

* (cost 2 3)
6
```

`documentation` and `fdefinition` ask the image about `cost` as data: its documentation string, and the function object its name is bound to.  `weave-log` takes that object, keeps it in a closure, and binds the name to a new function that calls the original and logs the call.  Every caller of `cost` now gets the log, and none of them was changed, and neither was `cost`'s own code.  The closure that `weave-log` returns undoes it, by putting the original object back.

That's the whole idea of aspects, in miniature: behaviour added *around* existing code, from outside it.  `trace`, which you've used since Chapter 1.20, does the same thing for you.  Real aspect systems need more than this one wrapper: a way to say which functions an aspect applies to, a way to combine several aspects on one function, and an order to run them in.  CLOS has much of that built in, as `:before`, `:after` and `:around` methods on generic functions.  Chapter 2.21 covers the Metaobject Protocol, which reflection on objects is built on, Chapter 2.22 covers aspect-oriented programming, and Chapter 2.23 covers reflective programming in full.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-23-arrays/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-25-combining/">Next &raquo;</a><li>
</ul>
