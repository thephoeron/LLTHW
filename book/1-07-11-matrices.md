<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Matrices</li>
</ol>

## Exercise 1.7.11

# Matrices

A two-dimensional array of numbers is a *matrix*, and matrices are where multi-dimensional arrays earn their keep.  To work through every element of one, you need to loop over its rows and columns.  You'll learn Lisp's looping constructs properly in Chapter 1.16, but one of them is too useful to wait for: `dotimes` runs its body once for each integer from 0 up to, but not including, a count, binding a variable to each integer in turn.  An optional third element is the result form, which `dotimes` returns when it finishes.

### In the REPL

```lisp
(defparameter *grid* #2A((1 2 3)
                         (4 5 6)))

(aref *grid* 1 0)

(dotimes (i 3)
  (print i))

(defun transpose (matrix)
  (let ((result (make-array (reverse (array-dimensions matrix)))))
    (dotimes (i (array-dimension matrix 0) result)
      (dotimes (j (array-dimension matrix 1))
        (setf (aref result j i) (aref matrix i j))))))

(transpose *grid*)

(transpose (transpose *grid*))

(equalp *grid* (transpose (transpose *grid*)))

(equal *grid* (transpose (transpose *grid*)))

(transpose (vector 1 2 3))
```

### What You Should See

```lisp
* (defparameter *grid* #2A((1 2 3)
                           (4 5 6)))
*GRID*

* (aref *grid* 1 0)
4

* (dotimes (i 3)
    (print i))

0 
1 
2 
NIL

* (defun transpose (matrix)
    (let ((result (make-array (reverse (array-dimensions matrix)))))
      (dotimes (i (array-dimension matrix 0) result)
        (dotimes (j (array-dimension matrix 1))
          (setf (aref result j i) (aref matrix i j))))))
TRANSPOSE

* (transpose *grid*)
#2A((1 4) (2 5) (3 6))

* (transpose (transpose *grid*))
#2A((1 2 3) (4 5 6))

* (equalp *grid* (transpose (transpose *grid*)))
T

* (equal *grid* (transpose (transpose *grid*)))
NIL

* (transpose (vector 1 2 3))
;; Error (SIMPLE-ERROR): Vector axis is not zero: 1
```

`dotimes` binds `i` to 0, 1 and 2, printing each one, and then returns `nil`, because you gave it no result form.

`transpose` flips a matrix over its diagonal, so the element at row `i`, column `j` of the original ends up at row `j`, column `i` of the result.  It makes the result with the dimensions reversed, so a matrix of two rows and three columns becomes one of three rows and two columns.  Then it nests one `dotimes` inside another to visit every element, and returns `result` as the outer loop's result form.

Transposing twice gets you back where you started, but notice how you have to check that.  `equal` compares arrays by identity, except for strings and bit-vectors, so it says two separate arrays are different even when every element matches.  `equalp` compares arrays element by element.

A vector has only one axis, so asking for its axis number 1 makes no sense, and `transpose` fails on a vector.  The Standard requires an axis number less than the array's rank; SBCL signals an error when it isn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-10-concatenating/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-12-matrix-multiplication/">Next &raquo;</a><li>
</ul>
