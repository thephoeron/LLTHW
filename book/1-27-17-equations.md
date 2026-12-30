<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Systems of Linear Equations</li>
</ol>

## Exercise 1.27.17

# Systems of Linear Equations

Suppose that a trader sells you three furs and two jewels for 13 credits, and then one fur and four jewels for 11.  With two unknown prices and two facts about them, you have enough information to calculate both.  A group of equations like this is called a *system of linear equations*, and you can write it as a matrix, with a row for each equation, a column for each unknown, and the totals in the last column.

The standard method for solving one is called *Gaussian elimination*.  You can multiply a row by any number other than zero, exchange two rows, or subtract a multiple of one row from another, without changing the solution.  By choosing these steps carefully, you can clear out every column until there is only a single unknown left in each row.

### In the File

Create `equations.lisp`:

```lisp
(define-condition no-solution (error)
  ()
  (:documentation "Signalled when equations contradict each other.")
  (:report "These equations contradict each other."))

(define-condition many-solutions (error)
  ()
  (:documentation "Signalled when equations leave something undecided.")
  (:report "These equations have more than one solution."))

(defun copy-matrix (matrix)
  "Return a copy of MATRIX that is safe to modify."
  (let ((copy (make-array (array-dimensions matrix))))
    (dotimes (i (array-total-size matrix) copy)
      (setf (row-major-aref copy i) (row-major-aref matrix i)))))

(defun swap-rows (matrix i j)
  "Exchange rows I and J of MATRIX."
  (dotimes (k (array-dimension matrix 1))
    (rotatef (aref matrix i k) (aref matrix j k))))

(defun divide-row (matrix i divisor)
  "Divide row I of MATRIX by DIVISOR."
  (dotimes (k (array-dimension matrix 1))
    (setf (aref matrix i k) (/ (aref matrix i k) divisor))))

(defun subtract-row (matrix i j factor)
  "Subtract FACTOR times row J of MATRIX from row I."
  (dotimes (k (array-dimension matrix 1))
    (decf (aref matrix i k) (* factor (aref matrix j k)))))

(defun find-pivot (matrix row column)
  "Return the first row, from ROW down, that isn't zero in COLUMN, or NIL."
  (loop for i from row below (array-dimension matrix 0)
        unless (zerop (aref matrix i column))
          do (return i)))

(defun eliminate (matrix columns)
  "Clear the first COLUMNS columns of MATRIX, which is modified.
Return the number of columns that have a row of their own."
  (let ((row 0))
    (dotimes (column columns row)
      (let ((pivot (find-pivot matrix row column)))
        (when pivot
          (swap-rows matrix row pivot)
          (divide-row matrix row (aref matrix row column))
          (dotimes (i (array-dimension matrix 0))
            (unless (= i row)
              (subtract-row matrix i row (aref matrix i column))))
          (incf row))))))

(defun solve (equations)
  "Return a vector of the unknowns in the matrix EQUATIONS.
Signal NO-SOLUTION or MANY-SOLUTIONS if there isn't exactly one."
  (destructuring-bind (rows columns) (array-dimensions equations)
    (let* ((matrix (copy-matrix equations))
           (unknowns (1- columns))
           (found (eliminate matrix unknowns)))
      (loop for i from found below rows
            unless (zerop (aref matrix i unknowns))
              do (error 'no-solution))
      (when (< found unknowns)
        (error 'many-solutions))
      (let ((solution (make-array unknowns)))
        (dotimes (i unknowns solution)
          (setf (aref solution i) (aref matrix i unknowns)))))))
```

### In the REPL

```lisp
(load "equations.lisp")

(load "matrices.lisp")

(defparameter *trade* #2A((3 2 13)
                          (1 4 11)))

(solve *trade*)

(transform #2A((3 2) (1 4)) (solve *trade*))

(solve #2A((2 1 -1 8)
           (-3 -1 2 -11)
           (-2 1 2 -3)))

(solve #2A((3 2 1) (1 4 1)))

(solve #2A((0 1 2) (1 0 3)))

(solve #2A((1 1 2) (1 1 3)))

(solve #2A((1 1 2) (2 2 4)))

(solve #2A((1/10 3/10 1) (3/10 9/10 3)))

(solve #2A((0.1d0 0.3d0 1d0) (0.3d0 0.9d0 3d0)))
```

### What You Should See

```lisp
* (load "equations.lisp")
T

* (load "matrices.lisp")
T

* (defparameter *trade* #2A((3 2 13)
                            (1 4 11)))
*TRADE*

* (solve *trade*)
#(3 2)

* (transform #2A((3 2) (1 4)) (solve *trade*))
#(13 11)

* (solve #2A((2 1 -1 8)
             (-3 -1 2 -11)
             (-2 1 2 -3)))
#(2 3 -1)

* (solve #2A((3 2 1) (1 4 1)))
#(1/5 1/5)

* (solve #2A((0 1 2) (1 0 3)))
#(3 2)

* (solve #2A((1 1 2) (1 1 3)))
;; Error (ERROR): These equations contradict each other.

* (solve #2A((1 1 2) (2 2 4)))
;; Error (ERROR): These equations have more than one solution.

* (solve #2A((1/10 3/10 1) (3/10 9/10 3)))
;; Error (ERROR): These equations have more than one solution.

* (solve #2A((0.1d0 0.3d0 1d0) (0.3d0 0.9d0 3d0)))
#(10.0d0 0.0d0)
```

A fur costs 3 credits, and a jewel costs 2.  You can check any solution by multiplying the matrix of the unknowns by it, which gives you the totals back again.

For each column, `eliminate` looks for a row that isn't zero there, which is called the *pivot*, and moves it into place.  It then divides that row so that the pivot becomes 1, and subtracts the right multiple of it from every other row, leaving zeros in the rest of the column.  Since these functions modify the matrix, `solve` makes a copy of it first, so you can use the same equations again.

Not every system has a solution.  If one equation says that two prices add up to 2, and another says that they add up to 3, there is no way for both of them to be true.  When the second equation is only a multiple of the first, it tells you nothing new, and there are infinitely many solutions.  Each of these has its own condition, as you learned to define in Exercise 1.19.14, so a program that calls `solve` can handle them separately.

The last two examples are the same system, written with ratios and then with floats.  With exact arithmetic, `solve` recognizes that the second equation is three times the first.  With floats, a rounding error leaves a tiny number where there would have been a zero, and what you get back is one solution out of many, with no sign that there was anything wrong.  This is why exact ratios are so valuable, and why the libraries that solve large systems with floats take a lot more care in choosing their pivots.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-16-perspective/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-18-inverses/">Next &raquo;</a><li>
</ul>
