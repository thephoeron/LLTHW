<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Determinants and Inverses</li>
</ol>

## Exercise 1.27.18

# Determinants and Inverses

A transformation can make a shape larger or smaller, and the *determinant* of its matrix tells you by how much.  With a determinant of 6, every shape ends up with six times its original area, or in three dimensions, six times its volume.  When the determinant is negative, the shape has also been reflected, and when it's zero, everything has been flattened, with no area left at all.

The *inverse* of a matrix is the transformation that undoes it.  You can find both of them with the functions you wrote in the last exercise.

### In the File

Add to the end of `equations.lisp`:

```lisp
(define-condition no-inverse (error)
  ()
  (:documentation "Signalled when a transformation can't be undone.")
  (:report "This matrix has no inverse."))

(defun determinant (matrix)
  "Return the determinant of MATRIX, which has to be square."
  (let ((matrix (copy-matrix matrix))
        (size (array-dimension matrix 0))
        (result 1))
    (dotimes (column size result)
      (let ((pivot (find-pivot matrix column column)))
        (unless pivot
          (return 0))
        (unless (= pivot column)
          (swap-rows matrix pivot column)
          (setf result (- result)))
        (setf result (* result (aref matrix column column)))
        (loop for i from (1+ column) below size
              do (subtract-row matrix i column
                               (/ (aref matrix i column)
                                  (aref matrix column column))))))))

(defun inverse (matrix)
  "Return the matrix that undoes MATRIX, or signal NO-INVERSE."
  (let* ((size (array-dimension matrix 0))
         (work (make-array (list size (* 2 size)) :initial-element 0))
         (result (make-array (list size size))))
    (dotimes (i size)
      (setf (aref work i (+ size i)) 1)
      (dotimes (j size)
        (setf (aref work i j) (aref matrix i j))))
    (when (< (eliminate work size) size)
      (error 'no-inverse))
    (dotimes (i size result)
      (dotimes (j size)
        (setf (aref result i j) (aref work i (+ size j)))))))
```

### In the REPL

```lisp
(load "equations.lisp")

(load "matrices.lisp")

(determinant #2A((2 0) (0 3)))

(determinant #2A((1 0) (0 -1)))

(determinant #2A((0 -1) (1 0)))

(defparameter *m* #2A((3 2) (1 4)))

(determinant *m*)

(inverse *m*)

(matrix-multiply *m* (inverse *m*))

(transform (inverse *m*) #(13 11))

(= (determinant (matrix-multiply *m* *m*))
   (* (determinant *m*) (determinant *m*)))

(defparameter *flat* #2A((1 2) (2 4)))

(determinant *flat*)

(mapcar (lambda (v) (transform *flat* v)) '(#(1 0) #(0 1) #(5 -2)))

(inverse *flat*)
```

### What You Should See

```lisp
* (load "equations.lisp")
T

* (load "matrices.lisp")
T

* (determinant #2A((2 0) (0 3)))
6

* (determinant #2A((1 0) (0 -1)))
-1

* (determinant #2A((0 -1) (1 0)))
1

* (defparameter *m* #2A((3 2) (1 4)))
*M*

* (determinant *m*)
10

* (inverse *m*)
#2A((2/5 -1/5) (-1/10 3/10))

* (matrix-multiply *m* (inverse *m*))
#2A((1 0) (0 1))

* (transform (inverse *m*) #(13 11))
#(3 2)

* (= (determinant (matrix-multiply *m* *m*))
     (* (determinant *m*) (determinant *m*)))
T

* (defparameter *flat* #2A((1 2) (2 4)))
*FLAT*

* (determinant *flat*)
0

* (mapcar (lambda (v) (transform *flat* v)) '(#(1 0) #(0 1) #(5 -2)))
(#(1 2) #(2 4) #(1 2))

* (inverse *flat*)
;; Error (ERROR): This matrix has no inverse.
```

Turning a shape doesn't change its size, so the determinant of a quarter turn is 1.  When you combine two transformations, the determinants are multiplied together, as you would expect from a measure of how much each one stretches a shape.

To find the inverse, you write the matrix next to an *identity matrix*, which has 1 along its diagonal and 0 everywhere else, and leaves everything where it is.  By the time `eliminate` has turned the left side into an identity matrix, the same steps have turned the right side into the inverse.

A matrix multiplied by its inverse is the identity matrix, since doing something and then undoing it changes nothing.  Multiplying the inverse by a column of totals also solves the equations from the last exercise in one step, which is convenient when you have the same equations to solve for many different totals.

`*flat*` moves every point onto a single line, where the second element is always twice the first.  Many different points end up in the same place, `#(1 0)` and `#(5 -2)` among them, and there is no way to tell which one you started from.  Its determinant is zero, and so it has no inverse.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-17-equations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-19-change/">Next &raquo;</a><li>
</ul>
