<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Generators, Revisited</li>
</ol>

## Exercise 2.10.10

# Generators, Revisited

A *generator* is the most common use for a coroutine: a source of values that computes each one only when you ask for it.  You have made them out of closures, in Exercise 2.8.16, and out of series, in Exercise 2.8.14.  With a coroutine, you write the code that would print all of the values, or collect them, and put a `yield` where the `print` would go.

You will use two functions with generators in the rest of this chapter: `collect-values` from Exercise 2.10.7, and `take`, for generators that have no end.  Add both to the end of `coroutines.lisp`:

```lisp
;;; Generators

(defun collect-values (coroutine)
  "Resume COROUTINE until it's done, and return a list of the values it yielded."
  (loop for value = (resume coroutine)
        until (done-p coroutine)
        collect value))

(defun take (count coroutine)
  "Return a list of the next COUNT values from COROUTINE, or fewer if it finishes."
  (loop repeat count
        for value = (resume coroutine)
        until (done-p coroutine)
        collect value))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(defun fibonacci-numbers ()
  "Return a coroutine that yields the Fibonacci numbers, without end."
  (coroutine ()
    (let ((a 0) (b 1))
      (loop
        (yield a)
        (let ((sum (+ a b)))
          (setq a b b sum))))))

(let ((numbers (fibonacci-numbers)))
  (list (take 10 numbers) (take 3 numbers)))

(defun pairs (first-list second-list)
  "Return a coroutine that yields every pair of an element from each list."
  (coroutine ()
    (dolist (a first-list)
      (dolist (b second-list)
        (yield (list a b))))))

(collect-values (pairs '(joel evelyn) '(alpha bravo charlie)))

(defun make-pair-generator (first-list second-list)
  "Return a closure that returns the next pair on each call, or NIL after the last."
  (let ((as first-list) (bs second-list))
    (lambda ()
      (when (and as (null bs))
        (setf as (rest as) bs second-list))
      (when (and as bs)
        (list (first as) (pop bs))))))

(let ((next-pair (make-pair-generator '(joel evelyn) '(alpha bravo charlie))))
  (loop repeat 7 collect (funcall next-pair)))

(let ((pairs (pairs '(joel) '(alpha))))
  (list (take 5 pairs) (done-p pairs)))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defun fibonacci-numbers ()
    "Return a coroutine that yields the Fibonacci numbers, without end."
    (coroutine ()
      (let ((a 0) (b 1))
        (loop
          (yield a)
          (let ((sum (+ a b)))
            (setq a b b sum))))))
FIBONACCI-NUMBERS

* (let ((numbers (fibonacci-numbers)))
    (list (take 10 numbers) (take 3 numbers)))
((0 1 1 2 3 5 8 13 21 34) (55 89 144))

* (defun pairs (first-list second-list)
    "Return a coroutine that yields every pair of an element from each list."
    (coroutine ()
      (dolist (a first-list)
        (dolist (b second-list)
          (yield (list a b))))))
PAIRS

* (collect-values (pairs '(joel evelyn) '(alpha bravo charlie)))
((JOEL ALPHA) (JOEL BRAVO) (JOEL CHARLIE) (EVELYN ALPHA) (EVELYN BRAVO) (EVELYN CHARLIE))

* (defun make-pair-generator (first-list second-list)
    "Return a closure that returns the next pair on each call, or NIL after the last."
    (let ((as first-list) (bs second-list))
      (lambda ()
        (when (and as (null bs))
          (setf as (rest as) bs second-list))
        (when (and as bs)
          (list (first as) (pop bs))))))
MAKE-PAIR-GENERATOR

* (let ((next-pair (make-pair-generator '(joel evelyn) '(alpha bravo charlie))))
    (loop repeat 7 collect (funcall next-pair)))
((JOEL ALPHA) (JOEL BRAVO) (JOEL CHARLIE) (EVELYN ALPHA) (EVELYN BRAVO) (EVELYN CHARLIE)
 NIL)

* (let ((pairs (pairs '(joel) '(alpha))))
    (list (take 5 pairs) (done-p pairs)))
(((JOEL ALPHA)) T)
```

The Fibonacci numbers go on forever, and `take` stops asking for them after ten.  The second `take` carries on from where the first left off, because taking a value from a generator uses it up, as it did with Series.

`pairs` is two nested `dolist`s with a `yield` in the middle.  Compare it with the closure that does the same job.  `make-pair-generator` has to work out, at the start of every call, whether the inner list has run out, and move the outer one along if it has, and it would take you longer to be sure that it's right.  It's also a little easier to use, since it returns `nil` when it's finished, where the coroutine asks you to check `done-p` after each `resume`.  A generator that might yield `nil` as one of its values needs that check, though, and `collect-values` and `take` do it for you.

`take` checks `done-p` before it collects anything, so the last value of a coroutine, the one that it finishes with, is never mistaken for one that it yielded.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-09-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-11-pipelines/">Next &raquo;</a><li>
</ul>
