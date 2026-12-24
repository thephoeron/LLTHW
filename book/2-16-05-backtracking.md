<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">Backtracking</li>
</ol>

## Exercise 2.16.5

# Backtracking


*Backtracking* builds an assignment one variable at a time, and checks the constraints after each one.  Give the first variable a value; if the assignment so far is consistent, go on to the next variable; if it isn't, try the next value; and when a variable's values run out, go back to the variable before it and try its next value.  The moment a partial assignment breaks a constraint, every assignment that extends it is abandoned with it, without being built, which is where the saving comes from.

The search is naturally recursive: a function that takes the assignment so far and the variables still to assign, and calls itself for each consistent value of the next one.  It returns the first solution it finds, or, with `:all`, keeps going and returns every one.

The classic puzzle for search is the *n-queens problem*: place n queens on an n by n chessboard so that no two attack each other, along a row, a column or a diagonal.  With one queen in each column, the variables are the columns, each queen's value is its row, and the constraints say that no two queens share a row or a diagonal.  Two queens in columns i and j are on a diagonal when the difference between their rows is the difference between their columns.

Add to the end of `solver.lisp`:

```lisp
(defun backtrack (problem &key (all nil))
  "Return a solution of PROBLEM as an alist in the order of its variables, or NIL if there is none,
or, if ALL is true, a list of every solution: assign one variable at a time, and abandon a partial
assignment as soon as it breaks a constraint."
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
                           (extend extended (rest unassigned)))))))))
      (setf *tries* 0)
      (extend '() (variables problem))
      (if all (nreverse solutions) nil))))
```

Create `queens.lisp`:

```lisp
;;;; queens.lisp --- the n-queens problem, stated for the solver in solver.lisp

(defun queen (column)
  "Return the variable for the queen in COLUMN."
  (intern (format nil "Q~D" column)))

(defun queens (n)
  "Return the problem of placing N queens on an N by N board, one to a column, with no two attacking."
  (let ((problem (make-instance 'problem))
        (rows (loop for row from 1 to n collect row)))
    (loop for column from 1 to n
          do (add-variable problem (queen column) rows))
    (loop for i from 1 to n
          do (loop for j from (1+ i) to n
                   do (let ((distance (- j i)))
                        (add-constraint problem (list (queen i) (queen j))
                                        (lambda (row-i row-j)
                                          (and (/= row-i row-j)
                                               (/= (abs (- row-i row-j)) distance)))))))
    problem))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "queens.lisp")

(backtrack (queens 4) :all t)

*tries*

(progn (generate-and-test (queens 4)) *tries*)

(backtrack (queens 8))

*tries*

(length (backtrack (queens 8) :all t))

*tries*

(search-space (queens 8))
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "queens.lisp")
T

* (backtrack (queens 4) :all t)
(((Q1 . 2) (Q2 . 4) (Q3 . 1) (Q4 . 3)) ((Q1 . 3) (Q2 . 1) (Q3 . 4) (Q4 . 2)))

* *tries*
60

* (progn (generate-and-test (queens 4)) *tries*)
256

* (backtrack (queens 8))
((Q1 . 1) (Q2 . 5) (Q3 . 8) (Q4 . 6) (Q5 . 3) (Q6 . 7) (Q7 . 2) (Q8 . 4))

* *tries*
876

* (length (backtrack (queens 8) :all t))
92

* *tries*
15720

* (search-space (queens 8))
16777216
```

The four-queens problem has two solutions, mirror images of each other, and backtracking found both with 60 tries, where generate and test needed 256, one for each complete assignment.  For eight queens, the first solution took nearly nine hundred tries, and all 92 solutions took about fifteen thousand, out of a search space of nearly seventeen million.

The saving grows with the problem, because a constraint broken early prunes everything below it: once the first two queens attack each other, none of the 262,144 ways of placing the other six is ever built.  `extend` returns from `backtrack` itself with `return-from` when it finds the first solution, which unwinds all the recursive calls at once, and each solution is reordered with `mapcar` into the order of the problem's variables, since the assignment collects them newest first.

Each queen's constraint closes over `distance`, bound by `let` inside the loop.  That `let` matters more than it looks, and Exercise 2.16.6 shows why.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-04-generate-and-test/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-06-propagation/">Next &raquo;</a><li>
</ul>
