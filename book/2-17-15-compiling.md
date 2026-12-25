<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Compiling Constraints</li>
</ol>

## Exercise 2.17.15

# Compiling Constraints


A constraint should be a function of the variables it uses, and nothing else, so that it can be checked as soon as they have values, and so that a constraint on two variables can take part in propagation.  The macro knows which symbols are the problem's variables, so it can find the ones each constraint mentions, by walking the expression, and write a function of just those.

The walk is simple: a variable is mentioned if its symbol occurs anywhere in the expression.  That's slightly too generous, because a symbol can occur without being a reference to the variable, in a quoted list, say, or as the name of a local variable that happens to share its name; such a constraint gets a parameter it doesn't need, which costs a little speed and nothing else, as the parameter is declared `ignorable`.  Getting it exactly right needs a *code walker*, which expands macros and knows every special operator, and is far more work than this needs.

The first version of `constraint-form` wrote that ignorable declaration for every variable; now it covers only the variables the walk found, in case one of them is mentioned only inside a quoted form.

Add to the end of `solve.lisp`:

```lisp
(defun occurs-p (symbol form)
  "Return true if SYMBOL occurs anywhere in FORM."
  (cond ((eq symbol form) t)
        ((consp form) (or (occurs-p symbol (car form)) (occurs-p symbol (cdr form))))
        (t nil)))

(defun mentions (form variables)
  "Return the VARIABLES that occur in FORM, in the order of VARIABLES."
  (remove-if-not (lambda (variable) (occurs-p variable form)) variables))
```

Replace `constraint-form` in `solve.lisp` with:

```lisp
(defun constraint-form (problem constraint variables)
  "Return a form that adds CONSTRAINT, an expression over some of VARIABLES, to the problem named
PROBLEM, as a function of just the variables it mentions."
  (let ((used (mentions constraint variables)))
    `(add-constraint ,problem ',used
                     (lambda ,used
                       (declare (ignorable ,@used))
                       ,constraint))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "solve.lisp")

(mentions '(> (+ x y) (* 2 z)) '(w x y z))

(mentions '(member x '(y z)) '(w x y z))

(macroexpand-1 '(solve ((x 1 10) (y 1 10) (z 1 3))
                  (= (+ x y) 12)
                  (> x y)
                  (oddp z)))

(solve ((a 1 6) (b 1 6) (c 1 6) (d 1 6) (e 1 6) (f 1 6))
  (distinct a b c d e f)
  (= (+ a b c) 15))

*tries*
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "solve.lisp")
T

* (mentions '(> (+ x y) (* 2 z)) '(w x y z))
(X Y Z)

* (mentions '(member x '(y z)) '(w x y z))
(X Y Z)

* (macroexpand-1 '(solve ((x 1 10) (y 1 10) (z 1 3))
                    (= (+ x y) 12)
                    (> x y)
                    (oddp z)))
(LET ((#:PROBLEM741 (MAKE-INSTANCE 'PROBLEM)))
  (ADD-VARIABLE #:PROBLEM741 'X (RANGE 1 10))
  (ADD-VARIABLE #:PROBLEM741 'Y (RANGE 1 10))
  (ADD-VARIABLE #:PROBLEM741 'Z (RANGE 1 3))
  (ADD-CONSTRAINT #:PROBLEM741 '(X Y)
                  (LAMBDA (X Y) (DECLARE (IGNORABLE X Y)) (= (+ X Y) 12)))
  (ADD-CONSTRAINT #:PROBLEM741 '(X Y)
                  (LAMBDA (X Y) (DECLARE (IGNORABLE X Y)) (> X Y)))
  (ADD-CONSTRAINT #:PROBLEM741 '(Z)
                  (LAMBDA (Z) (DECLARE (IGNORABLE Z)) (ODDP Z)))
  (AND (PROPAGATE #:PROBLEM741)
       (BACKTRACK #:PROBLEM741 :ALL NIL :PROPAGATE T :CHOOSE
                  (FEWEST-VALUES #:PROBLEM741))))
T

* (solve ((a 1 6) (b 1 6) (c 1 6) (d 1 6) (e 1 6) (f 1 6))
    (distinct a b c d e f)
    (= (+ a b c) 15))
((A . 4) (B . 5) (C . 6) (D . 1) (E . 2) (F . 3))

* *tries*
102
```

The walk finds the variables an expression mentions, in the problem's order; in the second example it also finds `y` and `z` in a quoted list, where they're data, which is the generous side of the approximation.  The expansion shows what `solve` writes: a `let` that makes the problem, a call to `add-variable` for each declaration, and one `add-constraint` for each constraint, each with a function of just its own variables, so `(oddp z)` is a constraint on `z` alone.

The six-variable problem now takes about a hundred tries, where the first version took more than thirty-five thousand.  Fifteen of its constraints are the pairs of `distinct`, each on two variables, so propagation works on them, and the sum is checked as soon as `a`, `b` and `c` have values, instead of only when all six do.  Nothing in the problem's statement changed; only the compilation did, which is the advantage of a language over a library of calls: the macro can analyze what it's given and write better code for it, and every problem written in the language benefits.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-14-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-16-checking/">Next &raquo;</a><li>
</ul>
