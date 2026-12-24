<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">Generate and Test</li>
</ol>

## Exercise 2.16.4

# Generate and Test


The simplest solver *generates* every complete assignment, every combination of one value from each domain, and *tests* each against the constraints, keeping the ones that pass.  It's correct, and it's the solver of Exercise 2.16.1, generalized to many variables.  It's also hopeless for anything but small problems, because the number of combinations is the search space, the product of the domains' sizes.

To see the cost, the solver counts its work in a global variable, `*tries*`: one try for each assignment of a value that it tests.

A small problem to try it on: rooms for the twins, Lapis Lazuli and Lorelei Lee, and for Galahad, each wanting a room on one of three floors, where Lapis and Lorelei want to be on the same floor, Galahad wants to be on a different floor from both, and Lorelei refuses the ground floor.

Add to the end of `solver.lisp`:

```lisp
(defvar *tries* 0
  "How many assignments of values the last search tested.")

(defun all-assignments (problem variables)
  "Return every assignment of a value from its domain in PROBLEM to each of VARIABLES, as alists."
  (if (null variables)
      (list '())
      (loop with rest = (all-assignments problem (rest variables))
            for value in (domain problem (first variables))
            nconc (mapcar (lambda (assignment) (acons (first variables) value assignment)) rest))))

(defun generate-and-test (problem)
  "Return every solution of PROBLEM, found by testing every complete assignment against its constraints."
  (setf *tries* 0)
  (remove-if-not (lambda (assignment)
                   (incf *tries*)
                   (consistent-p problem assignment))
                 (all-assignments problem (variables problem))))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *rooms* (make-instance 'problem))

(dolist (name '(lapis lorelei galahad))
  (add-variable *rooms* name '(ground first second)))

(add-constraint *rooms* '(lapis lorelei) #'eq)

(add-constraint *rooms* '(galahad lapis) (lambda (galahad lapis) (not (eq galahad lapis))))

(add-constraint *rooms* '(galahad lorelei) (lambda (galahad lorelei) (not (eq galahad lorelei))))

(add-constraint *rooms* '(lorelei) (lambda (lorelei) (not (eq lorelei 'ground))))

(generate-and-test *rooms*)

*tries*

(search-space *rooms*)
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *rooms* (make-instance 'problem))
*ROOMS*

* (dolist (name '(lapis lorelei galahad))
    (add-variable *rooms* name '(ground first second)))
NIL

* (add-constraint *rooms* '(lapis lorelei) #'eq)
#<PROBLEM {120CBFE643}>

* (add-constraint *rooms* '(galahad lapis) (lambda (galahad lapis) (not (eq galahad lapis))))
#<PROBLEM {120CBFE643}>

* (add-constraint *rooms* '(galahad lorelei) (lambda (galahad lorelei) (not (eq galahad lorelei))))
#<PROBLEM {120CBFE643}>

* (add-constraint *rooms* '(lorelei) (lambda (lorelei) (not (eq lorelei 'ground))))
#<PROBLEM {120CBFE643}>

* (generate-and-test *rooms*)
(((LAPIS . FIRST) (LORELEI . FIRST) (GALAHAD . GROUND))
 ((LAPIS . FIRST) (LORELEI . FIRST) (GALAHAD . SECOND))
 ((LAPIS . SECOND) (LORELEI . SECOND) (GALAHAD . GROUND))
 ((LAPIS . SECOND) (LORELEI . SECOND) (GALAHAD . FIRST)))

* *tries*
27

* (search-space *rooms*)
27
```

Four solutions out of 27 assignments, and the solver tested all 27, because it builds each assignment completely before looking at the constraints.  Most of the tests were wasted: every assignment with Lorelei on the ground floor failed, and there were nine of them, but the solver had to build and test each one to find that out.

`all-assignments` builds the assignments for the rest of the variables once, in the `with` clause, and puts each value of the first variable in front of each of them, so the list's length is the product of the domains' sizes, and it's built whole before the testing starts.  For three variables of three values that's nothing.  For twenty variables of ten values it's a hundred billion billion, which no computer will ever finish building, let alone testing.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-03-constraints/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-05-backtracking/">Next &raquo;</a><li>
</ul>
