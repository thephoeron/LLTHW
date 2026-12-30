<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Generators</li>
</ol>

## Exercise 2.8.14

# Generators


Appendix B of *Common Lisp the Language*, by Crispin Perdue and Waters, adds a different way to use a series: as a stream you take elements from one at a time, in your own code, whenever you like.  `generator` turns a series into a *generator*, an object in the sense of Smalltalk's streams, and `next-in` takes its next element.  Taking an element removes it from the generator, by side effect, so two calls give two different elements.  When the generator runs out, `next-in` evaluates its second argument, which is the default value to return.

Every scanner from Exercise 2.8.3 can make a generator, so anything you can scan, you can read a piece at a time.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *beggar-lessons*
  (generator (scan '("count" "listen" "remember" "lie" "survive")))
  "What Baslim teaches Thorby, one lesson at a time.")

(next-in *beggar-lessons*)

(next-in *beggar-lessons*)

(list (next-in *beggar-lessons* :none) (next-in *beggar-lessons* :none)
      (next-in *beggar-lessons* :none) (next-in *beggar-lessons* :none))

(defparameter *ticks* (generator (scan-range :from 1)))

(loop repeat 5 collect (next-in *ticks*))

(next-in *ticks*)

(defun take-while (generator test)
  "Take elements from GENERATOR while they pass TEST, and return them as a list."
  (let ((taken '()))
    (loop
      (let ((next (next-in generator (return (nreverse taken)))))
        (if (funcall test next)
            (push next taken)
            (return (nreverse taken)))))))

(take-while (generator (scan '(2 4 6 7 8))) #'evenp)
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *beggar-lessons*
    (generator (scan '("count" "listen" "remember" "lie" "survive")))
    "What Baslim teaches Thorby, one lesson at a time.")
*BEGGAR-LESSONS*

* (next-in *beggar-lessons*)
"count"

* (next-in *beggar-lessons*)
"listen"

* (list (next-in *beggar-lessons* :none) (next-in *beggar-lessons* :none)
        (next-in *beggar-lessons* :none) (next-in *beggar-lessons* :none))
("remember" "lie" "survive" :NONE)

* (defparameter *ticks* (generator (scan-range :from 1)))
*TICKS*

* (loop repeat 5 collect (next-in *ticks*))
(1 2 3 4 5)

* (next-in *ticks*)
6

* (defun take-while (generator test)
    "Take elements from GENERATOR while they pass TEST, and return them as a list."
    (let ((taken '()))
      (loop
        (let ((next (next-in generator (return (nreverse taken)))))
          (if (funcall test next)
              (push next taken)
              (return (nreverse taken)))))))
TAKE-WHILE

* (take-while (generator (scan '(2 4 6 7 8))) #'evenp)
(2 4 6)
```

Each `next-in` on `*beggar-lessons*` takes the next lesson, so the second call gives "listen", not "count" again.  After the last lesson, `next-in` returns its default, `:none`, as many times as it's asked.  A generator over an unbounded series never runs out, and keeps counting from where it stopped: the sixth tick is 6.

`take-while` uses `next-in` with a `return` as its default, so that running out of elements leaves the loop, and stops at the first element that fails the test.  The 7 it read is gone from the generator, which is the price of generators: reading an element consumes it, so you can't look ahead without taking.

Generators are where Series' functional style stops.  A series expression describes a whole computation, which Series compiles into a loop; a generator is a piece of state you carry around and change, which is the imperative frame of Chapter 2.2 again.  The next exercise does the same for collectors.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-13-producing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-15-gatherers/">Next &raquo;</a><li>
</ul>
