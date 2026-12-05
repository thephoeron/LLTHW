<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Pseudo-Random Numbers</li>
</ol>

## Exercise 1.6.16

# Pseudo-Random Numbers

The `random` function returns a *pseudo-random* number: one that looks random, but is really calculated from the state of a generator.  You give it a positive limit, either an integer or a float, and it returns a number of the same type that is at least zero and less than the limit.

The generator's state is kept in an object called a *random state*, and the current one is stored in the variable `*random-state*`.  `make-random-state` makes a copy of a random state, which lets you replay a sequence of numbers.

### In the REPL

```lisp
(random 10)

(random 10)

(random 10)

(random 1.0)

(defparameter *saved* (make-random-state nil))

(random 1000000)

(random 1000000 (make-random-state *saved*))

(random 0)
```

### What You Should See

```lisp
* (random 10)
3

* (random 10)
1

* (random 10)
5

* (random 1.0)
0.81158376

* (defparameter *saved* (make-random-state nil))
*SAVED*

* (random 1000000)
204665

* (random 1000000 (make-random-state *saved*))
204665

* (random 0)
;; Error (TYPE-ERROR): The value 0 is not of type (OR (INTEGER 1) (FLOAT (0)))
```

Your numbers will almost certainly be different from the ones shown here---that is the point of random numbers.  Each call to `(random 10)` returns an integer from 0 to 9, and `(random 1.0)` returns a float from 0.0 up to, but not including, 1.0.

`(make-random-state nil)` returns a copy of the current random state, which you saved in `*saved*` before asking for the next number.  `random` also takes a random state as an optional second argument, so giving it a fresh copy of `*saved*` makes it repeat the number you just got; your number will be different from the one shown, but the two will match each other.  This is how you make a program that uses random numbers behave the same way every time you test it.

The last form is a counterexample.  The limit must be a positive integer or a positive float, so `(random 0)` signals a `TYPE-ERROR`, as the Standard says it should.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-15-trigonometry/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-00-arrays-vectors/">Next &raquo;</a><li>
</ul>
