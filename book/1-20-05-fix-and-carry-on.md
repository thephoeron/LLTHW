<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Fix It and Carry On</li>
</ol>

## Exercise 1.20.5

# Fix It and Carry On

In most languages, when you find a mistake, you stop the program, fix the code, build it, start it again, and work your way back to where you were.  In Lisp, you can leave the program where it is.  The debugger is a REPL as well, so you can define a function in it, and that includes the one that's broken.

### In the REPL

```lisp
(defun silver-per-kilo (item)
  (* 10 (/ (getf item :gold) (getf item :kilo))))

(defun total-silver (items)
  (let ((total 0))
    (dolist (item items total)
      (incf total (silver-per-kilo item)))))

(total-silver '((:gold 6 :kilos 3) (:gold 2 :kilos 1)))
> (defun silver-per-kilo (item)
    (* 10 (/ (getf item :gold) (getf item :kilos))))
> down
> restart-frame
```

### What You Should See

```lisp
* (defun silver-per-kilo (item)
    (* 10 (/ (getf item :gold) (getf item :kilo))))
SILVER-PER-KILO

* (defun total-silver (items)
    (let ((total 0))
      (dolist (item items total)
        (incf total (silver-per-kilo item)))))
TOTAL-SILVER

* (total-silver '((:gold 6 :kilos 3) (:gold 2 :kilos 1)))

debugger invoked on a TYPE-ERROR @B800008147 in thread
#<THREAD tid=1650 "main thread" RUNNING {1200038003}>:
  The value
    NIL
  is not of type
    NUMBER

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL:TWO-ARG-/ 6 NIL)
0] (defun silver-per-kilo (item)
    (* 10 (/ (getf item :gold) (getf item :kilos))))

WARNING: redefining COMMON-LISP-USER::SILVER-PER-KILO in DEFUN
SILVER-PER-KILO
0] down
(SILVER-PER-KILO (:GOLD 6 :KILOS 3))
1] restart-frame
40
```

The mistake is a small one: `:kilo` where it should say `:kilos`.  `getf` returned `NIL`, and you can't divide by that.  You typed in the corrected function while `total-silver` was still waiting for its answer.

Defining the function again wasn't enough to get things moving, because the call that failed was still using the old definition.  So you went down to its frame, and `restart-frame` made the same call again, with the same argument.  That call used the new definition, and returned.  `total-silver` never knew that anything had happened.  It went on to the next item, and gave you the total.

`restart-frame` is one of SBCL's own commands, and it only works on a function that was compiled with enough debugging information.  The idea is much older, and you'll find it in most Lisps under one name or another.  When your code offers restarts, as you learned to do in Chapter 1.19, you can also fix the problem and then choose one of those.  And if all else fails, there's always `ABORT`: your new definition stays, so you can make the call again from the start.

Think about what this means for a program that takes an hour to get to the point where it fails.  Chapter 2.10 is all about working this way, on programs that never stop running.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-04-debug-quality/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-06-trace/">Next &raquo;</a><li>
</ul>
