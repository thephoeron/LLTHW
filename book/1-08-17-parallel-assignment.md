<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Extra Credit: Parallel Assignment</li>
</ol>

## Extra Credit Exercise 1.8.17

# Parallel Assignment

`setf` assigns its pairs one after another, as you saw in Exercise 1.8.12, and usually that's exactly what you want.  But sometimes you need several places to change at once, using their old values: swapping two variables is the classic case.  `psetf` evaluates all its new values first, and only then assigns them, so no assignment can see the effect of another.  `rotatef` rotates the values of its places, each place getting the value of the one after it, and the last getting the first's; with two places, that's a swap.  `shiftf` shifts values to the left instead: each place gets the value of the one after it, the last place gets a new value, and the value shifted out of the first place is returned.

### In the REPL

```lisp
(defparameter *kip* "Kip")

(defparameter *peewee* "Peewee")

(setf *kip* *peewee*
      *peewee* *kip*)

(list *kip* *peewee*)

(setf *kip* "Kip")

(psetf *kip* *peewee*
       *peewee* *kip*)

(list *kip* *peewee*)

(defparameter *tanks* (vector 10 50 90))

(rotatef (aref *tanks* 0) (aref *tanks* 2))

*tanks*

(shiftf (aref *tanks* 0) (aref *tanks* 1) (aref *tanks* 2) 0)

*tanks*
```

### What You Should See

```lisp
* (defparameter *kip* "Kip")
*KIP*

* (defparameter *peewee* "Peewee")
*PEEWEE*

* (setf *kip* *peewee*
        *peewee* *kip*)
"Peewee"

* (list *kip* *peewee*)
("Peewee" "Peewee")

* (setf *kip* "Kip")
"Kip"

* (psetf *kip* *peewee*
         *peewee* *kip*)
NIL

* (list *kip* *peewee*)
("Peewee" "Kip")

* (defparameter *tanks* (vector 10 50 90))
*TANKS*

* (rotatef (aref *tanks* 0) (aref *tanks* 2))
NIL

* *tanks*
#(90 50 10)

* (shiftf (aref *tanks* 0) (aref *tanks* 1) (aref *tanks* 2) 0)
90

* *tanks*
#(50 10 0)
```

Trying to swap with `setf` goes wrong: by the time the second pair is assigned, `*kip*` already holds `"Peewee"`, so both variables end up with the same value and `"Kip"` is lost.  `psetf` evaluates `*peewee*` and `*kip*` before it assigns either, so the swap works.  `psetf` always returns `NIL`, and so does `rotatef`; they're used for what they do, not for what they return.

`rotatef` swaps the first and last tanks without your having to name a temporary variable---and since it works on any places, it works on array elements as easily as on variables.  It also evaluates the subforms of each place only once, which matters when a place's index is computed by a function with side effects.  `shiftf` moves 50 into the first tank, 10 into the second, and the new value 0 into the third, and returns the 90 it shifted out.  You can think of the places as a queue: values go in at one end, and come out at the other.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-16-local-special-declarations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-00-lambda-lists/">Next &raquo;</a><li>
</ul>
