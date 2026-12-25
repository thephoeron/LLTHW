<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Observations</li>
</ol>

## Exercise 2.18.6

# Observations


So far, programs only run forwards: make choices, return a value.  The question probabilistic programming is for runs the other way.  Two coins were flipped, and at least one came up heads; what's the chance the first did?  The program describes how the outcome comes about, and the *observation*, "at least one head", rules out some of the ways it could have; the answer is the distribution of the program's value over the runs that agree with the observation, its *conditional distribution*.

An observation is a function call, `(observe test)`, inside the program: if the test is false, this run didn't happen, as far as the question is concerned.  What "didn't happen" means is up to the inference method, through another special variable, `*reject*`.  The simplest method, *rejection sampling*, runs the program over and over, throws away every run whose observations fail, and tallies the rest, which is the definition of a conditional distribution, carried out literally.  It counts all the runs it makes, kept and thrown away, in `*runs*`.

Outside any query, a failed observation is an error, since there's nothing to reject the run to.

There's a second way for a program to report on a run, by weighing it, which Exercise 2.18.11 introduces, through another special variable, `*weigh*`.  It's defined here, with `*reject*`, because the inference functions written before Exercise 2.18.11 will be rewritten to bind it, and a variable must be declared special before any function that binds it is compiled: otherwise the binding is an ordinary lexical one, which the function that reads the variable can't see.

Add to the end of `prob.lisp`:

```lisp
(defvar *runs* 0
  "How many times the last inference ran the program.")

(defvar *reject* (lambda () (error "An observation failed outside a query."))
  "The function a failed observation calls.")

(defvar *weigh* (lambda (weight)
                  (declare (ignore weight))
                  (error "A weight was given outside a query that weighs runs."))
  "The function a weight is given to; see Exercise 2.18.11.")

(defun observe (test)
  "Reject this run of the program unless TEST is true; return TEST."
  (unless test
    (funcall *reject*))
  test)

(defun rejection-query (program n)
  "Return the distribution of N values of PROGRAM, a function of no arguments, from runs whose
observations all held, rejecting the others."
  (setf *runs* 0)
  (let ((kept '()))
    (loop while (< (length kept) n)
          do (incf *runs*)
             (catch 'reject
               (let ((*reject* (lambda () (throw 'reject nil))))
                 (push (cons (funcall program) 1.0) kept))))
    (tally kept)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defun first-coin-given-a-head ()
  "Flip two coins, observe that at least one came up heads, and return the first."
  (let ((a (flip))
        (b (flip)))
    (observe (or a b))
    a))

(rounded (rejection-query #'first-coin-given-a-head 3000))

*runs*

(rounded (rejection-query (lambda ()
                            (let ((a (flip)) (b (flip)))
                              (observe (or a b))
                              (and a b)))
                          3000))

(observe (= 1 2))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defun first-coin-given-a-head ()
    "Flip two coins, observe that at least one came up heads, and return the first."
    (let ((a (flip))
          (b (flip)))
      (observe (or a b))
      a))
FIRST-COIN-GIVEN-A-HEAD

* (rounded (rejection-query #'first-coin-given-a-head 3000))
((T . 0.664) (NIL . 0.336))

* *runs*
4037

* (rounded (rejection-query (lambda ()
                              (let ((a (flip)) (b (flip)))
                                (observe (or a b))
                                (and a b)))
                            3000))
((NIL . 0.664) (T . 0.336))

* (observe (= 1 2))
;; Error (SIMPLE-ERROR): An observation failed outside a query.
```

Knowing that at least one coin came up heads makes it about two in three that the first did, not one in two: of the four equally likely outcomes, the observation rules out only "both tails", and the first coin is heads in two of the three that are left.  To keep 3,000 runs, rejection sampling made about 4,000, throwing away the quarter that were both tails.  The second query asks whether both were heads, which is one of the three, so about a third.

`rejection-query` uses `catch` and `throw` to abandon a run from wherever the failed observation is, however deep in the program, and `*reject*` is bound, for each run, to the function that throws.  The `throw` passes over the `push`, so a rejected run adds nothing.  This is correct for any program, which is its virtue, and wasteful for any observation that's rarely true, which is its vice, as the next exercise shows.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-05-expectations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-07-bayes/">Next &raquo;</a><li>
</ul>
