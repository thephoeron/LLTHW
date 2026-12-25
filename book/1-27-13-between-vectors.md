<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Angles between Vectors</li>
</ol>

## Exercise 1.27.13

# Angles between Vectors

You can multiply two vectors together by multiplying each pair of elements, and adding up the results.  This is called the *dot product*, and although it only gives you a single number, it tells you a lot about how the two vectors are related.

### In the File

Add to the end of `vectors.lisp`:

```lisp
(defun dot (a b)
  "Return the dot product of the vectors A and B."
  (check-same-size a b)
  (reduce #'+ (map 'vector #'* a b)))

(defun similarity (a b)
  "Return the cosine of the angle between A and B, from -1 to 1."
  (/ (dot a b)
     (* (magnitude a) (magnitude b))))

(defun angle-between (a b)
  "Return the angle between the vectors A and B, in radians."
  (acos (max -1 (min 1 (similarity a b)))))
```

### In the REPL

```lisp
(load "geometry.lisp")

(load "vectors.lisp")

(dot #(1 2 3) #(4 5 6))

(dot #(3 1) #(-1 3))

(degrees (angle-between #(3d0 1d0) #(-1d0 3d0)))

(degrees (angle-between #(1d0 0d0) #(1d0 1d0)))

(similarity #(1 2 3) #(-1 -2 -3))

(similarity #(0.1d0 0.7d0) #(0.1d0 0.7d0))

(acos 1.0000000000000002d0)

(defparameter *cargo*
  '((:jubbul . #(90 5 10))
    (:hekate . #(4 80 60))
    (:woolamurra . #(45 3 4))))

(defun cargo (planet)
  (cdr (assoc planet *cargo*)))

(similarity (cargo :jubbul) (cargo :woolamurra))

(similarity (cargo :jubbul) (cargo :hekate))

(distance (cargo :jubbul) (cargo :woolamurra))
```

### What You Should See

```lisp
* (load "geometry.lisp")
T

* (load "vectors.lisp")
T

* (dot #(1 2 3) #(4 5 6))
32

* (dot #(3 1) #(-1 3))
0

* (degrees (angle-between #(3d0 1d0) #(-1d0 3d0)))
90.0d0

* (degrees (angle-between #(1d0 0d0) #(1d0 1d0)))
45.00000000000001d0

* (similarity #(1 2 3) #(-1 -2 -3))
-0.99999994

* (similarity #(0.1d0 0.7d0) #(0.1d0 0.7d0))
1.0000000000000002d0

* (acos 1.0000000000000002d0)
#C(0.0d0 2.1073424255447017d-8)

* (defparameter *cargo*
    '((:jubbul . #(90 5 10))
      (:hekate . #(4 80 60))
      (:woolamurra . #(45 3 4))))
*CARGO*

* (defun cargo (planet)
    (cdr (assoc planet *cargo*)))
CARGO

* (similarity (cargo :jubbul) (cargo :woolamurra))
0.9996968

* (similarity (cargo :jubbul) (cargo :hekate))
0.14983863

* (distance (cargo :jubbul) (cargo :woolamurra))
45.442272
```

When the dot product is zero, the two vectors are at right angles to each other.  When it's positive, they point in roughly the same direction, and when it's negative, in roughly opposite directions.

By dividing the dot product by both of the magnitudes, you get the cosine of the angle between the vectors, no matter how long they are.  Because of rounding errors, a result that is supposed to be exactly 1 can come out a tiny bit larger, and as you saw in Exercise 1.27.11, `acos` would then return a complex number.  With `max` and `min`, `angle-between` keeps the cosine within the range where the angle is a real one.

The last few examples have nothing to do with geometry.  Each vector lists how many tons of furs, jewels, and machinery a planet buys in a year.  Woolamurra buys about half as much as Jubbul, so the distance between their vectors is large, but they buy goods in almost the same proportions, and the cosine is close to 1.  Hekate has very different needs, and the cosine is much smaller.

This use of the dot product is called *cosine similarity*, and it's one of the standard ways to measure how alike two lists of numbers are.  Many search engines and recommendation systems work by turning documents or products into vectors, and looking for the ones that point in the same direction, as we will see with vector databases in Chapter 3.12.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-12-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-14-transformations/">Next &raquo;</a><li>
</ul>
