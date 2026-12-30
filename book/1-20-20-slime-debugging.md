<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Interactive Debugging in Emacs and SLIME</li>
</ol>

## Extra Credit Exercise 1.20.20

# Interactive Debugging in Emacs and SLIME

If you set up Emacs and SLIME in Extra Credit Exercise 1.1.10, you have another way to do nearly everything in this chapter, with less typing.  The ideas are the same.  Only the keys are different.

### In the File

Create `silver.lisp`, and compile it with `C-c C-k`.  It's the program from Exercise 1.20.5, with the same mistake in it:

```lisp
(defun silver-per-kilo (item)
  (* 10 (/ (getf item :gold) (getf item :kilo))))

(defun total-silver (items)
  (let ((total 0))
    (dolist (item items total)
      (incf total (silver-per-kilo item)))))
```

### In the REPL

Switch to the REPL with `C-c C-z`, and evaluate this form:

```lisp
(total-silver '((:gold 6 :kilos 3) (:gold 2 :kilos 1)))
```

A new buffer opens, with the error at the top, then the restarts, and then the backtrace.  This is SLIME's debugger.  Try each of these in turn:

1. Press `n` and `p` to move down and up through the frames, until you're on the one for `silver-per-kilo`.
2. Press `t` to open the frame and see its variables, and `t` again to close it.
3. Press `e`, type `(getf item :kilos)`, and press <kbd>Enter</kbd>.  It's evaluated in that frame, and the answer appears at the bottom of the window.
4. Press `v` to see the source code for the frame, with the place where it stopped highlighted.
5. Fix the mistake there, and press `C-c C-c` to compile the function again.
6. Go back to the debugger's buffer, make sure that you're still on the frame for `silver-per-kilo`, and press `r` to restart it.

The debugger closes, and `40` is waiting for you in the REPL.

These are the other keys that you'll use most in the debugger:

* `0` to `9`: choose the restart with that number
* `c`: choose `CONTINUE`, if there is one
* `a`: choose `ABORT`
* `q`: leave the debugger altogether
* `i`: inspect the value of a form, evaluated in the current frame
* `C`: inspect the condition itself
* `R`: return from the current frame with a value that you type, as if the call had finished

There's help for tracing, too.  In a file of Lisp code, put the cursor on the name of a function, and press `C-c C-t` to trace it, or to stop tracing it.  With SLIME's `slime-fancy` package loaded, `C-c M-t` does the same for the *trace dialog*, which you open with `C-c T`.  Instead of printing the calls, it keeps them, so that you can open and close them like folders, and inspect every argument and return value.

It's worth getting these keys into your fingers.  Going from an error, to the line that caused it, to a fixed function, and back into the running program takes a few seconds, once you've done it ten times or so.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-19-ldb/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-00-regex/">Next &raquo;</a><li>
</ul>
