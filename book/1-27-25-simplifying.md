<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Simplifying Expressions</li>
</ol>

## Exercise 1.27.25

# Simplifying Expressions

The rules for differentiation are the same for every expression, so the results are full of steps that a person would never write down, such as multiplying by 1, or adding 0.  In this exercise, we will be writing a second set of rules to clean them up.

### In the File

Add to the end of `derive.lisp`:

```lisp
(defun calculate (operator a b)
  "Return OPERATOR applied to the numbers A and B, or NIL to leave it alone."
  (case operator
    ((+ - *) (funcall operator a b))
    (/ (if (zerop b) nil (/ a b)))
    (expt (if (and (integerp b) (not (minusp b))) (expt a b) nil))))

(defun apply-rules (expression)
  "Return a simpler form of EXPRESSION, or EXPRESSION if no rule applies."
  (destructuring-bind (operator a &optional b) expression
    (or (and (numberp a) (numberp b) (calculate operator a b))
        (case operator
          (+ (cond ((eql a 0) b)
                   ((eql b 0) a)
                   ((equal a b) `(* 2 ,a))))
          (- (cond ((eql b 0) a)
                   ((equal a b) 0)))
          (* (cond ((or (eql a 0) (eql b 0)) 0)
                   ((eql a 1) b)
                   ((eql b 1) a)
                   ((equal a b) `(expt ,a 2))))
          (/ (cond ((eql b 1) a)))
          (expt (cond ((eql b 0) 1)
                      ((eql b 1) a))))
        expression)))

(defun simplify (expression)
  "Simplify EXPRESSION, from the inside out, until nothing changes."
  (if (atom expression)
      expression
      (let ((simpler (apply-rules (cons (first expression)
                                        (mapcar #'simplify
                                                (rest expression))))))
        (if (equal simpler expression)
            expression
            (simplify simpler)))))
```

### In the REPL

```lisp
(load "derive.lisp")

(simplify (derive '(* x x) 'x))

(simplify (derive '(+ (expt x 3) (* 5 x)) 'x))

(simplify (derive (derive '(expt x 3) 'x) 'x))

(derive '(* (exp x) (sin x)) 'x)

(simplify (derive '(* (exp x) (sin x)) 'x))

(defun same-results-p (a b)
  "Return true if the expressions A and B agree for a few values of X."
  (let ((f (expression-function a 'x))
        (g (expression-function b 'x)))
    (every (lambda (x) (< (abs (- (funcall f x) (funcall g x))) 1d-9))
           '(-2d0 0.5d0 1d0 3d0))))

(let ((result (derive '(/ (sin x) (+ (* x x) 1)) 'x)))
  (same-results-p result (simplify result)))

(simplify '(+ x (* 2 x)))

(simplify '(/ 1 0))

(simplify '(* 0 (/ 1 x)))
```

### What You Should See

```lisp
* (load "derive.lisp")
T

* (simplify (derive '(* x x) 'x))
(* 2 X)

* (simplify (derive '(+ (expt x 3) (* 5 x)) 'x))
(+ (* 3 (EXPT X 2)) 5)

* (simplify (derive (derive '(expt x 3) 'x) 'x))
(* 3 (* 2 X))

* (derive '(* (exp x) (sin x)) 'x)
(+ (* (* (EXP X) 1) (SIN X)) (* (EXP X) (* (COS X) 1)))

* (simplify (derive '(* (exp x) (sin x)) 'x))
(+ (* (EXP X) (SIN X)) (* (EXP X) (COS X)))

* (defun same-results-p (a b)
    "Return true if the expressions A and B agree for a few values of X."
    (let ((f (expression-function a 'x))
          (g (expression-function b 'x)))
      (every (lambda (x) (< (abs (- (funcall f x) (funcall g x))) 1d-9))
             '(-2d0 0.5d0 1d0 3d0))))
SAME-RESULTS-P

* (let ((result (derive '(/ (sin x) (+ (* x x) 1)) 'x)))
    (same-results-p result (simplify result)))
T

* (simplify '(+ x (* 2 x)))
(+ X (* 2 X))

* (simplify '(/ 1 0))
(/ 1 0)

* (simplify '(* 0 (/ 1 x)))
0
```

`simplify` works from the inside out, because simplifying the arguments of an expression often allows one of the rules to apply to the expression itself.  Whenever something changes, it starts over with the result, in case another rule applies now, and it stops as soon as nothing does.

By comparing the results of both expressions for a few values, `same-results-p` checks that a rule hasn't changed the meaning of anything.  This isn't a proof, as you saw in Exercise 1.27.4, but it catches most mistakes in the rules very quickly.

There is still a lot that these rules miss.  `(* 3 (* 2 X))` is the same as `(* 6 X)`, and `(+ X (* 2 X))` is the same as `(* 3 X)`.  You could add a rule for each of them, but the number of cases grows quickly, and programs that do this well convert every expression to a standard form first.  In the last example, the opposite is true, and a rule says a little too much.  Zero times anything is zero, but `(/ 1 x)` has no value when `x` is 0, and that is no longer visible in the result.

Deciding what counts as the simplest form of an expression is a hard problem, and entire *computer algebra systems* have been built around it.  One of the first, Macsyma, was written in Lisp in the 1960s, and its descendant, Maxima, is still in use today.  If you would like to go further, Peter Norvig's *Paradigms of Artificial Intelligence Programming* develops a program like this one over two chapters.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-24-symbolic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-26-together/">Next &raquo;</a><li>
</ul>
