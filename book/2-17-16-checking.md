<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Checking Constraints</li>
</ol>

## Exercise 2.17.16

# Checking Constraints


A mistake in a problem's statement usually shows up as a wrong answer, or no answer, after a search, which says nothing about where the mistake is.  Many mistakes can be caught much earlier, because `solve` sees the whole statement at macroexpansion time, before anything runs.  The checks here refuse:

* a variable declared twice, or declared with a name that isn't a variable, such as a keyword or `t`;
* a declaration that isn't `(name from to)` or `(name :in form)`;
* a range whose bounds are both numbers, with the first greater than the second, which is an empty domain, and the same for `(name :in '())`;
* a `distinct` with fewer than two variables, or with something in it that isn't one of the problem's variables, which is almost always a misspelling;
* a constraint that mentions none of the problem's variables, which can only be always true, and so pointless, or always false.

A variable that no constraint mentions isn't an error, since it may be there to list its possible values, but it's often a mistake, so it gets a warning.  The errors are of a condition type of the language's own, `problem-error`, which says what's wrong and with which part, signalled while the macro expands, so a file with a bad problem in it fails to compile, pointing at the problem.

Add to the end of `solve.lisp`:

```lisp
(define-condition problem-error (error)
  ((part :initarg :part :reader problem-error-part
         :documentation "The part of the problem at fault.")
   (reason :initarg :reason :reader problem-error-reason
           :documentation "What is wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (problem-error-reason condition) (problem-error-part condition))))
  (:documentation "Signalled at macroexpansion time when a SOLVE or SOLVE-ALL form states its problem wrongly."))

(defun problem-error (part reason)
  "Signal a PROBLEM-ERROR about PART, for REASON."
  (error 'problem-error :part part :reason reason))

(defun check-spec (spec)
  "Signal a PROBLEM-ERROR unless SPEC declares a variable as (NAME FROM TO) or (NAME :IN FORM),
with a domain that isn't plainly empty."
  (unless (and (consp spec) (= (length spec) 3))
    (problem-error spec "A variable is declared as (name from to) or (name :in form)"))
  (destructuring-bind (name a b) spec
    (unless (and (symbolp name) name (not (constantp name)))
      (problem-error spec "A variable's name must be a symbol that can be a variable"))
    (when (and (realp a) (realp b) (> a b))
      (problem-error spec "The range is empty"))
    (when (and (eq a :in) (equal b ''()))
      (problem-error spec "The domain is empty"))))

(defun distinct-p (constraint)
  "Return true if CONSTRAINT is a DISTINCT form."
  (and (consp constraint)
       (symbolp (first constraint))
       (string= (symbol-name (first constraint)) "DISTINCT")))

(defun check-problem (specs constraints)
  "Signal a PROBLEM-ERROR if SPECS and CONSTRAINTS don't state a problem properly, and warn about
any variable no constraint mentions."
  (mapc #'check-spec specs)
  (let ((variables (mapcar #'first specs)))
    (loop for (name . rest) on variables
          when (member name rest)
            do (problem-error name "The variable is declared twice"))
    (dolist (constraint constraints)
      (if (distinct-p constraint)
          (progn
            (when (< (length (rest constraint)) 2)
              (problem-error constraint "DISTINCT needs two or more variables"))
            (dolist (argument (rest constraint))
              (unless (member argument variables)
                (problem-error argument "DISTINCT names something that isn't one of the problem's variables"))))
          (unless (mentions constraint variables)
            (problem-error constraint "The constraint mentions none of the problem's variables"))))
    (dolist (variable variables)
      (unless (some (lambda (constraint) (occurs-p variable constraint)) constraints)
        (warn "No constraint mentions the variable ~S." variable)))))
```

Replace `problem-form` in `solve.lisp` with:

```lisp
(defun problem-form (specs constraints all)
  "Return a form that builds the problem SPECS and CONSTRAINTS state, and solves it, finding every
solution if ALL is true; signal a PROBLEM-ERROR if they don't state a problem properly."
  (check-problem specs constraints)
  (let ((problem (gensym "PROBLEM"))
        (variables (mapcar #'first specs)))
    `(let ((,problem (make-instance 'problem)))
       ,@(loop for spec in specs
               collect `(add-variable ,problem ',(first spec) ,(domain-form spec)))
       ,@(loop for constraint in (mapcan #'expand-constraint constraints)
               collect (constraint-form problem constraint variables))
       (and (propagate ,problem)
            (backtrack ,problem :all ,all :propagate t :choose (fewest-values ,problem))))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "solve.lisp")

(macroexpand-1 '(solve ((x 1 10) (x 1 5)) (> x 3)))

(macroexpand-1 '(solve ((x 10 1)) (> x 3)))

(macroexpand-1 '(solve ((x :in '())) (> x 3)))

(macroexpand-1 '(solve ((:x 1 10)) (> :x 3)))

(macroexpand-1 '(solve ((x 1 10) (y 1 10)) (distinct x z)))

(macroexpand-1 '(solve ((x 1 10)) (> 3 2)))

(handler-case (macroexpand-1 '(solve ((x 1 10) (x 1 5)) (> x 3)))
  (problem-error (condition)
    (list (type-of condition) (problem-error-part condition))))

(handler-case (macroexpand-1 '(solve ((x 1 10) (y 1 3)) (> x 8)))
  (warning (condition)
    (princ-to-string condition)))

(solve ((x 1 10) (y 1 3)) (> x 8))

(solve ((x 1 10) (y 1 10)) (distinct x y) (= (* x y) 12) (> x y))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "solve.lisp")
T

* (macroexpand-1 '(solve ((x 1 10) (x 1 5)) (> x 3)))
;; Error (ERROR): The variable is declared twice: X

* (macroexpand-1 '(solve ((x 10 1)) (> x 3)))
;; Error (ERROR): The range is empty: (X 10 1)

* (macroexpand-1 '(solve ((x :in '())) (> x 3)))
;; Error (ERROR): The domain is empty: (X :IN 'NIL)

* (macroexpand-1 '(solve ((:x 1 10)) (> :x 3)))
;; Error (ERROR): A variable's name must be a symbol that can be a variable: (:X 1 10)

* (macroexpand-1 '(solve ((x 1 10) (y 1 10)) (distinct x z)))
;; Error (ERROR): DISTINCT names something that isn't one of the problem's variables: Z

* (macroexpand-1 '(solve ((x 1 10)) (> 3 2)))
;; Error (ERROR): The constraint mentions none of the problem's variables: (> 3 2)

* (handler-case (macroexpand-1 '(solve ((x 1 10) (x 1 5)) (> x 3)))
    (problem-error (condition)
      (list (type-of condition) (problem-error-part condition))))
(PROBLEM-ERROR X)

* (handler-case (macroexpand-1 '(solve ((x 1 10) (y 1 3)) (> x 8)))
    (warning (condition)
      (princ-to-string condition)))
"No constraint mentions the variable Y."

* (solve ((x 1 10) (y 1 3)) (> x 8))
((X . 9) (Y . 1))

* (solve ((x 1 10) (y 1 10)) (distinct x y) (= (* x y) 12) (> x y))
((X . 4) (Y . 3))
```

Each bad problem was refused when its form was expanded, with the part at fault: the second `x`, the empty range, the empty list, the keyword, the misspelled `z`, which in the first version would have been compiled into a function that referred to an unbound variable, and the constraint that mentions no variable, which would have been compiled into a function of none.  Each is a `problem-error`, which a program can handle like any other condition, and ask which part was at fault.  The problem whose `y` is never used expanded with a warning, caught here to show its text, and then solved, giving `y` the first value of its domain; in the REPL, the warning would be printed, and the form evaluated anyway.

The checks can only judge what's visible in the form.  A range whose bounds are computed, `(x 1 n)`, can't be checked until it runs, and if it's empty, propagation finds out, and `solve` returns `nil`.  A constraint that misspells a variable, `(> x yy)`, mentions `x`, so it passes, and refers to an unbound `yy` when it runs, which signals an error then; a stricter language would refuse any symbol in a constraint that isn't a variable, a function, a constant or bound locally, which is the code walker of the last exercise again.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-15-compiling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-17-seating/">Next &raquo;</a><li>
</ul>
