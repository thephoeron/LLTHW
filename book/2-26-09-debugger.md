<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Disabling the Debugger</li>
</ol>

## Exercise 2.26.9

# Disabling the Debugger


An image saved with a plain top-level function still has SBCL's debugger, and an error the application doesn't handle lands in it, which, for a program run from a shell with its input coming from a pipe, means a prompt nobody will answer, a debugger reading the rest of the input as commands, and an exit code that says little.  Chapter 1.23 handled errors at the top of its utilities for exactly this reason.  A shaken image has a second reason: the debugger, the inspector and the backtrace printer are some of the code most likely to need something the shaker removed.

`sb-ext:disable-debugger` makes an unhandled error print its message and a backtrace and exit with code 1, instead of entering the debugger.  `shaken-toplevel` goes further, the way Chapter 1.23's utilities did: it wraps the application's function in a handler that prints the error's message on standard error and exits with code 1, so the user sees one line saying what went wrong, and a script running the program can tell it failed.

Add to the end of `shaker.lisp`:

```lisp
(defun shaken-toplevel (function)
  "Return a top-level function for a shaken image that calls FUNCTION, reports any error on
standard error with exit code 1 instead of entering the debugger, and exits with code 0 otherwise."
  (lambda ()
    (handler-case (progn (funcall function)
                         (finish-output))
      (error (condition)
        (format *error-output* "~&Error: ~A~%" condition)
        (finish-output *error-output*)
        (sb-ext:exit :code 1 :abort t)))
    (sb-ext:exit :code 0)))
```

Create `careful.lisp`:

```lisp
;;;; careful.lisp --- the shaken tally, with errors handled at the top level

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(let ((live (shaker:reachable-functions (list #'tally:main)))
      (packages (shaker:library-packages '("TALLY" "SHAKER"))))
  (shaker:prune-functions packages live)
  (shaker:prune-classes packages)
  (shaker:delete-packages packages)
  (shaker:clear-hooks))

(sb-ext:disable-debugger)

(sb-ext:gc :full t)

(sb-ext:save-lisp-and-die "careful.core" :toplevel (shaker:shaken-toplevel #'tally:main))
```

### In the REPL

```lisp
(load "builder.lisp")

(nth-value 2 (sbcl "" "--load" "careful.lisp"))

(run-core "careful.core" (format nil "the quick brown fox~%"))

(run-core "careful.core" (format nil "the quick brown fox~%!launch~%"))

(let ((result (multiple-value-list (run-core "plain.core" (format nil "the quick brown fox~%!launch~%")))))
  (list (subseq (second result) 0 (position #\Newline (second result))) (third result)))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (nth-value 2 (sbcl "" "--load" "careful.lisp"))
0

* (run-core "careful.core" (format nil "the quick brown fox~%"))
"4
"
""
0

* (run-core "careful.core" (format nil "the quick brown fox~%!launch~%"))
""
"Error: Tally doesn't know the command \"!launch\".
"
1

* (let ((result (multiple-value-list (run-core "plain.core" (format nil "the quick brown fox~%!launch~%")))))
    (list (subseq (second result) 0 (position #\Newline (second result))) (third result)))
("Unhandled SIMPLE-ERROR in thread #<SB-THREAD:THREAD tid=21453 \"main thread\" RUNNING"
 1)
```

The careful image counted four words and exited with code 0, and with a line it can't handle, it printed one line on standard error, the error's own message, and exited with code 1.  The plain image, given the same input, printed SBCL's own report of an unhandled error on standard error, starting with the thread it happened in and going on to a backtrace, which is a lot to show a user, and exited with code 1 as well.

The shaker's own package is kept, here and in the last two exercises, for a reason worth noticing: the shaker is a library like any other, and nothing in tally reaches it, so pruning without keeping it removes the definitions of `prune-classes` and `delete-packages` before the build gets to call them.  The top-level function is different: it's a closure, made by `shaken-toplevel` before the shaking, which holds its code, and `tally:main`, directly, not through their names, so it would survive the shaker's package being shaken out, as long as it was made first.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-08-gc/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-10-nuke/">Next &raquo;</a><li>
</ul>
