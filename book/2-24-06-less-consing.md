<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Less Consing</li>
</ol>

## Exercise 2.24.6

# Less Consing


The cheapest allocation is the one a program doesn't make, and the next cheapest is one it makes once and reuses.  The simulator conses in three ways it doesn't need to.  `flight` keeps every state, when `range` only wants the last; `step-state` makes a new list for every step, when the old one is never looked at again; and the time step is a ratio, which Exercise 2.24.4 showed costs a conversion on every multiplication, where a float would do.

A *destructive* operation changes an object it was given instead of making a new one.  Common Lisp has many, `nreverse`, `nconc`, `sort`, `map-into`, `fill`, `replace` and `setf` on any place, and by convention their names say so, with an `n`, or, as in Scheme, a `!`: `step-state!` changes the state it's given and returns it.  Destruction is safe only when nothing else holds the object, which is true of a state here, made by `launch` and seen by nobody but the loop that steps it.

`best-angle` is changed to take the function that computes a range as an argument, so that each faster version can be tried in it without writing the search again.  `map-into` fills a sequence that already exists with the results of a function, the destructive counterpart of `map`, which here fills a vector of ranges made once and reused.

Replace `best-angle` in `catapult.lisp` with:

```lisp
(defun best-angle (speed &optional (range #'range))
  "Return the angle, in whole degrees, that throws a load at SPEED furthest, and the range it
reaches, using RANGE, a function of the speed and the angle, to compute ranges."
  (loop with best = 0
        with best-range = 0
        for angle from 1 to 89
        for distance = (funcall range speed angle)
        when (> distance best-range)
          do (setf best angle
                   best-range distance)
        finally (return (values best best-range))))
```

Create `lighter.lisp`:

```lisp
;;;; lighter.lisp --- the simulator, consing less

(defun step-state! (state dt)
  "Change STATE to the state that follows it after DT seconds, by Euler's method, and return it."
  (destructuring-bind (x y vx vy) state
    (setf (first state) (+ x (* vx dt))
          (second state) (+ y (* vy dt))
          (fourth state) (- vy (* *gravity* dt))))
  state)

(defun landing! (speed angle dt)
  "Return the first state below the ground of a load thrown at SPEED and ANGLE, keeping only one
state, and changing it every DT seconds."
  (let ((state (launch speed angle)))
    (loop until (minusp (second state))
          do (step-state! state dt))
    state))

(defun range! (speed angle &optional (dt 0.01d0))
  "Return how far across a load thrown at SPEED and ANGLE lands, consing less than RANGE."
  (first (landing! speed angle dt)))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

(load "lighter.lisp")

(list (range 100 45) (range 100 45 0.01d0) (range! 100 45))

(multiple-value-list (measure (lambda () (best-angle 100))))

(multiple-value-list (measure (lambda () (best-angle 100 #'range!))))

(defparameter *state* (launch 100 45))

(bytes-per-call (lambda () (step-state! *state* 0.01d0)))

(defparameter *angles* (loop for angle from 1 to 89 collect angle))

(defparameter *ranges* (make-array 89))

(bytes-per-call (lambda () (map-into *ranges* (lambda (angle) (range! 100 angle)) *angles*)) 10)

(aref *ranges* 44)
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (load "lighter.lisp")
T

* (list (range 100 45) (range 100 45 0.01d0) (range! 100 45))
(6173.749306540294d0 6173.749306540294d0 6173.749306540294d0)

* (multiple-value-list (measure (lambda () (best-angle 100))))
(0.052d0 0.052d0 123434163)

* (multiple-value-list (measure (lambda () (best-angle 100 #'range!))))
(0.036d0 0.04d0 67335091)

* (defparameter *state* (launch 100 45))
*STATE*

* (bytes-per-call (lambda () (step-state! *state* 0.01d0)))
96

* (defparameter *angles* (loop for angle from 1 to 89 collect angle))
*ANGLES*

* (defparameter *ranges* (make-array 89))
*RANGES*

* (bytes-per-call (lambda () (map-into *ranges* (lambda (angle) (range! 100 angle)) *angles*)) 10)
67331571

* (aref *ranges* 44)
6173.749306540294d0
```

All three ranges agree to the last digit: the float time step gives the same answer as the ratio here, since 1/100, converted to the nearest float, is exactly the float 0.01d0 that was written, and the order of operations didn't change.  That's worth checking every time, because a faster version that gives a different answer is a different program.

The search consed about half of what it did, and ran faster, though not by as much as the bytes saved, since the generic arithmetic is still there.  `step-state!` still conses ninety-six bytes a step, a box for every float it computes, the products on the way to the sums included, since generic arithmetic boxes every result, and a list can only hold a float boxed anyway.  Filling the vector of ranges with `map-into` consed no new vector, only what the flights themselves cons.

The boxes are what's left, and getting rid of them takes two things the program doesn't have yet: somewhere to keep a float unboxed, and a compiler that knows it's a float.  The next exercise does the first, and needs a little of the second.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-05-consing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-07-even-less/">Next &raquo;</a><li>
</ul>
