<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Reactive Programming</li>
</ol>

## Exercise 2.11.1

# Reactive Programming


Every program so far in this book computes its answers when it's asked: call a function, and it works out the answer from the values it's given, at that moment.  If one of those values changes later, the answer doesn't, until someone asks again.  A *reactive* program keeps its answers up to date: it's described as relations between values, such as "the days of air left is the air divided by what the crew breathes in a day", and when any value changes, the answers that depend on it change too.

A spreadsheet is the familiar example.  So is a thermostat, which reacts to the temperature, and a user interface, which redraws when its data changes.  This chapter builds the parts of reactive programming one at a time, starting from the gap between a variable that holds an answer and a relation that keeps it true.

### In the REPL

```lisp
(defparameter *air* 3000
  "The Dora's air, in cubic metres.")

(defparameter *crew* 4
  "How many people are aboard.")

(defparameter *air-days* (/ *air* (* *crew* 25))
  "How many days the air lasts, for people who need 25 cubic metres a day each.")

*air-days*

(setf *crew* 6)

*air-days*

(defun air-days ()
  "Return how many days the air lasts, from the current air and crew."
  (/ *air* (* *crew* 25)))

(air-days)

(setf *air* 2400)

(air-days)
```

### What You Should See

```lisp
* (defparameter *air* 3000
    "The Dora's air, in cubic metres.")
*AIR*

* (defparameter *crew* 4
    "How many people are aboard.")
*CREW*

* (defparameter *air-days* (/ *air* (* *crew* 25))
    "How many days the air lasts, for people who need 25 cubic metres a day each.")
*AIR-DAYS*

* *air-days*
30

* (setf *crew* 6)
6

* *air-days*
30

* (defun air-days ()
    "Return how many days the air lasts, from the current air and crew."
    (/ *air* (* *crew* 25)))
AIR-DAYS

* (air-days)
20

* (setf *air* 2400)
2400

* (air-days)
16
```

`*air-days*` was computed once, when it was defined, so it went on saying 30 days after two more people came aboard, which is the kind of mistake that matters on a starship.  The function `air-days` is right every time, because it computes the answer when it's asked; it's the relation itself, written as code.

A function is half of reactive programming.  The other half is knowing *when* to ask: a display of the air left should change the moment the crew does, without anyone calling `air-days` by hand.  The rest of this chapter is about that half: keeping track of which answers depend on which values, and recomputing exactly those, at the right moment, in the right order.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-00-reactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-02-asking-again/">Next &raquo;</a><li>
</ul>
