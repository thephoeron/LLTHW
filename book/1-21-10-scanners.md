<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Scanners</li>
</ol>

## Exercise 1.21.10

# Scanners

Before `cl-ppcre` can use a regex, it has to parse it, and turn it into something that can run.  That something is called a *scanner*, and it's an old friend: a closure, as in Chapter 1.10.  Each piece of the regex becomes a small function, which calls the function for the next piece.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(defparameter *date* (ppcre:create-scanner "\\d{4}-\\d{2}-\\d{2}"))

(functionp *date*)

(ppcre:scan-to-strings *date* "Signed on 1970-12-03.")

(defun count-with (regex times)
  (loop repeat times
        count (ppcre:scan regex "Signed on 1970-12-03.")))

(time (count-with "\\d{4}-\\d{2}-\\d{2}" 100000))

(time (count-with *date* 100000))

(ppcre:scan-to-strings
 (ppcre:create-scanner "hired girl" :case-insensitive-mode t)
 "The Hired Girl does windows.")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (defparameter *date* (ppcre:create-scanner "\\d{4}-\\d{2}-\\d{2}"))
*DATE*

* (functionp *date*)
T

* (ppcre:scan-to-strings *date* "Signed on 1970-12-03.")
"1970-12-03"
#()

* (defun count-with (regex times)
    (loop repeat times
          count (ppcre:scan regex "Signed on 1970-12-03.")))
COUNT-WITH

* (time (count-with "\\d{4}-\\d{2}-\\d{2}" 100000))
Evaluation took:
  0.368 seconds of real time
  0.365468 seconds of total run time (0.349702 user, 0.015766 system)
  [ Real times consist of 0.016 seconds GC time, and 0.352 seconds non-GC time. ]
  [ Run times consist of 0.015 seconds GC time, and 0.351 seconds non-GC time. ]
  99.18% CPU
  768,551,644 processor cycles
  243,002,080 bytes consed

100000

* (time (count-with *date* 100000))
Evaluation took:
  0.016 seconds of real time
  0.015194 seconds of total run time (0.015194 user, 0.000000 system)
  93.75% CPU
  32,245,856 processor cycles
  0 bytes consed

100000

* (ppcre:scan-to-strings
   (ppcre:create-scanner "hired girl" :case-insensitive-mode t)
   "The Hired Girl does windows.")
"Hired Girl"
#()
```

You can use a scanner anywhere that you can use a regex.  In the timings, the first call to `count-with` made a new scanner every time around the loop, a hundred thousand of them, all exactly alike.  The second made none, because you'd already done it, once.  Your numbers will be different, but the second will be many times faster.

You don't often have to think about this.  When you write a regex as a constant string, right there in the call to `scan` or `split`, `cl-ppcre` notices, and makes the scanner only once, when your code is loaded.  It can't do that if the regex arrives in a variable, as it does in `count-with`.  So if you build a regex while your program is running, and use it more than a few times, call `create-scanner` once, and keep the result.

`create-scanner` also takes keyword arguments that do the same job as `(?i)`, `(?m)` and `(?x)`: `:case-insensitive-mode`, `:multi-line-mode` and `:extended-mode`.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-09-parse-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-11-gone-wrong/">Next &raquo;</a><li>
</ul>
