<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Displaced Arrays</li>
</ol>

## Exercise 1.7.8

# Displaced Arrays

A *displaced array* has no storage of its own.  It shares the storage of another array, starting at some offset, so it acts as a window onto part of that array.  Pass `make-array` the `:displaced-to` argument with the array to share, and `:displaced-index-offset` with the index where the window starts.  You saw in Exercise 1.4.18 that lists can share structure; displaced arrays are how arrays do it.

### In the REPL

```lisp
(defparameter *household* (vector "Anita" "Liz" "Vickie" "Bertie" "Brian" "Douglas" "Ellen"))

(defparameter *adults* (make-array 6 :displaced-to *household*))

*adults*

(defparameter *sons* (make-array 3 :displaced-to *household* :displaced-index-offset 3))

*sons*

(setf (aref *sons* 0) "Albert")

*household*

(setf (aref *household* 4) "Brian Davidson")

*sons*

(array-displacement *sons*)

(make-array 5 :displaced-to *household* :displaced-index-offset 3)
```

### What You Should See

```lisp
* (defparameter *household* (vector "Anita" "Liz" "Vickie" "Bertie" "Brian" "Douglas" "Ellen"))
*HOUSEHOLD*

* (defparameter *adults* (make-array 6 :displaced-to *household*))
*ADULTS*

* *adults*
#("Anita" "Liz" "Vickie" "Bertie" "Brian" "Douglas")

* (defparameter *sons* (make-array 3 :displaced-to *household* :displaced-index-offset 3))
*SONS*

* *sons*
#("Bertie" "Brian" "Douglas")

* (setf (aref *sons* 0) "Albert")
"Albert"

* *household*
#("Anita" "Liz" "Vickie" "Albert" "Brian" "Douglas" "Ellen")

* (setf (aref *household* 4) "Brian Davidson")
"Brian Davidson"

* *sons*
#("Albert" "Brian Davidson" "Douglas")

* (array-displacement *sons*)
#("Anita" "Liz" "Vickie" "Albert" "Brian Davidson" "Douglas" "Ellen")
3

* (make-array 5 :displaced-to *household* :displaced-index-offset 3)
;; Error (SIMPLE-ERROR): The :DISPLACED-TO array is too small.
```

`*adults*` is a window onto the first six elements of `*household*`, and `*sons*` is a window onto three elements starting at index 3.  Neither one copies anything.  When you change the first element of `*sons*` to `"Albert"`, the change shows up in `*household*`, because there is only one element to change---and changing `*household*` shows up in `*sons*` the same way.  `array-displacement` returns two values: the array a displaced array shares, and the offset where it starts.

This sharing is both the power and the danger of displaced arrays.  It saves memory and time when you need to work on part of a big array, but code that writes through one array changes what every other window onto it sees.

A window can't reach past the end of the array it shares: three elements from index 3 fit in a vector of seven, but five don't.  The Standard requires the window to fit, and SBCL signals an error when it doesn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-07-simple-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-09-splitting/">Next &raquo;</a><li>
</ul>
