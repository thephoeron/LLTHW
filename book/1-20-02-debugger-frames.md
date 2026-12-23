<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Looking Around in the Debugger</li>
</ol>

## Exercise 1.20.2

# Looking Around in the Debugger

In Exercise 1.3.3, you read the debugger's messages, looked at a backtrace, and left.  There's a lot more to do while you're in there.  Every call that was still going on when the error happened has a *frame*, with its arguments and its variables, and you can visit them one at a time and look around.

As in Exercise 1.19.4, the lines that start with `> ` are the ones to type in the debugger.

### In the REPL

```lisp
(defun silver-per-kilo (item)
  (* 10 (/ (getf item :gold) (getf item :kilos))))

(defun total-silver (items)
  (let ((total 0))
    (dolist (item items total)
      (incf total (silver-per-kilo item)))))

(total-silver '((:gold 6 :kilos 3) (:gold 2 :kilos 0)))
> backtrace 3
> down
> list-locals
> (getf item :gold)
> down
> total
> abort
```

### What You Should See

```lisp
* (defun silver-per-kilo (item)
    (* 10 (/ (getf item :gold) (getf item :kilos))))
SILVER-PER-KILO

* (defun total-silver (items)
    (let ((total 0))
      (dolist (item items total)
        (incf total (silver-per-kilo item)))))
TOTAL-SILVER

* (total-silver '((:gold 6 :kilos 3) (:gold 2 :kilos 0)))

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=1415 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 2 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 2 0)
0] backtrace 3

Backtrace for: #<SB-THREAD:THREAD tid=1415 "main thread" RUNNING {1200038003}>
0: (SB-KERNEL::INTEGER-/-INTEGER 2 0)
1: (SILVER-PER-KILO (:GOLD 2 :KILOS 0))
2: (TOTAL-SILVER ((:GOLD 6 :KILOS 3) (:GOLD 2 :KILOS 0)))

0] down
(SILVER-PER-KILO (:GOLD 2 :KILOS 0))
1] list-locals
ITEM  =  (:GOLD 2 :KILOS 0)

1] (getf item :gold)

2
1] down
(TOTAL-SILVER ((:GOLD 6 :KILOS 3) (:GOLD 2 :KILOS 0)))
2] total

20
2] abort
```

`backtrace 3` shows the first three frames.  Frame 0 is where the error was signalled, deep inside SBCL's division, in a function that you didn't write and don't need to understand.  Frame 1 is yours.

The number in the prompt tells you which frame you're in.  `down` takes you one frame further from the error, to the function that called this one, and `up` brings you back.  In frame 1, `list-locals` shows you the variables that SBCL still knows about.  You can also type any form at all, and it's evaluated as though it were part of that function, which is how `(getf item :gold)` could use `item`.

One more `down`, and you're in `total-silver`.  Its `total` is `20`, so the first item went through without any trouble, and it's the second one that has no weight.  You've found out what went wrong, and where, and with which item, without adding a single `print` to your code.

The Standard says that there must be a debugger, but not what its commands are, so they're different in every Lisp.  Every good one lets you do the same three things, though: see the frames, see their variables, and evaluate forms among them.  In Emacs or VS Code, you'd do it by clicking on a frame, or pressing a key, instead of typing commands.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-01-finding-bugs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-03-control-stack/">Next &raquo;</a><li>
</ul>
