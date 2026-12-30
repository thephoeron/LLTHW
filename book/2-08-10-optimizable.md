<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Optimizable Series Expressions</li>
</ol>

## Exercise 2.8.10

# Optimizable Series Expressions


Here's what Series is for.  When a series expression is compiled, Series' macros look at the whole expression, from its scanners to its collector, and write one loop that does the work of all of them, element by element, with no series in it and no lists in between.  Philip Wadler called this *deforestation*, for the same idea in pure functional languages, in a paper first given in 1988 and published in *Theoretical Computer Science* in 1990, since it removes the trees, or here the lists, that the steps pass to each other; it's also called *fusion*.

Series only promises to do this for compiled code.  Whether what you type at the REPL is compiled is up to the implementation; SBCL compiles everything you type, so the expressions in this chapter have been fused all along.  `macroexpand` shows the loop.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(macroexpand '(collect-sum (#M(lambda (n) (* n n)) (choose-if #'oddp (scan-range :from 1 :upto 9)))))

(collect-sum (#M(lambda (n) (* n n)) (choose-if #'oddp (scan-range :from 1 :upto 9))))

(loop for n from 1 to 9
      when (oddp n)
        sum (* n n))

(reduce #'+ (mapcar (lambda (n) (* n n)) (remove-if-not #'oddp (loop for n from 1 to 9 collect n))))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (macroexpand '(collect-sum (#M(lambda (n) (* n n)) (choose-if #'oddp (scan-range :from 1 :upto 9)))))
(COMMON-LISP:LET* ((#:NUMBERS-1422 (SERIES::COERCE-MAYBE-FOLD (- 1 1) 'NUMBER))
                   #:ITEMS-1415
                   (#:SUM-1413 0))
  (DECLARE (TYPE NUMBER #:NUMBERS-1422)
           (TYPE NUMBER #:SUM-1413))
  (TAGBODY
   #:LL-1426
    (SETQ #:NUMBERS-1422
            (+ #:NUMBERS-1422 (SERIES::COERCE-MAYBE-FOLD 1 'NUMBER)))
    (IF (> #:NUMBERS-1422 9)
        (GO SERIES::END))
    (IF (NOT (ODDP #:NUMBERS-1422))
        (GO #:LL-1426))
    (SETQ #:ITEMS-1415 ((LAMBDA (N) (* N N)) #:NUMBERS-1422))
    (SETQ #:SUM-1413 (+ #:SUM-1413 #:ITEMS-1415))
    (GO #:LL-1426)
   SERIES::END)
  #:SUM-1413)
T

* (collect-sum (#M(lambda (n) (* n n)) (choose-if #'oddp (scan-range :from 1 :upto 9))))
165

* (loop for n from 1 to 9
        when (oddp n)
          sum (* n n))
165

* (reduce #'+ (mapcar (lambda (n) (* n n)) (remove-if-not #'oddp (loop for n from 1 to 9 collect n))))
165
```

The expansion is a `let*` of a handful of variables and a `tagbody` with one tag at the top and one `go` back to it, the hand-written loop of Exercise 2.2.8: a counter that steps from 1 to 9, a test that skips the even numbers, a multiplication, and an addition to the sum.  There's no series in it, and no list.  The gensyms in the variable names will differ on your computer.

All three versions give 165, the sum of the squares of 1, 3, 5, 7 and 9.  The `loop` version is the one Series wrote, in effect: one pass, no intermediate data.  The last version is the mapping style from Chapter 1.16 with lists: it builds a list of nine numbers, a list of the five odd ones, and a list of their squares, three lists to throw away, before it adds anything up.

That's the trade Series offers: you write like the last version, in small composable steps that each say what they do, and you get the performance of the `loop`.  It doesn't always work, as the next exercise shows, but when it doesn't, you still get the right answer.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-09-altering/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-11-fusion-fails/">Next &raquo;</a><li>
</ul>
