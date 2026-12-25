<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">The Odds of a Repair</li>
</ol>

## Exercise 2.30.11

# The Odds of a Repair


Not everything aboard is certain.  When the engines need a repair, the officer of the watch wants to know whether the trooper at the engines will finish it before the watch ends, and that's a question about a distribution, the subject of Chapter 2.17.  Your library from that chapter, adopted as `chance`, draws from a normal distribution with `gaussian`, estimates an expectation by averaging many runs with `estimate`, and starts its random source again from a fixed seed with `reset-source`, so that a program's random choices can be repeated.

The model here is simple and stated plainly: a repair takes a private four hours on average, half an hour less for each rank above, with a standard deviation of an hour.  `repair-hours` draws one repair's length for a trooper, and `finish-probability` estimates the probability that a trooper finishes within a number of hours, by counting the fraction of ten thousand simulated repairs that do.

Create `repairs.lisp`:

```lisp
(in-package :watch-bill)

(defun repair-hours (member)
  "Draw how many hours a repair takes MEMBER: four on average for a private, half an hour less for each rank above, give or take an hour."
  (chance:gaussian (- 4 (* 1/2 (position (rank-of member) *ranks*))) 1))

(defun finish-probability (name &key (hours *watch-hours*) (runs 10000))
  "Estimate the probability that the crew member NAME finishes a repair within HOURS, from RUNS simulated repairs."
  (let ((member (find-crew name)))
    (chance:estimate (lambda () (if (< (repair-hours member) hours) 1 0)) runs)))
```

Add the component `repairs` to `watch-bill.asd`, after `schedule`.

Add to the exports in `package.lisp`:

```lisp
#:finish-probability
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(chance:reset-source)

(mapcar (lambda (name) (list name (finish-probability name))) (qualified-crew 'engines))

(finish-probability 'flores :hours 2)

(chance:reset-source)

(finish-probability 'jelal)

(chance:reset-source)

(finish-probability 'jelal)
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (chance:reset-source)
T

* (mapcar (lambda (name) (list name (finish-probability name))) (qualified-crew 'engines))
((JELAL 0.9383d0) (ACE 0.8397d0) (SHUJUMI 0.6906d0) (FLORES 0.4964d0))

* (finish-probability 'flores :hours 2)
0.0222d0

* (chance:reset-source)
T

* (finish-probability 'jelal)
0.9383d0

* (chance:reset-source)
T

* (finish-probability 'jelal)
0.9383d0
```

The engineers, by rank, from Sergeant Jelal down to Private Flores, have falling odds of finishing a repair within one watch: a private's repair takes four hours on average, so Flores finishes inside four about half the time, as the model says, and Jelal, an hour and a half quicker on average, nearly always.  Two hours is very unlikely for Flores, two standard deviations under his average.  The same seed gave the same estimate for Jelal twice, to the last digit, which is what makes a random program testable, as Chapter 2.17 showed.

Each estimate is from ten thousand runs, so it's within about a percentage point of the model's true probability, and no closer; the model itself is a guess about repairs, and the estimate can't be better than its model.

### Your Own Schedule

Find one uncertain quantity in your schedule, how long a task takes, whether someone turns up, or how busy a shift will be, model it with your library, and estimate a probability someone would ask you for.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-10-one-watch/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-12-series/">Next &raquo;</a><li>
</ul>
