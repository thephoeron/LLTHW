<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Learning from Experience</li>
</ol>

## Extra Credit Exercise 2.15.21

# Learning from Experience


A BDI agent takes the first applicable plan from its library, every time, even if that plan keeps failing.  A small change makes it learn: keep a count, for each plan, of how often it has succeeded and how often it has been tried, and prefer the plan with the best record among those that apply.  The agent's behaviour then improves with experience, without anyone rewriting its plans.

Here, Minerva has two plans for getting Lazarus's attention: calling him, which he often ignores, and sending a message to his pocket terminal, which he usually reads.  Whether a plan works is decided by a random number with a fixed seed, so the run is the same every time.

### In the REPL

```lisp
(defparameter *records* (make-hash-table :test 'equal)
  "For each plan's name, a cons of its successes and its tries.")

(defparameter *plans* '((call 0.3) (message 0.8))
  "Minerva's plans for getting Lazarus's attention, with how often each really works.")

(defparameter *random* (sb-ext:seed-random-state 42)
  "The random state that decides whether a plan works, seeded for a repeatable run.")

(defun success-rate (plan)
  "Return PLAN's recorded rate of success, counting an untried plan as certain, so that it's tried."
  (destructuring-bind (successes . tries) (gethash plan *records* (cons 0 0))
    (if (zerop tries) 1 (/ successes tries))))

(defun choose-plan ()
  "Return the name of the plan with the best record, the first in *PLANS* among equals."
  (first (reduce (lambda (best plan) (if (> (success-rate (first plan)) (success-rate (first best))) plan best))
                 *plans*)))

(defun try-plan (plan)
  "Try PLAN, record whether it worked, and return true if it did."
  (let ((worked (< (random 1.0 *random*) (second (assoc plan *plans*))))
        (record (or (gethash plan *records*) (setf (gethash plan *records*) (cons 0 0)))))
    (incf (cdr record))
    (when worked (incf (car record)))
    worked))

(loop repeat 20 collect (choose-plan) into chosen
      do (try-plan (first (last chosen)))
      finally (return chosen))

(list (gethash 'call *records*) (gethash 'message *records*))
```

### What You Should See

```lisp
* (defparameter *records* (make-hash-table :test 'equal)
    "For each plan's name, a cons of its successes and its tries.")
*RECORDS*

* (defparameter *plans* '((call 0.3) (message 0.8))
    "Minerva's plans for getting Lazarus's attention, with how often each really works.")
*PLANS*

* (defparameter *random* (sb-ext:seed-random-state 42)
    "The random state that decides whether a plan works, seeded for a repeatable run.")
*RANDOM*

* (defun success-rate (plan)
    "Return PLAN's recorded rate of success, counting an untried plan as certain, so that it's tried."
    (destructuring-bind (successes . tries) (gethash plan *records* (cons 0 0))
      (if (zerop tries) 1 (/ successes tries))))
SUCCESS-RATE

* (defun choose-plan ()
    "Return the name of the plan with the best record, the first in *PLANS* among equals."
    (first (reduce (lambda (best plan) (if (> (success-rate (first plan)) (success-rate (first best))) plan best))
                   *plans*)))
CHOOSE-PLAN

* (defun try-plan (plan)
    "Try PLAN, record whether it worked, and return true if it did."
    (let ((worked (< (random 1.0 *random*) (second (assoc plan *plans*))))
          (record (or (gethash plan *records*) (setf (gethash plan *records*) (cons 0 0)))))
      (incf (cdr record))
      (when worked (incf (car record)))
      worked))
TRY-PLAN

* (loop repeat 20 collect (choose-plan) into chosen
        do (try-plan (first (last chosen)))
        finally (return chosen))
(CALL MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE
 MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE MESSAGE
 MESSAGE)

* (list (gethash 'call *records*) (gethash 'message *records*))
((0 . 1) (16 . 19))
```

Minerva tried calling first, since it's first in her library, and an untried plan counts as certain; it failed, which dropped its record to nothing, so she tried the message, which worked sixteen times out of nineteen, and she kept to it.  The records show how many times each plan worked and how many times it was tried.  The random state is SBCL's `seed-random-state`, an extension; on another implementation, the numbers, and so the choices, would differ, though the pattern would be the same.

This is the simplest kind of learning, and it has a known flaw: once a plan's record is good, the agent never tries the others again, here a single failure was enough to rule calling out for good, and if calling Lazarus started working, Minerva would never find out.  Learning agents balance *exploiting* what they know with *exploring*, sometimes trying a plan with a worse record, which is the subject of the field of reinforcement learning.  It's also the bridge to Chapter 3.22's agents, which learn their behaviour rather than having it written down.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-20-auctions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-00-improved-text-adventure-engine/">Next &raquo;</a><li>
</ul>
