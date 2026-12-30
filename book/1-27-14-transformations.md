<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Transformations</li>
</ol>

## Exercise 1.27.14

# Transformations

In Exercise 1.7.12, you multiplied two matrices together without much explanation of what it was for.  One of the most important uses for a matrix is to describe a *transformation*, such as turning, stretching, or reflecting a shape.  When you multiply a matrix by a vector, you get the position that the vector is moved to.

### In the File

Create `matrices.lisp`:

```lisp
(defun matrix-multiply (a b)
  "Return the product of the matrices A and B."
  (let ((n (array-dimension a 0))
        (m (array-dimension a 1))
        (p (array-dimension b 1)))
    (unless (= m (array-dimension b 0))
      (error "Can't multiply a ~Dx~D matrix by a ~Dx~D matrix."
             n m (array-dimension b 0) p))
    (let ((result (make-array (list n p) :initial-element 0)))
      (dotimes (i n result)
        (dotimes (j p)
          (dotimes (k m)
            (incf (aref result i j)
                  (* (aref a i k) (aref b k j)))))))))

(defun transform (matrix v)
  "Return the vector that MATRIX moves the vector V to."
  (destructuring-bind (rows columns) (array-dimensions matrix)
    (unless (= columns (length v))
      (error "Can't transform ~S with a ~Dx~D matrix." v rows columns))
    (let ((result (make-array rows :initial-element 0)))
      (dotimes (i rows result)
        (dotimes (j columns)
          (incf (aref result i)
                (* (aref matrix i j) (aref v j))))))))

(defun rotation (angle)
  "Return the matrix that turns a flat shape by ANGLE, in radians."
  (let ((cos (cos angle))
        (sin (sin angle)))
    (make-array '(2 2) :initial-contents (list (list cos (- sin))
                                               (list sin cos)))))
```

### In the REPL

```lisp
(load "matrices.lisp")

(defparameter *shape* '(#(0 0) #(4 0) #(4 1)))

(defun transform-all (matrix shape)
  (mapcar (lambda (v) (transform matrix v)) shape))

(transform-all #2A((2 0) (0 2)) *shape*)

(defparameter *reflect* #2A((1 0) (0 -1)))

(transform-all *reflect* *shape*)

(defparameter *turn* #2A((0 -1) (1 0)))

(transform-all *turn* *shape*)

(transform (rotation (/ pi 2)) #(4 1))

(transform-all *turn* (transform-all *reflect* *shape*))

(transform-all (matrix-multiply *turn* *reflect*) *shape*)

(transform-all (matrix-multiply *reflect* *turn*) *shape*)

(transform *turn* #(1 2 3))
```

### What You Should See

```lisp
* (load "matrices.lisp")
T

* (defparameter *shape* '(#(0 0) #(4 0) #(4 1)))
*SHAPE*

* (defun transform-all (matrix shape)
    (mapcar (lambda (v) (transform matrix v)) shape))
TRANSFORM-ALL

* (transform-all #2A((2 0) (0 2)) *shape*)
(#(0 0) #(8 0) #(8 2))

* (defparameter *reflect* #2A((1 0) (0 -1)))
*REFLECT*

* (transform-all *reflect* *shape*)
(#(0 0) #(4 0) #(4 -1))

* (defparameter *turn* #2A((0 -1) (1 0)))
*TURN*

* (transform-all *turn* *shape*)
(#(0 0) #(0 4) #(-1 4))

* (transform (rotation (/ pi 2)) #(4 1))
#(-0.9999999999999998d0 4.0d0)

* (transform-all *turn* (transform-all *reflect* *shape*))
(#(0 0) #(0 4) #(1 4))

* (transform-all (matrix-multiply *turn* *reflect*) *shape*)
(#(0 0) #(0 4) #(1 4))

* (transform-all (matrix-multiply *reflect* *turn*) *shape*)
(#(0 0) #(0 -4) #(-1 -4))

* (transform *turn* #(1 2 3))
;; Error (SIMPLE-ERROR): Can't transform #(1 2 3) with a 2x2 matrix.
```

You can read a matrix by its columns.  The first column is where the point `#(1 0)` ends up, and the second is where `#(0 1)` ends up, and everything else follows from those two.  In `*turn*`, the point to the east moves to the north, and the point to the north moves to the west, which is a quarter turn.

`rotation` returns the matrix for any other angle.  It's made from the same sine and cosine that `cis` returned in Exercise 1.27.9, and turning a point with either one gives you the same result, apart from a small rounding error.

The real advantage of matrices is that you can combine them.  By multiplying two matrices together, you get a single matrix that does the work of both, and however many transformations a shape has to go through, each point only has to be multiplied once.  The transformation that is applied first goes last, closest to the vector, as it does with nested function calls.

The order also matters.  Reflecting the shape and then turning it gives you a different result from turning it and then reflecting it, which you can see by comparing the last two lists of points.

In this graph, the shape is numbered in the order that you move it:

<picture>![A thin triangle, reflected and then turned, which ends up pointing upwards, and the same triangle, turned and then reflected, which ends up pointing downwards](/static/img/1-27-14-order.svg)</picture>

<ul class="pager">
  <li class="previous"><a href="/book/1-27-13-between-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-15-space/">Next &raquo;</a><li>
</ul>
