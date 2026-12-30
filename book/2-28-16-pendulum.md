<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">The Binding in Use</li>
</ol>

## Exercise 2.28.16

# The Binding in Use


A simple pendulum's period, for small swings, is 2π√(L/g), for a pendulum of length L in gravity g, whatever the size of its swing, which is why pendulums keep time.  It's an approximation, though, which gets worse as the swing gets wider; the exact period, for a swing of amplitude θ₀, is 4√(L/g)·K(k), where K is the complete elliptic integral of the first kind, and k is sin(θ₀/2).  K is itself an integral, the integral from 0 to π/2 of 1/√(1 - k² sin² φ), which makes the pendulum a good test of a binding: the binding can compute the period both ways, through GSL's elliptic integral and through its integrator, and the two had better agree.

A *seconds pendulum*, about 994 millimetres long, takes one second for each swing, two seconds for a full period, and was the standard length for clocks.  Here the binding times one at a range of amplitudes, and then uses its root-finder to answer a clockmaker's question: how wide can the swing be before the clock runs one percent slow?

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(use-package :little-gsl)

(defparameter *g* 9.80665d0
  "Standard gravity, in metres per second squared.")

(defun small-angle-period (length)
  "Return the period, in seconds, of a pendulum LENGTH metres long, for small swings."
  (* 2 pi (sqrt (/ length *g*))))

(defun modulus (amplitude)
  "Return the elliptic modulus for a swing of AMPLITUDE degrees."
  (sin (/ (* amplitude pi) 360)))

(defun exact-period (length amplitude)
  "Return the period, in seconds, of a pendulum LENGTH metres long swinging AMPLITUDE degrees, by GSL's elliptic integral."
  (* 4 (sqrt (/ length *g*)) (elliptic-k (modulus amplitude))))

(defun integrated-period (length amplitude)
  "Return the period, in seconds, of a pendulum LENGTH metres long swinging AMPLITUDE degrees, by GSL's integrator."
  (let ((k (modulus amplitude)))
    (* 4 (sqrt (/ length *g*))
       (integrate (lambda (phi) (/ 1 (sqrt (- 1 (* k k (expt (sin phi) 2)))))) 0 (/ pi 2)))))

(small-angle-period 0.994d0)

(format t "~&~9@A ~15@A ~15@A ~9@A~%" "Amplitude" "Elliptic" "Integrated" "Slower by")

(dolist (amplitude '(1 5 15 30 60 90 120 150 170))
  (let ((exact (exact-period 0.994d0 amplitude)))
    (format t "~8D° ~15,9F ~15,9F ~8,3F%~%"
            amplitude exact (integrated-period 0.994d0 amplitude)
            (* 100 (1- (/ exact (small-angle-period 0.994d0)))))))

(find-root (lambda (amplitude)
             (- (/ (exact-period 0.994d0 amplitude) (small-angle-period 0.994d0)) 1.01d0))
           1 90)
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (use-package :little-gsl)
T

* (defparameter *g* 9.80665d0
    "Standard gravity, in metres per second squared.")
*G*

* (defun small-angle-period (length)
    "Return the period, in seconds, of a pendulum LENGTH metres long, for small swings."
    (* 2 pi (sqrt (/ length *g*))))
SMALL-ANGLE-PERIOD

* (defun modulus (amplitude)
    "Return the elliptic modulus for a swing of AMPLITUDE degrees."
    (sin (/ (* amplitude pi) 360)))
MODULUS

* (defun exact-period (length amplitude)
    "Return the period, in seconds, of a pendulum LENGTH metres long swinging AMPLITUDE degrees, by GSL's elliptic integral."
    (* 4 (sqrt (/ length *g*)) (elliptic-k (modulus amplitude))))
EXACT-PERIOD

* (defun integrated-period (length amplitude)
    "Return the period, in seconds, of a pendulum LENGTH metres long swinging AMPLITUDE degrees, by GSL's integrator."
    (let ((k (modulus amplitude)))
      (* 4 (sqrt (/ length *g*))
         (integrate (lambda (phi) (/ 1 (sqrt (- 1 (* k k (expt (sin phi) 2)))))) 0 (/ pi 2)))))
INTEGRATED-PERIOD

* (small-angle-period 0.994d0)
2.000381008680928d0

* (format t "~&~9@A ~15@A ~15@A ~9@A~%" "Amplitude" "Elliptic" "Integrated" "Slower by")
Amplitude        Elliptic      Integrated Slower by
NIL

* (dolist (amplitude '(1 5 15 30 60 90 120 150 170))
    (let ((exact (exact-period 0.994d0 amplitude)))
      (format t "~8D° ~15,9F ~15,9F ~8,3F%~%"
              amplitude exact (integrated-period 0.994d0 amplitude)
              (* 100 (1- (/ exact (small-angle-period 0.994d0)))))))
       1°     2.000419094     2.000419094    0.002%
       5°     2.001333535     2.001333535    0.048%
      15°     2.008983806     2.008983806    0.430%
      30°     2.035205237     2.035205237    1.741%
      60°     2.146772906     2.146772906    7.318%
      90°     2.361130918     2.361130918   18.034%
     120°     2.746284081     2.746284081   37.288%
     150°     3.525078874     3.525078874   76.220%
     170°     4.879654858     4.879654858  143.936%
NIL

* (find-root (lambda (amplitude)
               (- (/ (exact-period 0.994d0 amplitude) (small-angle-period 0.994d0)) 1.01d0))
             1 90)
22.813849261957138d0
11
```

The seconds pendulum's small-swing period is two seconds, to within four ten-thousandths of a second.  At every amplitude, the elliptic integral and the integration agree to the nine decimal places printed, two different routes through GSL, by two different parts of the binding, to the same answer.  A swing of one degree makes the clock slower by about two thousandths of a percent, which a real clock's regulator takes up; at 90 degrees, a pendulum swinging out to the horizontal, it's 18% slower, and at 170 degrees, nearly upside down, the period has more than doubled, since a pendulum balanced near the top lingers there.

The root-finder found the amplitude at which the clock runs one percent slow: about 23 degrees either side of vertical, which is why clock pendulums swing a few degrees, not a few dozen.  That question needed the elliptic integral, the root-finder and its callback, and the Lisp around them, together, which is what a binding is for: GSL's routines, used as freely as Lisp's own.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-15-testing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-17-by-value/">Next &raquo;</a><li>
</ul>
