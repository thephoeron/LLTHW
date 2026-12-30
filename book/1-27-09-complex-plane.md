<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">The Complex Plane</li>
</ol>

## Exercise 1.27.9

# The Complex Plane

In Exercise 1.6.9, you learned that a complex number has a real part and an imaginary part.  With two parts, you can also think of it as a point on a flat map, with the real part as its distance to the east, and the imaginary part as its distance to the north.  This map is called the *complex plane*, and arithmetic on complex numbers becomes a way to move things around on it.

### In the REPL

```lisp
(defparameter *ship* #C(3 4))

(+ *ship* #C(10 0))

(abs *ship*)

(* *ship* #C(0 1))

(* *ship* #C(0 1) #C(0 1))

(phase #C(0 1))

(conjugate *ship*)

(* *ship* (conjugate *ship*))

(abs (* #C(3 4) #C(5 12)))

(cis (/ pi 6))

(abs (cis (/ pi 6)))

(* (cis (/ pi 6)) (cis (/ pi 3)))

(defun roots-of-one (n)
  "Return the N complex numbers that give 1 when raised to the power of N."
  (loop for k below n
        collect (cis (/ (* 2 pi k) n))))

(roots-of-one 3)

(mapcar (lambda (root) (expt root 3)) (roots-of-one 3))

(mapcar (lambda (root) (expt root 4)) '(1 #C(0 1) -1 #C(0 -1)))
```

### What You Should See

```lisp
* (defparameter *ship* #C(3 4))
*SHIP*

* (+ *ship* #C(10 0))
#C(13 4)

* (abs *ship*)
5.0

* (* *ship* #C(0 1))
#C(-4 3)

* (* *ship* #C(0 1) #C(0 1))
#C(-3 -4)

* (phase #C(0 1))
1.5707964

* (conjugate *ship*)
#C(3 -4)

* (* *ship* (conjugate *ship*))
25

* (abs (* #C(3 4) #C(5 12)))
65.0

* (cis (/ pi 6))
#C(0.8660254037844387d0 0.49999999999999994d0)

* (abs (cis (/ pi 6)))
1.0d0

* (* (cis (/ pi 6)) (cis (/ pi 3)))
#C(2.220446049250313d-16 1.0d0)

* (defun roots-of-one (n)
    "Return the N complex numbers that give 1 when raised to the power of N."
    (loop for k below n
          collect (cis (/ (* 2 pi k) n))))
ROOTS-OF-ONE

* (roots-of-one 3)
(#C(1.0d0 0.0d0) #C(-0.4999999999999998d0 0.8660254037844387d0)
 #C(-0.5000000000000004d0 -0.8660254037844384d0))

* (mapcar (lambda (root) (expt root 3)) (roots-of-one 3))
(#C(1.0d0 0.0d0) #C(0.9999999999999997d0 -2.4492935982947054d-16)
 #C(1.0d0 -1.5314274795707798d-15))

* (mapcar (lambda (root) (expt root 4)) '(1 #C(0 1) -1 #C(0 -1)))
(1 1 1 1)
```

When you add two complex numbers, you move the first one by the second.  `abs` gives you the distance from the middle of the map, and `phase` gives you the direction, as an angle measured counter-clockwise from the east in *radians*, where a full turn is 2π.

Multiplication does two things at the same time.  The distances are multiplied, so points at a distance of 5 and 13 give you one at 65, and the angles are added together.  Since `#C(0 1)` is at a distance of 1, multiplying by it changes nothing but the angle, and turns the ship a quarter of the way around.  When you do it twice, you get a half turn, which puts the ship on the exact opposite side of the map---this is what it means for the square of the imaginary unit to be -1.

If you draw each of these numbers as an arrow from the middle of the map, the two quarter turns look like this:

<picture>![Three arrows from the middle of the complex plane to a circle around it, at 3 and 4, at -4 and 3, and at -3 and -4, each a quarter turn from the last](/static/img/1-27-09-turns.svg)</picture>

All three arrows reach the same circle, because the distance from the middle never changes.

`cis` gives you the point at a distance of 1 in any direction you like, so you can turn anything by any angle by multiplying it by the result.  A twelfth of a turn followed by a sixth is a quarter turn, and you get very nearly `#C(0 1)` again.

`conjugate` flips the map upside-down, by changing the sign of the imaginary part, and a number multiplied by its conjugate is the square of its distance from the middle.

If you divide a full turn into `n` equal parts, raising any one of them to the power of `n` brings you back around to 1.  `roots-of-one` returns these points, although the floating-point results are only close to 1.  In the last example, the four quarter turns are written as exact integers, and the results are exact as well.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-08-modular/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-10-close-enough/">Next &raquo;</a><li>
</ul>
