<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">A Thousand Days</li>
</ol>

## Extra Credit Exercise 2.30.23

# A Thousand Days


Exercise 2.30.11 estimated one trooper's odds on one repair.  A question the ship's engineer might ask instead is how often a whole day goes by with every repair finished inside its watch, if each engines watch brings one repair, for the troopers a day's watch bill puts there.  That's a question about thousands of simulated days, each independent of the others, which makes it a job for Chapter 2.19's data parallelism: lparallel's `pmap` maps a function over the days, on every core.

Random numbers and threads need care.  Your library's random source is one ISAAC context, shared, so threads drawing from it at once would interleave their draws, and no run could be repeated.  Each simulated day here draws from a random state of its own instead, seeded with the day's number with SBCL's `seed-random-state`, and Box-Muller's transform turns its uniform draws into a normal distribution, as Chapter 2.17's `gaussian` did; the same day always draws the same numbers, on any thread, so the parallel answer and the serial one are the same, and repeatable.  The day's repair times use the model of Exercise 2.30.11.

### In the REPL

```lisp
(ql:quickload '("watch-bill" "lparallel") :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(defun normal (mean deviation random-state)
  "Return a number drawn from the normal distribution with MEAN and DEVIATION, using RANDOM-STATE, by the Box-Muller method."
  (+ mean (* deviation
             (sqrt (* -2 (log (- 1 (random 1d0 random-state)))))
             (cos (* 2 pi (random 1d0 random-state))))))

(defun good-day-p (day engineers)
  "Return true if, on simulated day DAY, every one of ENGINEERS, one for each engines watch, finishes a repair within the watch."
  (let ((random-state (sb-ext:seed-random-state day)))
    (every (lambda (name)
             (< (normal (- 4 (* 1/2 (position (rank-of (find-crew name)) *ranks*))) 1 random-state)
                *watch-hours*))
           engineers)))

(defparameter *engineers*
  (let ((bill (plan-day)))
    (mapcar (lambda (watch) (on-duty bill watch 'engines)) *watches*)))

*engineers*

(setf lparallel:*kernel* (lparallel:make-kernel 2))

(defparameter *days* (loop for day from 1 to 1000 collect day))

(count t (lparallel:pmap 'list (lambda (day) (good-day-p day *engineers*)) *days*))

(count t (mapcar (lambda (day) (good-day-p day *engineers*)) *days*))

(lparallel:end-kernel :wait t)
```

### What You Should See

```lisp
* (ql:quickload '("watch-bill" "lparallel") :silent t)
("watch-bill" "lparallel")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (defun normal (mean deviation random-state)
    "Return a number drawn from the normal distribution with MEAN and DEVIATION, using RANDOM-STATE, by the Box-Muller method."
    (+ mean (* deviation
               (sqrt (* -2 (log (- 1 (random 1d0 random-state)))))
               (cos (* 2 pi (random 1d0 random-state))))))
NORMAL

* (defun good-day-p (day engineers)
    "Return true if, on simulated day DAY, every one of ENGINEERS, one for each engines watch, finishes a repair within the watch."
    (let ((random-state (sb-ext:seed-random-state day)))
      (every (lambda (name)
               (< (normal (- 4 (* 1/2 (position (rank-of (find-crew name)) *ranks*))) 1 random-state)
                  *watch-hours*))
             engineers)))
GOOD-DAY-P

* (defparameter *engineers*
    (let ((bill (plan-day)))
      (mapcar (lambda (watch) (on-duty bill watch 'engines)) *watches*)))
*ENGINEERS*

* *engineers*
(ACE FLORES ACE FLORES JELAL SHUJUMI)

* (setf lparallel:*kernel* (lparallel:make-kernel 2))
#<LPARALLEL.KERNEL:KERNEL :NAME "lparallel" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {1205555A33}>

* (defparameter *days* (loop for day from 1 to 1000 collect day))
*DAYS*

* (count t (lparallel:pmap 'list (lambda (day) (good-day-p day *engineers*)) *days*))
109

* (count t (mapcar (lambda (day) (good-day-p day *engineers*)) *days*))
109

* (lparallel:end-kernel :wait t)
(#<BT2:THREAD "lparallel" {12055C73B3}> #<BT2:THREAD "lparallel" {12055C7BC3}>)
```

The day's bill puts its engineers at the engines in turn, and on only a small fraction of a thousand days does every one of the six repairs finish inside its watch: the privates and lance corporals' odds, multiplied six times over, make a perfect day rare, which is worth knowing before promising one.  The parallel count and the serial count are equal, because each day's numbers depend only on the day.  With two cores here, the parallel run took about half as long; `lparallel:make-kernel` should be given the number of cores you have.

### Your Own Schedule

Simulate a thousand of your planning periods in parallel, each with its own seeded random state, and check that the parallel and serial answers agree.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-22-fresh-image/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-24-searching/">Next &raquo;</a><li>
</ul>
