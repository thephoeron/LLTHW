<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Slipstick: A Language of Constraints</li>
</ol>

## Exercise 2.17.14

# Slipstick: A Language of Constraints


Every problem so far has been stated with calls to `make-instance`, `add-variable` and `add-constraint`, and every constraint has been written twice: once as a list of variables, and once as the parameters of a function, which must name the same variables in the same order.  That's bookkeeping, and getting it wrong gives wrong answers, not errors.  Slipstick, the chapter's language, states a problem as directly as it can be said:

```lisp
(solve ((x 1 10) (y 1 10))
  (= (+ x y) 12)
  (> x y))
```

Each variable is declared with its domain, either as a range, `(x 1 10)`, or as a list computed by any form, `(colour :in '(red green blue))`.  Each constraint is a Lisp expression that uses the variables as if they were ordinary variables, which, inside the functions the macro writes, they are.  `solve` returns the first solution, and `solve-all` every one.  One constraint is built in, `(distinct a b c ...)`, which says that the variables it names all differ, and stands for a constraint on every pair of them.

The first version of Slipstick compiles each constraint into a function of all the problem's variables, which is the simplest thing that works.

Create `solve.lisp`:

```lisp
;;;; solve.lisp --- Slipstick: a language of constraint problems, compiled for the solver in solver.lisp

(defun range (from to)
  "Return a list of the integers from FROM to TO, inclusive."
  (loop for n from from to to collect n))

(defun domain-form (spec)
  "Return a form for the domain of the variable SPEC declares, as (NAME FROM TO) or (NAME :IN FORM)."
  (destructuring-bind (name &rest rest) spec
    (declare (ignore name))
    (if (eq (first rest) :in)
        (second rest)
        `(range ,(first rest) ,(second rest)))))

(defun expand-constraint (constraint)
  "Return a list of the constraint forms CONSTRAINT stands for: (DISTINCT V ...) stands for one
form for each pair of its variables, that they differ, and anything else stands for itself."
  (if (and (consp constraint)
           (symbolp (first constraint))
           (string= (symbol-name (first constraint)) "DISTINCT"))
      (loop for (a . rest) on (rest constraint)
            nconc (loop for b in rest collect `(not (eql ,a ,b))))
      (list constraint)))

(defun constraint-form (problem constraint variables)
  "Return a form that adds CONSTRAINT, an expression over VARIABLES, to the problem named PROBLEM."
  `(add-constraint ,problem ',variables
                   (lambda ,variables
                     (declare (ignorable ,@variables))
                     ,constraint)))

(defun problem-form (specs constraints all)
  "Return a form that builds the problem SPECS and CONSTRAINTS state, and solves it, finding every
solution if ALL is true."
  (let ((problem (gensym "PROBLEM"))
        (variables (mapcar #'first specs)))
    `(let ((,problem (make-instance 'problem)))
       ,@(loop for spec in specs
               collect `(add-variable ,problem ',(first spec) ,(domain-form spec)))
       ,@(loop for constraint in (mapcan #'expand-constraint constraints)
               collect (constraint-form problem constraint variables))
       (and (propagate ,problem)
            (backtrack ,problem :all ,all :propagate t :choose (fewest-values ,problem))))))

(defmacro solve (specs &body constraints)
  "Return the first solution, as an alist, of the problem whose variables SPECS declare, each as
(NAME FROM TO) or (NAME :IN LIST-FORM), and whose CONSTRAINTS are Lisp expressions over them, or NIL."
  (problem-form specs constraints nil))

(defmacro solve-all (specs &body constraints)
  "Return every solution, as alists, of the problem SPECS and CONSTRAINTS state, as for SOLVE."
  (problem-form specs constraints t))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "solve.lisp")

(solve ((x 1 10) (y 1 10))
  (= (+ x y) 12)
  (> x y))

(solve-all ((x 1 10) (y 1 10))
  (= (+ x y) 12)
  (> x y))

(solve-all ((lapis :in '(ground first second))
            (lorelei :in '(ground first second))
            (galahad :in '(ground first second)))
  (eq lapis lorelei)
  (distinct galahad lapis)
  (not (eq lorelei 'ground)))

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

* (solve ((x 1 10) (y 1 10))
    (= (+ x y) 12)
    (> x y))
((X . 7) (Y . 5))

* (solve-all ((x 1 10) (y 1 10))
    (= (+ x y) 12)
    (> x y))
(((X . 7) (Y . 5)) ((X . 8) (Y . 4)) ((X . 9) (Y . 3)) ((X . 10) (Y . 2)))

* (solve-all ((lapis :in '(ground first second))
              (lorelei :in '(ground first second))
              (galahad :in '(ground first second)))
    (eq lapis lorelei)
    (distinct galahad lapis)
    (not (eq lorelei 'ground)))
(((LAPIS . FIRST) (LORELEI . FIRST) (GALAHAD . GROUND))
 ((LAPIS . FIRST) (LORELEI . FIRST) (GALAHAD . SECOND))
 ((LAPIS . SECOND) (LORELEI . SECOND) (GALAHAD . GROUND))
 ((LAPIS . SECOND) (LORELEI . SECOND) (GALAHAD . FIRST)))

* (solve ((a 1 6) (b 1 6) (c 1 6) (d 1 6) (e 1 6) (f 1 6))
    (distinct a b c d e f)
    (= (+ a b c) 15))
((A . 4) (B . 5) (C . 6) (D . 1) (E . 2) (F . 3))

* *tries*
35523
```

The first two forms state the problem of Exercise 2.17.1's kind in two lines, and the third is the rooms problem of Exercise 2.17.4, with `distinct` saying in one constraint what took two there.  Galahad's floor differs from Lapis's, and Lapis's equals Lorelei's, so it also differs from Lorelei's, which the solver works out for itself.

The last problem shows the first version's weakness.  Every constraint is a function of all six variables, so it can't be checked until all six have values, and none of them is a constraint on two variables, so propagation has nothing to work on: the search is generate and test, and it took tens of thousands of tries for a problem whose answer is obvious.  The next exercise compiles each constraint into a function of just the variables it uses.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-13-screamer-constraints/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-15-compiling/">Next &raquo;</a><li>
</ul>
