<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Optimization</li>
</ol>

## Exercise 2.17.10

# Optimization


Often any solution won't do: the problem is to find the best one, by some measure of cost.  The obvious way is to find every solution and take the cheapest, which means searching the whole space every time.  *Branch and bound* does better.  It searches as backtracking does, but keeps the cost of the best solution found so far, the *bound*, and abandons any partial assignment that already costs at least that much, since nothing added to it can make it cheaper.

That last step relies on costs never going down as the assignment grows, which holds when the total is a sum of costs that are never negative, one for each variable's value.  The solver takes the cost as a function of a variable and its value, and adds them up.

The problem to try it on: four jobs on the farm, and four people to do them, one each, where some people are much quicker at some jobs than others.  The cost of a plan is the total number of days.

Add to the end of `solver.lisp`:

```lisp
(defun minimize (problem cost &key (choose #'first))
  "Return the solution of PROBLEM with the least total cost, and that cost, as two values, where
COST, called with a variable and its value, returns a number that is never negative; abandon any
partial assignment that already costs as much as the best solution so far."
  (let ((best nil)
        (bound nil))
    (labels ((extend (assignment unassigned total)
               (if (null unassigned)
                   (setf best (mapcar (lambda (variable) (assoc variable assignment))
                                      (variables problem))
                         bound total)
                   (let ((variable (funcall choose unassigned)))
                     (dolist (value (domain problem variable))
                       (incf *tries*)
                       (let ((extended (acons variable value assignment))
                             (new-total (+ total (funcall cost variable value))))
                         (when (and (or (null bound) (< new-total bound))
                                    (consistent-p problem extended))
                           (extend extended (remove variable unassigned) new-total))))))))
      (setf *tries* 0)
      (extend '() (variables problem) 0)
      (values best bound))))
```

### In the REPL

```lisp
(load "solver.lisp")

(defparameter *days*
  '((plough    (iunio 3) (mother-thing 4) (wormface 6) (ace 5))
    (fence     (iunio 4) (mother-thing 3) (wormface 4) (ace 6))
    (build-shed (iunio 6) (mother-thing 7) (wormface 4) (ace 5))
    (dig-well  (iunio 5) (mother-thing 4) (wormface 5) (ace 3))))

(defun days (job person)
  "Return how many days PERSON takes to do JOB."
  (second (assoc person (rest (assoc job *days*)))))

(defparameter *jobs* (make-instance 'problem))

(dolist (job (mapcar #'first *days*))
  (add-variable *jobs* job '(iunio mother-thing wormface ace)))

(loop for (a . rest) on (variables *jobs*)
      do (dolist (b rest)
           (add-constraint *jobs* (list a b) (lambda (x y) (not (eq x y))))))

(minimize *jobs* #'days)

*tries*

(let ((plans (backtrack *jobs* :all t)))
  (list (length plans)
        *tries*
        (reduce #'min plans :key (lambda (plan)
                                   (loop for (job . person) in plan sum (days job person))))))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (defparameter *days*
    '((plough    (iunio 3) (mother-thing 4) (wormface 6) (ace 5))
      (fence     (iunio 4) (mother-thing 3) (wormface 4) (ace 6))
      (build-shed (iunio 6) (mother-thing 7) (wormface 4) (ace 5))
      (dig-well  (iunio 5) (mother-thing 4) (wormface 5) (ace 3))))
*DAYS*

* (defun days (job person)
    "Return how many days PERSON takes to do JOB."
    (second (assoc person (rest (assoc job *days*)))))
DAYS

* (defparameter *jobs* (make-instance 'problem))
*JOBS*

* (dolist (job (mapcar #'first *days*))
    (add-variable *jobs* job '(iunio mother-thing wormface ace)))
NIL

* (loop for (a . rest) on (variables *jobs*)
        do (dolist (b rest)
             (add-constraint *jobs* (list a b) (lambda (x y) (not (eq x y))))))
NIL

* (minimize *jobs* #'days)
((PLOUGH . IUNIO) (FENCE . MOTHER-THING) (BUILD-SHED . WORMFACE)
 (DIG-WELL . ACE))
13

* *tries*
88

* (let ((plans (backtrack *jobs* :all t)))
    (list (length plans)
          *tries*
          (reduce #'min plans :key (lambda (plan)
                                     (loop for (job . person) in plan sum (days job person))))))
(24 164 13)
```

The best plan puts each person on the job they're quickest at, which happens to be possible here, and it takes 13 days in all.  Branch and bound found it, and proved nothing was cheaper, in fewer tries than it took backtracking to find all 24 plans, which then had to be compared; the saving grows quickly with the size of the problem, because the bound prunes more as it tightens.

The order matters here too.  The sooner a good solution turns up, the tighter the bound, and the more gets pruned; that's why real solvers try the cheapest values first, and often find a good solution by some quick method before the search starts, to have a bound from the beginning.  `minimize` returns its two results as multiple values, the solution and its cost, so a caller that wants only the solution can ignore the cost.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-09-scheduling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-11-constraints-logic/">Next &raquo;</a><li>
</ul>
