<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Alpha and Beta</li>
</ol>

## Exercise 2.19.14

# Alpha and Beta


Connection Machine Lisp has two operators for working on xappings in parallel, written with Greek letters.  *Alpha*, α, applies a function to xappings index by index: `α+` applied to two xappings adds the values at each index the two have in common, all at once, giving a xapping of the sums.  A plain value under α is a constant xapping, with that value at every index, so `(α+ x 1)` adds one everywhere, as `!!` made constants for pvars.  *Beta*, β, goes the other way, combining values: given one xapping, `(β+ x)` sums all its values, a reduction; given two, `(β+ keys values)` sends each value to the index named by the key at the same index, combining any that arrive together, which is `*pset` with a combiner, for xappings.

Common Lisp can't read Greek letters as operators of this kind, so here α and β are functions, `alpha` and `beta`, taking the function to apply first.

Add to the end of `xapping.lisp`:

```lisp
(defun alpha (function &rest arguments)
  "Return a xapping of FUNCTION applied, at every index common to all of ARGUMENTS that are xappings,
to their values there, with any other argument used as a constant at every index."
  (let* ((xappings (remove-if-not (lambda (argument) (typep argument 'xapping)) arguments))
         (result (make-instance 'xapping)))
    (when xappings
      (maphash (lambda (index value)
                 (declare (ignore value))
                 (when (every (lambda (xapping) (nth-value 1 (gethash index (xapping-table xapping)))) xappings)
                   (setf (gethash index (xapping-table result))
                         (apply function (mapcar (lambda (argument)
                                                   (if (typep argument 'xapping) (xref argument index) argument))
                                                 arguments)))))
               (xapping-table (first xappings))))
    result))

(defun beta (function xapping &optional values)
  "With one xapping, return the combination of its values by FUNCTION; with VALUES as well, return a
xapping in which each value of VALUES is sent to the index that XAPPING has at the same index,
combining values that arrive at the same index with FUNCTION."
  (if (null values)
      (reduce function (mapcar #'cdr (xapping-pairs xapping)))
      (let ((result (make-instance 'xapping)))
        (loop for (index . key) in (xapping-pairs xapping)
              do (multiple-value-bind (value found) (gethash index (xapping-table values))
                   (when found
                     (multiple-value-bind (old arrived) (gethash key (xapping-table result))
                       (setf (gethash key (xapping-table result))
                             (if arrived (funcall function old value) value))))))
        result)))
```

### In the REPL

```lisp
(load "xapping.lisp")

(defparameter *cargo* (xapping 'ice 120 'wheat 40 'steel 15))

(defparameter *price* (xapping 'ice 3 'wheat 9 'steel 20 'water 1))

(alpha #'* *cargo* *price*)

(alpha #'+ *cargo* 1)

(beta #'+ (alpha #'* *cargo* *price*))

(defparameter *destinations* (xapping 'ice 'terra 'wheat 'terra 'steel 'luna))

(beta #'+ *destinations* *cargo*)

(beta #'max (xvector 3 1 4 1 5 9 2 6))
```

### What You Should See

```lisp
* (load "xapping.lisp")
T

* (defparameter *cargo* (xapping 'ice 120 'wheat 40 'steel 15))
*CARGO*

* (defparameter *price* (xapping 'ice 3 'wheat 9 'steel 20 'water 1))
*PRICE*

* (alpha #'* *cargo* *price*)
{ICE->360 STEEL->300 WHEAT->360}

* (alpha #'+ *cargo* 1)
{ICE->121 STEEL->16 WHEAT->41}

* (beta #'+ (alpha #'* *cargo* *price*))
1020

* (defparameter *destinations* (xapping 'ice 'terra 'wheat 'terra 'steel 'luna))
*DESTINATIONS*

* (beta #'+ *destinations* *cargo*)
{LUNA->15 TERRA->160}

* (beta #'max (xvector 3 1 4 1 5 9 2 6))
9
```

`alpha` multiplied cargo by price at the three indices both xappings have; water, which has a price and no cargo, dropped out, because α works on the indices in common.  Adding a constant added it everywhere.  β with one argument summed the values, the cargo's total worth; with two, it sent each cargo's tonnage to its destination, and the tonnages bound for Terra added up there, as values sent to the same place combine.

These two operators, with xappings, were meant to be all the parallelism a program needed: every operation the earlier exercises built for pvars, elementwise operations, reductions and router sends, is α or β of something.  Connection Machine Lisp never became Thinking Machines' product, which *Lisp did instead, but its ideas are easy to recognize in the *map-reduce* style of programming that runs on clusters of computers today, where α is the map, and β, with keys, is the shuffle and the reduce.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-13-xappings/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-15-language/">Next &raquo;</a><li>
</ul>
