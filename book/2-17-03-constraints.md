<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Constraints</li>
</ol>

## Exercise 2.17.3

# Constraints


A constraint is a condition on some of a problem's variables: "Ace is younger than the Mother Thing" is about two of them, "Iunio's age is a multiple of seven" about one.  The solver keeps each constraint as a list of the variables it's about and a function, which takes their values, in that order, and returns true if the condition holds.  A function can test anything Lisp can compute, so the solver needs no language of its own for conditions.

An *assignment* gives values to some or all of the variables; here it's an alist, from variables to values.  A *partial* assignment leaves some variables out, and the important question about it is whether it already breaks a constraint.  A constraint can only be checked once every one of its variables has a value, so a partial assignment is *consistent* if every constraint whose variables all have values holds.  The constraints whose variables aren't all assigned yet don't count, either way.

Add to the end of `solver.lisp`:

```lisp
(defun add-constraint (problem variables test)
  "Add to PROBLEM the constraint that TEST, called with the values of VARIABLES in order, returns true; return PROBLEM."
  (push (list variables test) (constraints problem))
  problem)

(defun satisfied-p (constraint assignment)
  "Return true if CONSTRAINT holds for ASSIGNMENT, an alist, or if any of its variables has no value in it."
  (destructuring-bind (variables test) constraint
    (let ((pairs (mapcar (lambda (variable) (assoc variable assignment)) variables)))
      (or (some #'null pairs)
          (apply test (mapcar #'cdr pairs))))))

(defun consistent-p (problem assignment)
  "Return true if ASSIGNMENT, an alist of variables and values, breaks none of PROBLEM's constraints."
  (every (lambda (constraint) (satisfied-p constraint assignment)) (constraints problem)))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *family* (make-instance 'problem))

(add-variable *family* 'iunio (loop for age from 2000 to 2500 collect age))

(add-variable *family* 'mother-thing (loop for age from 100 to 300 collect age))

(add-variable *family* 'ace (loop for age from 1 to 100 collect age))

(add-constraint *family* '(iunio) (lambda (iunio) (zerop (mod iunio 77))))

(add-constraint *family* '(mother-thing ace) (lambda (mother-thing ace) (> mother-thing (* 2 ace))))

(length (constraints *family*))

(consistent-p *family* '((iunio . 2002)))

(consistent-p *family* '((iunio . 2003)))

(consistent-p *family* '((mother-thing . 150)))

(consistent-p *family* '((mother-thing . 150) (ace . 80)))

(consistent-p *family* '((iunio . 2002) (mother-thing . 150) (ace . 70)))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *family* (make-instance 'problem))
*FAMILY*

* (add-variable *family* 'iunio (loop for age from 2000 to 2500 collect age))
IUNIO

* (add-variable *family* 'mother-thing (loop for age from 100 to 300 collect age))
MOTHER-THING

* (add-variable *family* 'ace (loop for age from 1 to 100 collect age))
ACE

* (add-constraint *family* '(iunio) (lambda (iunio) (zerop (mod iunio 77))))
#<PROBLEM {120C72EEF3}>

* (add-constraint *family* '(mother-thing ace) (lambda (mother-thing ace) (> mother-thing (* 2 ace))))
#<PROBLEM {120C72EEF3}>

* (length (constraints *family*))
2

* (consistent-p *family* '((iunio . 2002)))
T

* (consistent-p *family* '((iunio . 2003)))
NIL

* (consistent-p *family* '((mother-thing . 150)))
T

* (consistent-p *family* '((mother-thing . 150) (ace . 80)))
NIL

* (consistent-p *family* '((iunio . 2002) (mother-thing . 150) (ace . 70)))
T
```

2002 is 26 times 77, so it satisfies the first constraint, and 2003 doesn't.  The Mother Thing's age alone breaks nothing, because the second constraint needs Ace's too: the partial assignment is consistent, even though it might turn out to have no consistent completion.  With Ace at 80, it does break the constraint, and nothing assigned later can mend that, which is what a solver can use to stop early.  The last assignment gives every variable a value and breaks no constraint, so it's a *solution*.

`satisfied-p` finds each variable's pair with `assoc`, and treats a missing pair as "not yet", returning true; it keeps the pairs, not just the values, because a variable's value could itself be `nil`, which `assoc` alone couldn't tell apart from a missing variable.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-02-variables-domains/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-04-generate-and-test/">Next &raquo;</a><li>
</ul>
