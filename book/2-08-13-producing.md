<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">PRODUCING</li>
</ol>

## Exercise 2.8.13

# PRODUCING


When no combination of existing series functions does what you need, `producing` writes a new one from scratch.  It's the lowest level of Series, and it looks like the imperative frame of Chapter 2.2, because that's what everything in Series becomes.  `(producing (outputs) ((input series) (variable initial)...) body)` binds its inputs and state variables, and its body must have the form `(loop (tagbody ...))`.  Inside, `(next-in input action)` takes the next element of an input series, running `action` if there are none left; `(next-out output value)` emits a value on an output series; and `(terminate-producing)` ends the whole thing.

Here's a transducer that keeps the even elements of a series, written with `producing`, and declared so that Series can fuse it.  Series treats the inputs of a `producing` form as *off-line*, read at the form's own pace rather than in step with its output, and the declaration has to say so.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defun evens-only (numbers)
  "Return the even elements of NUMBERS, a series of integers, using PRODUCING."
  (declare (optimizable-series-function) (off-line-port numbers))
  (producing (evens) ((numbers numbers) number)
    (declare (type (series integer) numbers))
    (loop
      (tagbody
       next
         (setq number (next-in numbers (terminate-producing)))
         (unless (evenp number) (go next))
         (next-out evens number)))))

(collect (evens-only (scan '(1 2 3 4 5 6))))

(collect-sum (evens-only (scan-range :from 1 :upto 10)))

(defun running-totals (numbers)
  "Return the running totals of NUMBERS, a series, using PRODUCING."
  (declare (optimizable-series-function) (off-line-port numbers))
  (producing (totals) ((numbers numbers) (total 0) number)
    (loop
      (tagbody
         (setq number (next-in numbers (terminate-producing)))
         (setq total (+ total number))
         (next-out totals total)))))

(collect (running-totals (scan '(40 12 0 25))))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defun evens-only (numbers)
    "Return the even elements of NUMBERS, a series of integers, using PRODUCING."
    (declare (optimizable-series-function) (off-line-port numbers))
    (producing (evens) ((numbers numbers) number)
      (declare (type (series integer) numbers))
      (loop
        (tagbody
         next
           (setq number (next-in numbers (terminate-producing)))
           (unless (evenp number) (go next))
           (next-out evens number)))))
EVENS-ONLY

* (collect (evens-only (scan '(1 2 3 4 5 6))))
(2 4 6)

* (collect-sum (evens-only (scan-range :from 1 :upto 10)))
30

* (defun running-totals (numbers)
    "Return the running totals of NUMBERS, a series, using PRODUCING."
    (declare (optimizable-series-function) (off-line-port numbers))
    (producing (totals) ((numbers numbers) (total 0) number)
      (loop
        (tagbody
           (setq number (next-in numbers (terminate-producing)))
           (setq total (+ total number))
           (next-out totals total)))))
RUNNING-TOTALS

* (collect (running-totals (scan '(40 12 0 25))))
(40 52 52 77)
```

`evens-only` reads a number at the top of each pass; when it's odd, it jumps back to `next` for another, and when it's even, it emits it.  When the input runs out, `next-in` runs `(terminate-producing)`, which ends the series.  The tag and the `go` are the ones from Exercise 2.2.7, and Series requires them inside the `loop`, so that it can splice the body into the loop it writes for the whole expression.

`running-totals` keeps a state variable, `total`, initialized to 0 in the binding list, and emits one element for each it reads.  It's `collecting-fn` from Exercise 2.8.6, written by hand.  Series wants each `next-in` as the value in a `setq` of a variable from the binding list, which is why both functions read into `number` first, instead of using `next-in` inside a larger expression.

Without the `off-line-port` declaration, Series still compiles either function, and it still works, but it warns that the input is "unexpectedly off-line".  The declaration is a promise about the shape of the function's data flow, and Series checks it when it compiles the definition, which is the same kind of check at macroexpansion time that every language in Part Two has made.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-12-defining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-14-generators/">Next &raquo;</a><li>
</ul>
