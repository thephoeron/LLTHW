<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Angles and Triangles</li>
</ol>

## Exercise 1.27.11

# Angles and Triangles

The trigonometric functions from Exercise 1.6.15 all work in radians, while most people think in degrees.  In this exercise, we will be writing the conversions, along with a few functions for finding the sides and angles of a triangle, which is what most practical geometry comes down to.

### In the File

Add to the end of `geometry.lisp`:

```lisp
(defun radians (degrees)
  "Convert DEGREES to radians."
  (/ (* degrees pi) 180))

(defun degrees (radians)
  "Convert RADIANS to degrees."
  (/ (* radians 180) pi))

(defun hypotenuse (a b)
  "Return the longest side of a right-angled triangle with sides A and B."
  (sqrt (+ (* a a) (* b b))))

(defun angle-opposite (a b c)
  "Return the angle opposite side A of a triangle with sides A, B and C."
  (acos (/ (- (+ (* b b) (* c c)) (* a a))
           (* 2d0 b c))))
```

### In the REPL

```lisp
(load "geometry.lisp")

(sin 30)

(sin (radians 30))

(hypotenuse 3 4)

(degrees (angle-opposite 5 3 4))

(defparameter *angles*
  (list (angle-opposite 7 5 6) (angle-opposite 5 6 7) (angle-opposite 6 7 5)))

(mapcar #'degrees *angles*)

(close-to-p (reduce #'+ *angles*) pi)

(degrees (atan 1d0 1d0))

(degrees (atan -1d0 -1d0))

(degrees (atan (/ -1d0 -1d0)))

(angle-opposite 10 3 4)
```

### What You Should See

```lisp
* (load "geometry.lisp")
T

* (sin 30)
-0.9880316

* (sin (radians 30))
0.49999999999999994d0

* (hypotenuse 3 4)
5.0

* (degrees (angle-opposite 5 3 4))
90.0d0

* (defparameter *angles*
    (list (angle-opposite 7 5 6) (angle-opposite 5 6 7) (angle-opposite 6 7 5)))
*ANGLES*

* (mapcar #'degrees *angles*)
(78.46304096718453d0 44.415308597192976d0 57.12165043562252d0)

* (close-to-p (reduce #'+ *angles*) pi)
T

* (degrees (atan 1d0 1d0))
45.0d0

* (degrees (atan -1d0 -1d0))
-135.0d0

* (degrees (atan (/ -1d0 -1d0)))
45.0d0

* (angle-opposite 10 3 4)
#C(3.141592653589793d0 -1.8059384409192867d0)
```

`(sin 30)` is one of the most common mistakes in trigonometry.  Lisp has no way of knowing that you meant degrees, so you get a perfectly valid answer to a different question.

To see what the answers mean, you can picture a circle with a radius of 1, and a point that travels around it counter-clockwise, starting from the right.  At any angle, the cosine is how far the point is to the right of the middle, and the sine is how far it is above it:

<picture>![A circle with a radius drawn at 30 degrees, with its cosine along the bottom and its sine at the side, next to the waves that the two of them follow from 0 to 360 degrees](/static/img/1-27-11-waves.svg)</picture>

As the point goes all the way around, each of them rises and falls in a wave, and the two waves have the same shape, a quarter turn apart.  At 30 degrees, the point is exactly as high on the circle as the orange dot is on the wave, which is one half.

`hypotenuse` is the *Pythagorean theorem*, which only applies when the triangle has a right angle.  `angle-opposite` is the *law of cosines*, which extends it to every triangle, so you can use it to find any angle from the lengths of the three sides.  The three angles of a triangle always add up to half a turn, or π radians, which makes for a useful test.

To find the angle of a direction, you can pass `atan` both of its coordinates, with the one for up and down first.  With only their ratio, there is no way to tell the difference between up and to the right, and down and to the left, because the two minus signs cancel each other out.  By passing them separately, you get the correct angle in every direction.

The last example describes a triangle that can't exist, because two sides of 3 and 4 can't reach across a gap of 10.  You might expect an error, but `acos` accepts any number, and returns a complex number when the result isn't a real one.  An unexpected complex number is often a sign that the arguments didn't make sense in the first place.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-10-close-enough/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-12-vectors/">Next &raquo;</a><li>
</ul>
