<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">A Language for Dora</li>
</ol>

## Exercise 2.3.15

# A Language for Dora


The language for this chapter's frame is a small structured language for Dora, the ship's computer in *Time Enough for Love*.  It does the same work as Mike's BASIC in Chapter 2.2, but it's built from the three structures and nothing else: no line numbers, no `goto` and no `gosub`.  As in Exercise 2.2.14, design it on paper first, from the programs it has to run, as Exercise 1.29.16 describes.

Each statement is a Lisp list, and the expressions inside them are ordinary Lisp:

* `(set x expression)` sets the variable `x`;
* `(print expression ...)` prints the values on one line;
* `(if test statement ... :else statement ...)` runs the statements before `:else` when the test is true, and the ones after it otherwise; the `:else` part is optional;
* `(while test statement ...)` repeats its statements while the test is true, testing first;
* `(repeat statement ... :until test)` runs its statements, then stops when the test is true, testing last;
* `(for x from start to end statement ...)` runs its statements with `x` counting from `start` to `end`;
* `(exit)` leaves the innermost loop, and `(exit name)` leaves the loop named `name`, which a loop gets by writing `:named name` after its test or its range.

That's sequence, selection and iteration, with iteration in three shapes so that each program can use the one that fits, and the one structured jump, the early exit.

### In the REPL

```lisp
(defparameter *countdown*
  '((set i 3)
    (repeat (print "Count" i)
            (set i (- i 1))
            :until (= i 0))
    (print "Liftoff"))
  "A countdown, in Dora's language.")

(defparameter *primes*
  '((set count 0)
    (for n from 2 to 30
      (set prime t)
      (for d from 2 to (isqrt n)
        (if (zerop (mod n d))
            (set prime nil)
            (exit)))
      (if prime (set count (+ count 1))))
    (print "Primes below 31:" count))
  "A count of the primes from 2 to 30, in Dora's language.")

(defparameter *crates*
  '((for i from 0 to 3 :named fore
      (for j from 0 to 3
        (if (= (+ (nth i '(12 30 45 61)) (nth j '(8 22 37 50))) 82)
            (print "Crates" i "and" j)
            (exit fore)))))
  "The search for two crates from Exercise 2.3.8, in Dora's language.")

(mapcar #'first *primes*)

(subseq (second *primes*) 0 6)
```

### What You Should See

```lisp
* (defparameter *countdown*
    '((set i 3)
      (repeat (print "Count" i)
              (set i (- i 1))
              :until (= i 0))
      (print "Liftoff"))
    "A countdown, in Dora's language.")
*COUNTDOWN*

* (defparameter *primes*
    '((set count 0)
      (for n from 2 to 30
        (set prime t)
        (for d from 2 to (isqrt n)
          (if (zerop (mod n d))
              (set prime nil)
              (exit)))
        (if prime (set count (+ count 1))))
      (print "Primes below 31:" count))
    "A count of the primes from 2 to 30, in Dora's language.")
*PRIMES*

* (defparameter *crates*
    '((for i from 0 to 3 :named fore
        (for j from 0 to 3
          (if (= (+ (nth i '(12 30 45 61)) (nth j '(8 22 37 50))) 82)
              (print "Crates" i "and" j)
              (exit fore)))))
    "The search for two crates from Exercise 2.3.8, in Dora's language.")
*CRATES*

* (mapcar #'first *primes*)
(SET FOR PRINT)

* (subseq (second *primes*) 0 6)
(FOR N FROM 2 TO 30)
```

The three programs are data, so the list functions from Part One can already answer questions about them before there's a compiler: the primes program is a `set`, a `for` and a `print` at the top level, and its outer loop runs from 2 to 30.  The shape of each program is the shape of its control flow, so reading it from the outside in works as it did for Lisp in Exercise 2.3.1: the inner `for` is inside the outer one, the `exit` leaves only the inner loop, and the `(exit fore)` in the crate search names the loop it leaves.

What the language leaves out is as much a part of the design as what it has.  There are no labels, so there's nothing to jump to; every statement is inside a structure, so the compiler always knows which loops surround it, which the next two exercises depend on.  The jumps that Mike's programs needed come back in Exercise 2.3.18, as assignments to a variable, by the method of Exercise 2.3.14.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-14-bohm-jacopini/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-16-compiling/">Next &raquo;</a><li>
</ul>
