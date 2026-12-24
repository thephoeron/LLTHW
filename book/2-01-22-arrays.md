<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Array Programming</li>
</ol>

## Exercise 2.1.22

# Array Programming


*Array programming* treats a whole array as a single value, and lets one operation apply to every element at once.  It began with Kenneth Iverson's APL, where a single line can do the work of several nested loops, and it lives on in the vector instructions of modern processors, in GPUs, and in libraries like NumPy.  The frame is the habit of thinking in whole arrays instead of in elements.

Common Lisp's sequence functions already let you work this way with vectors.  `map` applies a function to corresponding elements of several vectors at once, `reduce` folds a vector into one value, and together they say what happens to every element without a loop or an index in sight.

### In the REPL

```lisp
(defparameter *quantities* #(2 12 1 3))

(defparameter *prices* #(3 1/2 2 1))

(map 'vector #'* *quantities* *prices*)

(reduce #'+ (map 'vector #'* *quantities* *prices*))

(defun outer (function a b)
  "Return the table of FUNCTION applied to every element of A and every
element of B, as a two-dimensional array."
  (let ((table (make-array (list (length a) (length b)))))
    (dotimes (i (length a) table)
      (dotimes (j (length b))
        (setf (aref table i j) (funcall function (aref a i) (aref b j)))))))

(outer #'* #(1 2 3) #(1 2 3 4))

(map 'vector (lambda (cost) (if (> cost 5) :check :ok))
     (map 'vector #'* *quantities* *prices*))
```

### What You Should See

```lisp
* (defparameter *quantities* #(2 12 1 3))
*QUANTITIES*

* (defparameter *prices* #(3 1/2 2 1))
*PRICES*

* (map 'vector #'* *quantities* *prices*)
#(6 6 2 3)

* (reduce #'+ (map 'vector #'* *quantities* *prices*))
17

* (defun outer (function a b)
    "Return the table of FUNCTION applied to every element of A and every
element of B, as a two-dimensional array."
    (let ((table (make-array (list (length a) (length b)))))
      (dotimes (i (length a) table)
        (dotimes (j (length b))
          (setf (aref table i j) (funcall function (aref a i) (aref b j)))))))
OUTER

* (outer #'* #(1 2 3) #(1 2 3 4))
#2A((1 2 3 4) (2 4 6 8) (3 6 9 12))

* (map 'vector (lambda (cost) (if (> cost 5) :check :ok))
       (map 'vector #'* *quantities* *prices*))
#(:CHECK :CHECK :OK :OK)
```

Multiplying the quantities by the prices is one call to `map`, and the total is one call to `reduce`: the dot product of two vectors, which is how an array programmer would write a bill.  `outer` builds the *outer product*, a table of every element of one vector combined with every element of the other, which is a single symbol in APL and the starting point of a great deal of array code.  The last form maps a test over a whole vector of costs at once and gets back a vector of answers.

The difference between this and real array programming is what happens underneath.  Here, `map` still loops over the elements one at a time, and each intermediate vector is built in full.  An array language, or a library like Petalisp, sees the whole expression, fuses the operations, and runs them on many elements at once, on a vector unit or a GPU.  Chapter 2.18 covers vector Lisps, including April, an APL that compiles to Common Lisp, and Chapter 2.19 covers data-parallel Lisps, which spread array operations across many processors.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-21-probabilistic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-23-reflection-aspects/">Next &raquo;</a><li>
</ul>
