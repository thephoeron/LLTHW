<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">Global Constraints</li>
</ol>

## Extra Credit Exercise 2.16.19

# Global Constraints


Exercise 2.16.8 found that arc consistency can't see that four regions which all border each other need four colours, because it looks at one pair of variables at a time, and every pair, alone, can be satisfied.  A constraint on all four at once can see it: four variables that must all differ need four different values between them, and if their domains together hold only three, there's no solution, before any search.  A constraint over many variables, with propagation of its own that understands the whole of it, is a *global constraint*, and `all-different` is the most used of them.

Two rules give `all-different` most of its strength for little cost.  When one of its variables has a single value left, no other may take it, so remove it from their domains.  And if the domains of all its variables together hold fewer values than there are variables, it can't be satisfied, by the *pigeonhole principle*.  Full-strength solvers go further, with an algorithm based on matching in bipartite graphs that finds every value that can't take part; the two rules here are the beginning of it.

The solver records each `all-different` as an ordinary constraint, so that `consistent-p` checks it, with a third element, `:all-different`, which `propagate` looks for, and which `satisfied-p` must now allow.

Add to the end of `solver.lisp`:

```lisp
(defun add-all-different (problem variables)
  "Add to PROBLEM the global constraint that VARIABLES all have different values; return PROBLEM."
  (push (list variables
              (lambda (&rest values)
                (= (length values) (length (remove-duplicates values))))
              :all-different)
        (constraints problem))
  problem)

(defun prune-all-different (problem variables)
  "Remove from the domains of VARIABLES the value of any of them with just one value left; return
:FAIL if the constraint that they all differ can't be satisfied, true if a domain changed, and NIL
otherwise."
  (let ((changed nil))
    (dolist (variable variables)
      (let ((values (domain problem variable)))
        (when (and values (null (rest values)))
          (dolist (other (remove variable variables))
            (when (member (first values) (domain problem other))
              (setf (gethash other (domains problem)) (remove (first values) (domain problem other))
                    changed t))))))
    (if (< (length (reduce #'union variables :key (lambda (variable) (domain problem variable))))
           (length variables))
        :fail
        changed)))
```

Replace `satisfied-p` in `solver.lisp` with:

```lisp
(defun satisfied-p (constraint assignment)
  "Return true if CONSTRAINT holds for ASSIGNMENT, an alist, or if any of its variables has no
value in it; CONSTRAINT's elements after its variables and test say what kind of constraint it is."
  (destructuring-bind (variables test &rest kind) constraint
    (declare (ignore kind))
    (let ((pairs (mapcar (lambda (variable) (assoc variable assignment)) variables)))
      (or (some #'null pairs)
          (apply test (mapcar #'cdr pairs))))))
```

Replace `propagate` in `solver.lisp` with:

```lisp
(defun propagate (problem)
  "Make PROBLEM arc consistent with AC-3, and prune its ALL-DIFFERENT constraints, removing values
from its domains until nothing changes; return NIL if a domain becomes empty or a constraint can't
be satisfied, and true otherwise."
  (let ((all (arcs problem))
        (groups (loop for (variables nil kind) in (constraints problem)
                      when (eq kind :all-different) collect variables)))
    (loop
      (let ((queue (copy-list all)))
        (loop while queue
              do (destructuring-bind (x y test) (pop queue)
                   (when (revise problem x y test)
                     (when (null (domain problem x))
                       (return-from propagate nil))
                     (dolist (arc all)
                       (when (and (eq (second arc) x) (not (eq (first arc) y)))
                         (pushnew arc queue)))))))
      (let ((changed nil))
        (dolist (group groups)
          (case (prune-all-different problem group)
            (:fail (return-from propagate nil))
            ((nil))
            (t (setf changed t))))
        (when (some (lambda (variable) (null (domain problem variable))) (variables problem))
          (return-from propagate nil))
        (unless changed
          (return t))))))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *corner* '(creek-field long-field hill-field orchard))

(defun corner-problem (crops global)
  "Return the problem of planting the four fields of *CORNER*, which all border each other, with
CROPS, stating that they differ with one ALL-DIFFERENT if GLOBAL is true, and with pairs if not."
  (let ((problem (make-instance 'problem)))
    (dolist (field *corner*)
      (add-variable problem field crops))
    (if global
        (add-all-different problem *corner*)
        (loop for (a . rest) on *corner*
              do (dolist (b rest)
                   (add-constraint problem (list a b) (lambda (x y) (not (eq x y)))))))
    problem))

(list (propagate (corner-problem '(wheat maize beans) nil))
      (propagate (corner-problem '(wheat maize beans) t)))

(let ((problem (corner-problem '(wheat maize beans) nil)))
  (list (backtrack problem :propagate t) *tries*))

(let ((problem (corner-problem '(wheat maize beans) t)))
  (list (backtrack problem :propagate t) *tries*))

(let ((problem (corner-problem '(wheat maize beans potatoes) t)))
  (setf (gethash 'creek-field (domains problem)) '(wheat)
        (gethash 'long-field (domains problem)) '(wheat maize))
  (propagate problem)
  (mapcar (lambda (field) (list field (domain problem field))) *corner*))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *corner* '(creek-field long-field hill-field orchard))
*CORNER*

* (defun corner-problem (crops global)
    "Return the problem of planting the four fields of *CORNER*, which all border each other, with
CROPS, stating that they differ with one ALL-DIFFERENT if GLOBAL is true, and with pairs if not."
    (let ((problem (make-instance 'problem)))
      (dolist (field *corner*)
        (add-variable problem field crops))
      (if global
          (add-all-different problem *corner*)
          (loop for (a . rest) on *corner*
                do (dolist (b rest)
                     (add-constraint problem (list a b) (lambda (x y) (not (eq x y)))))))
      problem))
CORNER-PROBLEM

* (list (propagate (corner-problem '(wheat maize beans) nil))
        (propagate (corner-problem '(wheat maize beans) t)))
(T NIL)

* (let ((problem (corner-problem '(wheat maize beans) nil)))
    (list (backtrack problem :propagate t) *tries*))
(NIL 9)

* (let ((problem (corner-problem '(wheat maize beans) t)))
    (list (backtrack problem :propagate t) *tries*))
(NIL 3)

* (let ((problem (corner-problem '(wheat maize beans potatoes) t)))
    (setf (gethash 'creek-field (domains problem)) '(wheat)
          (gethash 'long-field (domains problem)) '(wheat maize))
    (propagate problem)
    (mapcar (lambda (field) (list field (domain problem field))) *corner*))
((CREEK-FIELD (WHEAT)) (LONG-FIELD (MAIZE)) (HILL-FIELD (BEANS POTATOES))
 (ORCHARD (BEANS POTATOES)))
```

With the four constraints stated as pairs, propagation found nothing wrong, and the search had to try every way of planting the first fields before giving up.  With one `all-different`, propagation alone returned `nil`: four fields, three crops, and no search at all.  `backtrack` doesn't propagate until it has assigned something, so on its own it needed 3 tries, one for each crop of the first field, each refused by propagation at once.  The last form shows the other rule at work: with creek field down to wheat, long field lost wheat and was down to maize, which the other two then lost in turn, leaving them beans and potatoes, between them.

`propagate` now alternates between arc consistency and the global constraints, until a whole round changes nothing, since each can give the other something new to work on.  The `loop` destructuring in `groups` uses `nil` to skip the test, which `loop` allows in any destructuring pattern.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-18-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-20-local-search/">Next &raquo;</a><li>
</ul>
