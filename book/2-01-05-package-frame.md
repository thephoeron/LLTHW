<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">A Paradigm as a Package</li>
</ol>

## Exercise 2.1.5

# A Paradigm as a Package


The first tool for building a frame is the one you already use to organize every program: the package.  A package decides which symbols your code can name without a prefix, as you learned in Chapter 1.12.  If a package leaves out the operators that belong to another frame, or shadows them with versions of its own, then code written in that package can't use them by accident.

Here is a package called `pure`, for code in a functional frame.  It uses `cl`, but shadows the six operators that assign to a variable or a place, so that in `pure`, `setf`, `setq`, `incf`, `decf`, `push` and `pop` are new symbols, not the ones from `cl`.  Then it makes each of them a macro that refuses to expand.  The macro functions are set with `cl:setf`, because the `setf` you'd type in `pure` is one of the refused ones.

### In the REPL

```lisp
(defpackage :pure
  (:use :cl)
  (:shadow #:setf #:setq #:incf #:decf #:push #:pop)
  (:documentation "Common Lisp without assignment, for a functional frame."))

(in-package :pure)

(dolist (name '(setf setq incf decf push pop))
  (cl:setf (macro-function name)
           (lambda (form environment)
             (declare (ignore environment))
             (error "~S isn't part of the pure frame: ~S" (first form) form))))

(defun total (numbers)
  "Return the sum of NUMBERS."
  (reduce #'+ numbers))

(total '(1 2 3 4))

(macroexpand-1 '(incf total number))

(defun sneaky-total (numbers)
  "Return the sum of NUMBERS, the long way round."
  (let ((total 0))
    (dolist (number numbers total)
      (cl:incf total number))))

(sneaky-total '(1 2 3 4))

(in-package :cl-user)
```

### What You Should See

```lisp
* (defpackage :pure
    (:use :cl)
    (:shadow #:setf #:setq #:incf #:decf #:push #:pop)
    (:documentation "Common Lisp without assignment, for a functional frame."))
#<PACKAGE "PURE">

* (in-package :pure)
#<PACKAGE "PURE">

* (dolist (name '(setf setq incf decf push pop))
    (cl:setf (macro-function name)
             (lambda (form environment)
               (declare (ignore environment))
               (error "~S isn't part of the pure frame: ~S" (first form) form))))
NIL

* (defun total (numbers)
    "Return the sum of NUMBERS."
    (reduce #'+ numbers))
TOTAL

* (total '(1 2 3 4))
10

* (macroexpand-1 '(incf total number))
;; Error (SIMPLE-ERROR): INCF isn't part of the pure frame: (INCF TOTAL NUMBER)

* (defun sneaky-total (numbers)
    "Return the sum of NUMBERS, the long way round."
    (let ((total 0))
      (dolist (number numbers total)
        (cl:incf total number))))
SNEAKY-TOTAL

* (sneaky-total '(1 2 3 4))
10

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`total` is written in the frame, and works.  `incf`, typed in `pure`, is now the frame's macro, and expanding it signals an error that names the operator and shows you the form.  The compiler expands every macro in a function when it compiles the function, so a function that uses `incf` in this package is caught as soon as you compile it, with this error in the compiler's report, long before anyone calls it.  Nothing about `incf` is wrong in general.  It's wrong *here*, in a package whose job is to say that this code doesn't assign, and now the compiler says it for you.

`sneaky-total` shows the limit of a package.  A package controls which names you can use without a prefix, and that's all: `cl:incf` is still there for anyone who asks for it by its full name.  A package frame catches mistakes, not intentions.  That's usually what you want, because the person most likely to break your frame is you, on a busy day.

The package can't catch everything either.  `sort`, from the last exercise, is still in `pure`, and so are `nconc`, `rplaca` and every other function that changes its arguments.  You could shadow those too, or you could check the code itself for anything that changes something, which is the next tool.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-04-interference/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-06-macro-frame/">Next &raquo;</a><li>
</ul>
