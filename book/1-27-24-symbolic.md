<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Symbolic Differentiation</li>
</ol>

## Exercise 1.27.24

# Symbolic Differentiation

So far, our derivatives have been numbers, calculated from very small changes.  In a calculus class, you would learn a set of rules for working out the derivative as a formula instead, so that the derivative of `x` times `x` is 2 times `x`, for every `x` at once.  A formula in Lisp is an S-Expression, which means that you can write a function that takes one apart, and applies the rules for you.

This is one of the problems that Lisp was designed for.  In 1958, John McCarthy was looking for a way to write a program that differentiates algebraic expressions, and found that he needed conditional expressions that could be used inside of a recursive definition, and functions that could be passed as arguments to other functions.  Both of them became a part of Lisp.

### In the File

Create `derive.lisp`:

```lisp
(defun derive (expression variable)
  "Return the derivative of EXPRESSION with respect to VARIABLE.
Arithmetic takes two arguments, and exponents have to be numbers."
  (cond ((numberp expression) 0)
        ((symbolp expression) (if (eq expression variable) 1 0))
        (t (destructuring-bind (operator a &optional b) expression
             (when (and (null b) (member operator '(+ - * / expt)))
               (error "~S needs two arguments." expression))
             (let ((da (derive a variable))
                   (db (derive b variable)))
               (ecase operator
                 (+ `(+ ,da ,db))
                 (- `(- ,da ,db))
                 (* `(+ (* ,da ,b) (* ,a ,db)))
                 (/ `(/ (- (* ,da ,b) (* ,a ,db))
                        (expt ,b 2)))
                 (expt (check-type b number)
                  `(* (* ,b (expt ,a ,(1- b))) ,da))
                 (sin `(* (cos ,a) ,da))
                 (cos `(* (- 0 (sin ,a)) ,da))
                 (exp `(* (exp ,a) ,da))))))))

(defun expression-function (expression variable)
  "Return a compiled function of VARIABLE that calculates EXPRESSION."
  (compile nil `(lambda (,variable)
                  (declare (ignorable ,variable))
                  ,expression)))
```

### In the REPL

```lisp
(load "derive.lisp")

(derive 'x 'x)

(derive '(+ x 5) 'x)

(derive '(* x x) 'x)

(derive '(expt x 3) 'x)

(derive '(sin (* 2 x)) 'x)

(defparameter *slope*
  (expression-function (derive '(* x x) 'x) 'x))

(mapcar *slope* '(0 1 2 3 4))

(load "calculus.lisp")

(defparameter *f* '(/ (sin x) (+ (* x x) 1)))

(funcall (expression-function (derive *f* 'x) 'x) 2d0)

(funcall (derivative (expression-function *f* 'x)) 2d0)

(derive '(* a x) 'x)

(derive '(- x) 'x)

(derive '(tan x) 'x)
```

### What You Should See

```lisp
* (load "derive.lisp")
T

* (derive 'x 'x)
1

* (derive '(+ x 5) 'x)
(+ 1 0)

* (derive '(* x x) 'x)
(+ (* 1 X) (* X 1))

* (derive '(expt x 3) 'x)
(* (* 3 (EXPT X 2)) 1)

* (derive '(sin (* 2 x)) 'x)
(* (COS (* 2 X)) (+ (* 0 X) (* 2 1)))

* (defparameter *slope*
    (expression-function (derive '(* x x) 'x) 'x))
*SLOPE*

* (mapcar *slope* '(0 1 2 3 4))
(0 2 4 6 8)

* (load "calculus.lisp")
T

* (defparameter *f* '(/ (sin x) (+ (* x x) 1)))
*F*

* (funcall (expression-function (derive *f* 'x) 'x) 2d0)
-0.22871695560153754d0

* (funcall (derivative (expression-function *f* 'x)) 2d0)
-0.2287169555970081d0

* (derive '(* a x) 'x)
(+ (* 0 X) (* A 1))

* (derive '(- x) 'x)
;; Error (SIMPLE-ERROR): (- X) needs two arguments.

* (derive '(tan x) 'x)
;; Error (TYPE-ERROR): TAN fell through ECASE expression. Wanted one of (+ - * / EXPT SIN COS EXP).
```

`derive` has a rule for each kind of expression.  The derivative of a number is 0, because it never changes, and the derivative of the variable is 1, because it changes at the same rate as itself.  For everything else, it finds the derivatives of the arguments first, by calling itself, and then puts them together with the rule for the operator, using backquote in the same way that you would in a macro.

The rule for multiplication is known as the *product rule*, and you can see where it comes from by going back to Exercise 1.27.19.  If `a` changes by `da`, and `b` changes by `db`, then their product changes by `da` times `b`, plus `a` times `db`, plus `da` times `db`.  The last of these is a remainder, too small to matter.

The results are correct, but far from simple.  `(+ (* 1 X) (* X 1))` is the long way to write 2 times `x`, and we will be cleaning this up in the next exercise.  It makes no difference to the compiler, though, so with `expression-function`, you can turn the result directly into a fast function.  For `*f*`, the formula and the numerical derivative agree to about ten digits, and they were calculated in two completely different ways.

Any symbol other than the variable is treated as a constant, so you can also differentiate an expression with other names in it, such as `a`.  The last two examples show where the rules end.  To keep them short, arithmetic always has two arguments, so you would write `(- 0 x)` in place of `(- x)`, and you get an error for any operator without a rule.  To add support for one, you only have to add another clause to `ecase`.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-23-newton/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-25-simplifying/">Next &raquo;</a><li>
</ul>
