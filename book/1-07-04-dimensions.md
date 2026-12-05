<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">More Arrays: Dimensions and Rank</li>
</ol>

## Exercise 1.7.4

# More Arrays: Dimensions and Rank

To make an array of more than one dimension, give `make-array` a list of dimensions instead of a single number.  The number of dimensions is the array's *rank*: a vector has rank 1, a grid of rows and columns has rank 2, and so on.  `aref` then takes one index for each dimension, in order.  A two-dimensional array can be typed and printed with the `#2A` syntax, as a list of its rows.

### In the REPL

```lisp
(defparameter *checkpoints* (make-array '(2 3) :initial-element 0))

*checkpoints*

(array-rank *checkpoints*)

(array-dimensions *checkpoints*)

(array-dimension *checkpoints* 1)

(array-total-size *checkpoints*)

(setf (aref *checkpoints* 1 2) 'winnipeg)

*checkpoints*

(row-major-aref *checkpoints* 5)

(array-rank (vector 1 2 3))

(array-dimensions "Friday")

(aref *checkpoints* 2 0)
```

### What You Should See

```lisp
* (defparameter *checkpoints* (make-array '(2 3) :initial-element 0))
*CHECKPOINTS*

* *checkpoints*
#2A((0 0 0) (0 0 0))

* (array-rank *checkpoints*)
2

* (array-dimensions *checkpoints*)
(2 3)

* (array-dimension *checkpoints* 1)
3

* (array-total-size *checkpoints*)
6

* (setf (aref *checkpoints* 1 2) 'winnipeg)
WINNIPEG

* *checkpoints*
#2A((0 0 0) (0 0 WINNIPEG))

* (row-major-aref *checkpoints* 5)
WINNIPEG

* (array-rank (vector 1 2 3))
1

* (array-dimensions "Friday")
(6)

* (aref *checkpoints* 2 0)
;; Error (TYPE-ERROR): Invalid index 2 for axis 0 of (SIMPLE-ARRAY T (2 3)), should be a non-negative integer below 2.
```

`*checkpoints*` has two rows of three columns, and each of these functions describes that shape: `array-rank` counts the dimensions, `array-dimensions` lists them, `array-dimension` gives one of them by its *axis* number, counting from zero, and `array-total-size` multiplies them all together.

Behind the grid, the elements are stored one row after another, in *row-major order*.  `row-major-aref` reaches into that order with a single index, so element 5, the last one, is the `winnipeg` you put at row 1, column 2.

Vectors fit the same scheme---a vector is an array of rank 1, so `array-dimensions` of a string is a list holding its length.  And the last form asks for row 2 of a grid that has only rows 0 and 1.  As with vectors, SBCL signals the error, but the Standard doesn't require it.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-03-element-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-05-fill-pointers/">Next &raquo;</a><li>
</ul>
