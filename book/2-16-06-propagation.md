<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">Constraint Propagation</li>
</ol>

## Exercise 2.16.6

# Constraint Propagation


Backtracking discovers a value is hopeless only by trying it.  *Propagation* finds some hopeless values without trying them, by reasoning from the constraints.  If x must be less than y, and y can be at most 3, then x can't be 3: no value of y supports it.  Removing it from x's domain makes the problem smaller without losing a single solution.

The standard form of this reasoning works on constraints between two variables.  The pair x and y, with a constraint between them, is an *arc*, and the arc from x to y is *consistent* when every value left in x's domain has at least one value in y's domain that satisfies the constraint.  To *revise* an arc is to remove the values of x that have no such support.  A problem is *arc consistent* when all its arcs are, both ways round, and the algorithm AC-3 gets it there: put every arc in a queue, revise them in turn, and whenever revising x to y removes something from x, put back every arc that ends at x, since those values of other variables may have lost their support.  If a domain ever becomes empty, the problem has no solution.

Propagation is most useful inside the search.  When backtracking gives a variable a value, its domain becomes just that value, and propagating removes from the other variables every value that's now impossible, so that the search never tries them.  Since that changes the domains, the search saves the table of domains before propagating and puts it back afterwards.

Add to the end of `solver.lisp`:

```lisp
(defun revise (problem x y test)
  "Remove from X's domain every value with no value in Y's domain for which TEST, called with X's
value and Y's value, returns true; return true if any value was removed."
  (let ((before (domain problem x)))
    (setf (gethash x (domains problem))
          (remove-if-not (lambda (value-x)
                           (some (lambda (value-y) (funcall test value-x value-y))
                                 (domain problem y)))
                         before))
    (/= (length before) (length (domain problem x)))))

(defun arcs (problem)
  "Return the arcs of PROBLEM's constraints on two variables, both ways round, each as a list of X,
Y and a test called with X's value and Y's value."
  (loop for (variables test) in (constraints problem)
        when (= (length variables) 2)
          nconc (let ((test test))
                  (destructuring-bind (x y) variables
                    (list (list x y test)
                          (list y x (lambda (value-y value-x) (funcall test value-x value-y))))))))

(defun propagate (problem)
  "Make PROBLEM arc consistent with AC-3, removing values from its domains; return NIL if a domain
becomes empty, so that PROBLEM has no solution, and true otherwise."
  (let* ((all (arcs problem))
         (queue (copy-list all)))
    (loop while queue
          do (destructuring-bind (x y test) (pop queue)
               (when (revise problem x y test)
                 (when (null (domain problem x))
                   (return-from propagate nil))
                 (dolist (arc all)
                   (when (and (eq (second arc) x) (not (eq (first arc) y)))
                     (pushnew arc queue))))))
    t))

(defun copy-domains (problem)
  "Return a copy of PROBLEM's hash table of domains."
  (let ((copy (make-hash-table)))
    (maphash (lambda (variable values) (setf (gethash variable copy) values)) (domains problem))
    copy))
```

Replace `backtrack` in `solver.lisp` with:

```lisp
(defun backtrack (problem &key (all nil) (propagate nil))
  "Return a solution of PROBLEM as an alist in the order of its variables, or NIL if there is none,
or, if ALL is true, a list of every solution: assign one variable at a time, and abandon a partial
assignment as soon as it breaks a constraint.  If PROPAGATE is true, propagate each assignment to
the domains of the other variables, restoring them afterwards."
  (let ((solutions '()))
    (labels ((extend (assignment unassigned)
               (if (null unassigned)
                   (let ((solution (mapcar (lambda (variable) (assoc variable assignment))
                                           (variables problem))))
                     (if all
                         (push solution solutions)
                         (return-from backtrack solution)))
                   (let ((variable (first unassigned)))
                     (dolist (value (domain problem variable))
                       (incf *tries*)
                       (let ((extended (acons variable value assignment)))
                         (when (consistent-p problem extended)
                           (if propagate
                               (let ((saved (copy-domains problem)))
                                 (setf (gethash variable (domains problem)) (list value))
                                 (when (propagate problem)
                                   (extend extended (rest unassigned)))
                                 (setf (domains problem) saved))
                               (extend extended (rest unassigned))))))))))
      (setf *tries* 0)
      (extend '() (variables problem))
      (if all (nreverse solutions) nil))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "queens.lisp")

(defparameter *chain* (make-instance 'problem))

(dolist (name '(x y z))
  (add-variable *chain* name '(1 2 3 4)))

(add-constraint *chain* '(x y) #'<)

(add-constraint *chain* '(y z) (lambda (y z) (= z (* 2 y))))

(propagate *chain*)

(mapcar (lambda (name) (domain *chain* name)) '(x y z))

(let ((problem (queens 6)))
  (setf (gethash (queen 1) (domains problem)) '(1))
  (propagate problem)
  (mapcar (lambda (column) (domain problem (queen column))) '(1 2 3 4 5 6)))

(progn (backtrack (queens 8)) *tries*)

(progn (backtrack (queens 8) :propagate t) *tries*)

(progn (backtrack (queens 8) :all t) *tries*)

(progn (backtrack (queens 8) :all t :propagate t) *tries*)
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "queens.lisp")
T

* (defparameter *chain* (make-instance 'problem))
*CHAIN*

* (dolist (name '(x y z))
    (add-variable *chain* name '(1 2 3 4)))
NIL

* (add-constraint *chain* '(x y) #'<)
#<PROBLEM {1201AF32D3}>

* (add-constraint *chain* '(y z) (lambda (y z) (= z (* 2 y))))
#<PROBLEM {1201AF32D3}>

* (propagate *chain*)
T

* (mapcar (lambda (name) (domain *chain* name)) '(x y z))
((1) (2) (4))

* (let ((problem (queens 6)))
    (setf (gethash (queen 1) (domains problem)) '(1))
    (propagate problem)
    (mapcar (lambda (column) (domain problem (queen column))) '(1 2 3 4 5 6)))
((1) (3 4 5 6) (2 4 5 6) (2 3 5 6) (2 3 4 6) (2 3 4 5))

* (progn (backtrack (queens 8)) *tries*)
876

* (progn (backtrack (queens 8) :propagate t) *tries*)
20

* (progn (backtrack (queens 8) :all t) *tries*)
15720

* (progn (backtrack (queens 8) :all t :propagate t) *tries*)
768
```

Propagation solved the chain without any search.  y must be above x, so it lost 1; z must be twice y, so it lost every value but 2 and 4, which are the doubles of 1 and 2; that left y only 2, whose double z still has; then z kept only 4, and x, which must be below 2, only 1.  With the first of six queens in row 1, propagation crossed off the second queen's rows 1 and 2, the third's 1 and 3, and so on along the row and the diagonal, before any of them was tried.

On eight queens, propagation cut the tries for the first solution from 876 to 20, and for all 92 solutions from more than fifteen thousand to fewer than eight hundred.  Each try costs more, since propagation does work of its own, but the work it does is the cheap kind: crossing values off, rather than building assignments to test.

The `(let ((test test)) ...)` in `arcs` is there because `loop`, in SBCL, gives its variables a new value on each iteration, rather than making a new variable, and portable code can't count on anything else, so a closure over `test` itself would see whatever `test` held last: every reversed arc would call the last constraint's function.  The `let` makes a new binding for each constraint, which each closure keeps.  Without it, the six-queens propagation above gives wrong domains, without any error to say so, which makes it one of the more expensive mistakes to find.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-05-backtracking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-07-choosing/">Next &raquo;</a><li>
</ul>
