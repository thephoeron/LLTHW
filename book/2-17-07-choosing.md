<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Choosing What to Try Next</li>
</ol>

## Exercise 2.17.7

# Choosing What to Try Next


Backtracking so far takes the variables in the order they were added.  Any order finds the same solutions, but the order changes how much searching it takes, sometimes enormously.  The best-known rule is *fewest values first*, also called *minimum remaining values*: assign next the variable with the fewest values left in its domain.  A variable with one value left is forced, so it might as well be assigned now; a variable with none means the search has already failed, and finding that out at once saves exploring everything else first.  The rule is sometimes called *fail first*, for that reason.

The rule only makes sense with propagation, which is what shrinks the domains during the search.  The search takes it as a function, `:choose`, which picks the next variable from the list of unassigned ones, so that other rules can be tried too.

Add to the end of `solver.lisp`:

```lisp
(defun fewest-values (problem)
  "Return a function that picks, from a list of variables, the one with the fewest values left in PROBLEM."
  (lambda (variables)
    (let ((best (first variables)))
      (dolist (variable (rest variables) best)
        (when (< (length (domain problem variable)) (length (domain problem best)))
          (setf best variable))))))
```

Replace `backtrack` in `solver.lisp` with:

```lisp
(defun backtrack (problem &key (all nil) (propagate nil) (choose #'first))
  "Return a solution of PROBLEM as an alist in the order of its variables, or NIL if there is none,
or, if ALL is true, a list of every solution: assign one variable at a time, chosen by calling
CHOOSE on the unassigned ones, and abandon a partial assignment as soon as it breaks a constraint.
If PROPAGATE is true, propagate each assignment to the domains of the other variables, restoring
them afterwards."
  (let ((solutions '()))
    (labels ((extend (assignment unassigned)
               (if (null unassigned)
                   (let ((solution (mapcar (lambda (variable) (assoc variable assignment))
                                           (variables problem))))
                     (if all
                         (push solution solutions)
                         (return-from backtrack solution)))
                   (let ((variable (funcall choose unassigned)))
                     (dolist (value (domain problem variable))
                       (incf *tries*)
                       (let ((extended (acons variable value assignment)))
                         (when (consistent-p problem extended)
                           (if propagate
                               (let ((saved (copy-domains problem)))
                                 (setf (gethash variable (domains problem)) (list value))
                                 (when (propagate problem)
                                   (extend extended (remove variable unassigned)))
                                 (setf (domains problem) saved))
                               (extend extended (remove variable unassigned))))))))))
      (setf *tries* 0)
      (extend '() (variables problem))
      (if all (nreverse solutions) nil))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "queens.lisp")

(defun tries (n &rest options)
  "Return how many tries BACKTRACK, given OPTIONS, takes to find the first solution of N queens."
  (let ((problem (queens n)))
    (apply #'backtrack problem
           (substitute (fewest-values problem) :fewest options))
    *tries*))

(loop for n in '(8 12 16 20)
      collect (list n
                    (tries n :propagate t)
                    (tries n :propagate t :choose :fewest)))

(let ((problem (queens 30)))
  (backtrack problem :propagate t :choose (fewest-values problem))
  *tries*)
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "queens.lisp")
T

* (defun tries (n &rest options)
    "Return how many tries BACKTRACK, given OPTIONS, takes to find the first solution of N queens."
    (let ((problem (queens n)))
      (apply #'backtrack problem
             (substitute (fewest-values problem) :fewest options))
      *tries*))
TRIES

* (loop for n in '(8 12 16 20)
        collect (list n
                      (tries n :propagate t)
                      (tries n :propagate t :choose :fewest)))
((8 20 20) (12 41 51) (16 1403 21) (20 25925 52))

* (let ((problem (queens 30)))
    (backtrack problem :propagate t :choose (fewest-values problem))
    *tries*)
54
```

For eight queens the rule makes no difference, and for twelve it's slightly worse.  For sixteen and twenty, it turns more than a thousand tries, and then more than twenty-five thousand, into a few dozen, and thirty queens take 54.  The rule is a heuristic, so there are problems where it doesn't help, and nothing guarantees how much it saves, but on most problems it's the single biggest improvement to a backtracking search, for almost no code.

`tries` swaps the keyword `:fewest` in its options for a real chooser with `substitute`, because the chooser has to close over the problem, which doesn't exist until `tries` makes it.  The search now removes the chosen variable from the unassigned ones with `remove`, since it's no longer always the first.  A rule for values, as well as variables, works the same way: try first the value that rules out the fewest values of the other variables, the *least constraining value*, which could be another keyword argument of `backtrack`, taking a function that orders a variable's values.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-06-propagation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-08-colouring/">Next &raquo;</a><li>
</ul>
