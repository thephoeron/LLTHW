<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Vectors</li>
</ol>

## Exercise 1.27.12

# Vectors

In mathematics, a *vector* is a list of numbers that describes a quantity with a direction, such as a position in space, or the speed of a ship in each dimension.  You can represent one with a Common Lisp vector, as introduced in Chapter 1.7, and with the function `map`, you can write each of the basic operations in a single line.

### In the File

Create `vectors.lisp`:

```lisp
(defun check-same-size (a b)
  "Signal an error unless the vectors A and B are the same size."
  (unless (= (length a) (length b))
    (error "~S and ~S are not the same size." a b)))

(defun v+ (a b)
  "Return the sum of the vectors A and B."
  (check-same-size a b)
  (map 'vector #'+ a b))

(defun v- (a b)
  "Return the vector that goes from B to A."
  (check-same-size a b)
  (map 'vector #'- a b))

(defun scale (factor v)
  "Return the vector V, made FACTOR times as long."
  (map 'vector (lambda (x) (* factor x)) v))

(defun magnitude (v)
  "Return the length of the vector V."
  (sqrt (reduce #'+ (map 'vector (lambda (x) (* x x)) v))))

(defun distance (a b)
  "Return the distance between the positions A and B."
  (magnitude (v- a b)))

(defun direction (v)
  "Return a vector that points the same way as V, with a length of 1."
  (scale (/ (magnitude v)) v))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defparameter *stone* #(100 200 50))

(defparameter *velocity* #(3 -2 1))

(v+ *stone* *velocity*)

(v+ *stone* (scale 60 *velocity*))

(defparameter *rock* #(400 200 450))

(v- *rock* *stone*)

(distance *stone* *rock*)

(direction (v- *rock* *stone*))

(magnitude #(1 1 1 1))

(map 'vector #'+ #(1 2 3) #(10 20))

(v+ #(1 2 3) #(10 20))

(direction #(0 0 0))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defparameter *stone* #(100 200 50))
*STONE*

* (defparameter *velocity* #(3 -2 1))
*VELOCITY*

* (v+ *stone* *velocity*)
#(103 198 51)

* (v+ *stone* (scale 60 *velocity*))
#(280 80 110)

* (defparameter *rock* #(400 200 450))
*ROCK*

* (v- *rock* *stone*)
#(300 0 400)

* (distance *stone* *rock*)
500.0

* (direction (v- *rock* *stone*))
#(0.6 0.0 0.8)

* (magnitude #(1 1 1 1))
2.0

* (map 'vector #'+ #(1 2 3) #(10 20))
#(11 22)

* (v+ #(1 2 3) #(10 20))
;; Error (SIMPLE-ERROR): #(1 2 3) and #(10 20) are not the same size.

* (direction #(0 0 0))
;; Error (DIVISION-BY-ZERO): arithmetic error DIVISION-BY-ZERO signalled Operation was (/ 1.0 0.0).
```

After sixty seconds at a constant velocity, the *Rolling Stone* has moved by sixty times its velocity, so you can find its new position with a single `scale` and a single `v+`.  To find out which way the asteroid is, you subtract your own position from its position, and `direction` then gives you the way to point, without the distance.

Seen from above, using only the first and third dimensions, the two calculations look like this:

<picture>![The Rolling Stone near the bottom left, with a short arrow to where it will be in sixty seconds, and a long arrow to the asteroid at the top](/static/img/1-27-12-ships.svg)</picture>

A vector can stand for a position, like the two dots, or for the way from one position to another, like the two arrows.  The numbers look the same, but it helps to keep track of which kind you have.

`magnitude` is the Pythagorean theorem from the last exercise, extended to any number of dimensions.  Nothing in these functions depends on the vector having two or three elements, and in fields such as machine learning, it's common to work with vectors of several hundred.

The word "length" now has two meanings.  The *length* of a Common Lisp vector is the number of elements in it, and the length of a mathematical vector is how far it reaches, which is why we are using the name `magnitude` for the second.

When its arguments are of different lengths, `map` stops at the end of the shortest one, and gives you a result with the missing dimensions quietly left out.  With `check-same-size`, you get an error at the point where the mistake was made.  A vector of zeros is a different kind of problem, since it doesn't point anywhere, and trying to find its direction leads to a division by zero.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-11-triangles/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-13-between-vectors/">Next &raquo;</a><li>
</ul>
