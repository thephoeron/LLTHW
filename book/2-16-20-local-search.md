<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">Local Search</li>
</ol>

## Extra Credit Exercise 2.16.20

# Local Search


Every solver so far builds a solution one variable at a time.  *Local search* starts instead from a complete assignment, chosen at random, which breaks some constraints, and repairs it, one variable at a time, until it breaks none.  The best-known method is *min-conflicts*: pick, at random, a variable that's in conflict, one whose constraints aren't all satisfied, and give it the value that breaks the fewest of its constraints, breaking ties at random.  Repeat until nothing is in conflict, or until a limit on the number of steps runs out.

Min-conflicts can't prove that a problem has no solution, and it can wander for a long time on some problems, but on others it's remarkably fast: Minton and his colleagues reported, in 1992, that from a good starting assignment, chosen greedily rather than at random, it solves the n-queens problem for a million queens in about fifty steps, on average, almost independently of n, which no backtracking search comes close to.  It's the method used for many real scheduling problems, where a schedule that's slightly wrong is easy to find and only needs repairing.

The random choices come from ISAAC, a cryptographic random number generator, through CL-ISAAC, by the author of this book; `init-null-seed` starts it from a fixed seed, so that every run makes the same choices, and the results here are reproducible.  Taking a random number modulo the number of choices favours some choices very slightly, which matters for cryptography and not here.

Create `local.lisp`:

```lisp
;;;; local.lisp --- min-conflicts local search, for the problems of solver.lisp

(defvar *random* (isaac:init-null-seed)
  "The ISAAC context min-conflicts draws its random choices from.")

(defun random-element (list)
  "Return an element of LIST chosen at random."
  (nth (mod (isaac:rand32 *random*) (length list)) list))

(defun constraints-on (problem)
  "Return a hash table from each variable of PROBLEM to the constraints that mention it."
  (let ((table (make-hash-table)))
    (dolist (constraint (constraints problem) table)
      (dolist (variable (first constraint))
        (push constraint (gethash variable table))))))

(defun conflicts (variable value assignment on)
  "Return how many of the constraints in the table ON that mention VARIABLE would be broken if
VARIABLE had VALUE, and every other variable its value in ASSIGNMENT, a hash table."
  (count-if-not (lambda (constraint)
                  (destructuring-bind (variables test &rest kind) constraint
                    (declare (ignore kind))
                    (apply test (mapcar (lambda (other)
                                          (if (eq other variable) value (gethash other assignment)))
                                        variables))))
                (gethash variable on)))

(defun min-conflicts (problem &key (max-steps 10000))
  "Return a solution of PROBLEM as an alist in the order of its variables, and the number of steps
taken, as two values, found by repairing a random assignment; return NIL if MAX-STEPS run out."
  (let ((assignment (make-hash-table))
        (on (constraints-on problem)))
    (dolist (variable (variables problem))
      (setf (gethash variable assignment) (random-element (domain problem variable))))
    (dotimes (step max-steps nil)
      (let ((conflicted (remove-if (lambda (variable)
                                     (zerop (conflicts variable (gethash variable assignment)
                                                       assignment on)))
                                   (variables problem))))
        (when (null conflicted)
          (return (values (mapcar (lambda (variable) (cons variable (gethash variable assignment)))
                                  (variables problem))
                          step)))
        (let* ((variable (random-element conflicted))
               (scores (mapcar (lambda (value) (cons value (conflicts variable value assignment on)))
                               (domain problem variable)))
               (least (reduce #'min scores :key #'cdr)))
          (setf (gethash variable assignment)
                (car (random-element (remove least scores :key #'cdr :test #'/=)))))))))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "solver.lisp")

(load "queens.lisp")

(load "local.lisp")

(min-conflicts (queens 8))

(loop for n in '(8 16 32 64 128)
      collect (list n (nth-value 1 (min-conflicts (queens n)))))

(let ((problem (queens 3)))
  (min-conflicts problem :max-steps 200))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "solver.lisp")
T

* (load "queens.lisp")
T

* (load "local.lisp")
T

* (min-conflicts (queens 8))
((Q1 . 4) (Q2 . 6) (Q3 . 8) (Q4 . 2) (Q5 . 7) (Q6 . 1) (Q7 . 3) (Q8 . 5))
14

* (loop for n in '(8 16 32 64 128)
        collect (list n (nth-value 1 (min-conflicts (queens n)))))
((8 48) (16 78) (32 90) (64 119) (128 145))

* (let ((problem (queens 3)))
    (min-conflicts problem :max-steps 200))
NIL
```

Each line of the loop shows a board and how many repairs it took, and the steps grow far more slowly than the board does: fewer than 150 for 128 queens, even from a random start, where backtracking in column order bogs down in the twenties.  Most of the time in each step goes on counting conflicts, which this version recounts from scratch for every variable; a serious implementation keeps the counts and updates just the ones a change affects.

Three queens on a three by three board have no solution, and min-conflicts can't find that out: it repaired the board for 200 steps, and gave up, returning `nil`, which means only "not found", where backtracking's `nil` means "there is none".  That's the trade local search makes, completeness for speed, and why it suits problems known to have many solutions, such as schedules with room to spare, and not problems whose answer might be "impossible".

<ul class="pager">
  <li class="previous"><a href="/book/2-16-19-global/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-00-probabilistic/">Next &raquo;</a><li>
</ul>
