<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Asking the Compiler for Better Clues</li>
</ol>

## Exercise 1.20.4

# Asking the Compiler for Better Clues

The compiler would like to make your code fast, and one way to do that is to forget things that the program doesn't need any more.  You may need them, though, when you're debugging.  The `optimize` declaration tells the compiler what matters to you.

### In the REPL

```lisp
(defun gold-per-kilo (item)
  (let ((gold (getf item :gold))
        (kilos (getf item :kilos)))
    (/ gold kilos)))

(gold-per-kilo '(:gold 2 :kilos 0))
> backtrace 2
> abort

(declaim (optimize (debug 3)))

(defun gold-per-kilo (item)
  (let ((gold (getf item :gold))
        (kilos (getf item :kilos)))
    (/ gold kilos)))

(gold-per-kilo '(:gold 2 :kilos 0))
> backtrace 2
> down
> list-locals
> abort

(declaim (optimize (debug 1)))
```

### What You Should See

```lisp
* (defun gold-per-kilo (item)
    (let ((gold (getf item :gold))
          (kilos (getf item :kilos)))
      (/ gold kilos)))
GOLD-PER-KILO

* (gold-per-kilo '(:gold 2 :kilos 0))

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=1567 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 2 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 2 0)
0] backtrace 2

Backtrace for: #<SB-THREAD:THREAD tid=1567 "main thread" RUNNING {1200038003}>
0: (SB-KERNEL::INTEGER-/-INTEGER 2 0)
1: (SB-INT:SIMPLE-EVAL-IN-LEXENV (GOLD-PER-KILO (QUOTE (:GOLD 2 :KILOS 0))) #<NU
LL-LEXENV>)

0] abort

* (declaim (optimize (debug 3)))
NIL

* (defun gold-per-kilo (item)
    (let ((gold (getf item :gold))
          (kilos (getf item :kilos)))
      (/ gold kilos)))
WARNING: redefining COMMON-LISP-USER::GOLD-PER-KILO in DEFUN
GOLD-PER-KILO

* (gold-per-kilo '(:gold 2 :kilos 0))

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=1567 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 2 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 2 0)
0] backtrace 2

Backtrace for: #<SB-THREAD:THREAD tid=1567 "main thread" RUNNING {1200038003}>
0: (SB-KERNEL::INTEGER-/-INTEGER 2 0)
1: (GOLD-PER-KILO (:GOLD 2 :KILOS 0))

0] down
(GOLD-PER-KILO (:GOLD 2 :KILOS 0))
1] list-locals
GOLD  =  2
ITEM  =  (:GOLD 2 :KILOS 0)
KILOS  =  0

1] abort

* (declaim (optimize (debug 1)))
NIL
```

The first time, `gold-per-kilo` isn't in the backtrace at all.  Its call to `/` was a tail call, so by the time the error happened, its frame was gone, and its variables with it.

Then you asked for better debugging, and compiled the very same definition again.  This time, its frame is there, and `list-locals` shows you all three of its variables.  You have to define the function again, because `declaim` only affects code that's compiled after it.

There are five of these qualities: `debug`, `safety`, `speed`, `space` and `compilation-speed`.  Each one goes from 0, which means that it doesn't matter, to 3, which means that it matters a great deal.  `declaim` sets them for everything that follows, so the last form puts `debug` back to 1, where SBCL starts out.  To change them for a single function, put `(declare (optimize (debug 3)))` at the top of its body.

They're requests, and not orders.  The Standard lets each compiler decide what to do about them, so another Lisp may keep all of your variables without being asked, or show you no more than before.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-03-control-stack/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-05-fix-and-carry-on/">Next &raquo;</a><li>
</ul>
