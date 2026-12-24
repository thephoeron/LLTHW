<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Asking Again</li>
</ol>

## Exercise 2.11.2

# Asking Again


The simplest way to keep a display up to date is to ask again, over and over, which is called *polling*: a loop that calls `air-days` every so often and shows the answer.  It's always right, within one turn of the loop, and it's easy to write.  Its costs are that the answer is recomputed on every turn, whether anything changed or not, and that a change waits for the next turn to be seen.

### In the REPL

```lisp
(defparameter *air* 3000
  "The Dora's air, in cubic metres.")

(defparameter *crew* 4
  "How many people are aboard.")

(defparameter *computations* 0
  "How many times AIR-DAYS has worked out its answer.")

(defun air-days ()
  "Return how many days the air lasts, counting the computation."
  (incf *computations*)
  (/ *air* (* *crew* 25)))

(defun poll (turns)
  "Ask for AIR-DAYS on each of TURNS turns, changing the crew on the fifth, and return the answers that differ from the turn before."
  (let ((last nil) (changes '()))
    (dotimes (turn turns (nreverse changes))
      (when (= turn 5)
        (setf *crew* 6))
      (let ((days (air-days)))
        (unless (eql days last)
          (push (list turn days) changes))
        (setf last days)))))

(poll 1000)

*computations*
```

### What You Should See

```lisp
* (defparameter *air* 3000
    "The Dora's air, in cubic metres.")
*AIR*

* (defparameter *crew* 4
    "How many people are aboard.")
*CREW*

* (defparameter *computations* 0
    "How many times AIR-DAYS has worked out its answer.")
*COMPUTATIONS*

* (defun air-days ()
    "Return how many days the air lasts, counting the computation."
    (incf *computations*)
    (/ *air* (* *crew* 25)))
AIR-DAYS

* (defun poll (turns)
    "Ask for AIR-DAYS on each of TURNS turns, changing the crew on the fifth, and return the answers that differ from the turn before."
    (let ((last nil) (changes '()))
      (dotimes (turn turns (nreverse changes))
        (when (= turn 5)
          (setf *crew* 6))
        (let ((days (air-days)))
          (unless (eql days last)
            (push (list turn days) changes))
          (setf last days)))))
POLL

* (poll 1000)
((0 30) (5 20))

* *computations*
1000
```

The answer changed once, on the fifth turn, but `air-days` was computed a thousand times to find that out.  On a ship with hundreds of readings and answers, polling all of them many times a second is most of the computer's work, and nearly all of it is wasted.

The alternative is to turn the question around: instead of asking each answer whether it has changed, have each value say when it changes, and recompute only the answers that depend on it.  That's the reactive approach, and it needs two things that polling doesn't: a way for a value to announce a change, and a record of who depends on what.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-01-reactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-03-observers/">Next &raquo;</a><li>
</ul>
