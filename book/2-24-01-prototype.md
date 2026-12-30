<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">A Prototype</li>
</ol>

## Exercise 2.24.1

# A Prototype


In *Space Cadet*, Matt Dodson and the other cadets of the Patrol learn to work out trajectories for themselves, on the training ship *Randolph*, because a ship's astrogator can't wait for anyone else to do it.  This chapter's program is a much smaller catapult: a simulator that throws a load at some speed and angle across Luna's surface, under Luna's gravity, with no air, and reports where it lands.  It steps the load's position and velocity forward in small steps of time, the simplest way to integrate the motion, which is called *Euler's method*, and stops at the first step that takes it below the ground.

It's written the way the rest of the book has written programs: a state is a list of four numbers, position and velocity across and up; each step makes a new list; a flight is the list of every state; and arithmetic is generic, so the numbers can be integers, ratios or floats, and the time step defaults to the exact ratio 1/100 of a second.  It's correct, it's clear, and it's a prototype, which the rest of the chapter measures and makes fast.

Create `catapult.lisp`:

```lisp
;;;; catapult.lisp --- a catapult simulator, written the simple way

(defparameter *gravity* 1.62d0
  "The acceleration of gravity at Luna's surface, in metres per second per second.")

(defun launch (speed angle)
  "Return the state of a load thrown at SPEED metres per second, ANGLE degrees above the ground:
a list of its position across and up, and its velocity across and up."
  (let ((radians (* angle (/ pi 180))))
    (list 0 0 (* speed (cos radians)) (* speed (sin radians)))))

(defun step-state (state dt)
  "Return the state that follows STATE after DT seconds, by Euler's method."
  (destructuring-bind (x y vx vy) state
    (list (+ x (* vx dt)) (+ y (* vy dt)) vx (- vy (* *gravity* dt)))))

(defun flight (speed angle dt)
  "Return the list of states of a load thrown at SPEED and ANGLE, every DT seconds, ending with
the first state below the ground."
  (let ((states (list (launch speed angle))))
    (loop until (minusp (second (first states)))
          do (push (step-state (first states) dt) states))
    (nreverse states)))

(defun range (speed angle &optional (dt 1/100))
  "Return how far across a load thrown at SPEED and ANGLE lands, in metres."
  (first (car (last (flight speed angle dt)))))

(defun best-angle (speed)
  "Return the angle, in whole degrees, that throws a load at SPEED furthest, and the range it
reaches."
  (loop with best = 0
        with best-range = 0
        for angle from 1 to 89
        for distance = (range speed angle)
        when (> distance best-range)
          do (setf best angle
                   best-range distance)
        finally (return (values best best-range))))
```

### In the REPL

```lisp
(load "catapult.lisp")

(launch 100 45)

(range 100 45)

(/ (expt 100 2) *gravity*)

(length (flight 100 45 1/100))

(best-angle 100)

(time (best-angle 100))
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (launch 100 45)
(0 0 70.71067811865476d0 70.71067811865474d0)

* (range 100 45)
6173.749306540294d0

* (/ (expt 100 2) *gravity*)
6172.839506172839d0

* (length (flight 100 45 1/100))
8732

* (best-angle 100)
45
6173.749306540294d0

* (time (best-angle 100))
Evaluation took:
  0.060 seconds of real time
  0.057317 seconds of total run time (0.057317 user, 0.000000 system)
  [ Real times consist of 0.004 seconds GC time, and 0.056 seconds non-GC time. ]
  [ Run times consist of 0.002 seconds GC time, and 0.056 seconds non-GC time. ]
  95.00% CPU
  123,699,958 processor cycles
  123,423,824 bytes consed

45
6173.749306540294d0
```

A load thrown at 100 metres per second, at 45 degrees, landed a little over six kilometres away, and the formula for a projectile on flat ground with no air, the speed squared over gravity, agrees to within a metre: the difference is Euler's method stepping past the moment of landing, and taking slightly long steps of the curve.  The flight was about eight thousand seven hundred states long, and 45 degrees was the best angle, as the formula says it should be.

`time`, from Exercise 1.20.10, reported how long finding the best angle took, and how many bytes it consed: over a hundred million, for a computation whose answer is two numbers.  Each of the eighty-nine flights built a list of thousands of states, each state a list of four freshly boxed floats, all of it garbage the moment `range` had taken the last one.  The time is small enough not to matter once, and large enough to matter if an astrogator has to do it for every load, all day, which is the usual way a prototype becomes a product.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-00-compiler/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-02-benchmarking/">Next &raquo;</a><li>
</ul>
