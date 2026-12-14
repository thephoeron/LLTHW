<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">The Debugger</li>
</ol>

## Exercise 1.3.3

# The Debugger

Sooner or later, every Lisp programmer sees the debugger.  If you've used other languages, you might expect an error to mean that your program has crashed and that you'll have to start over.  In Lisp, it means something quite different: your program has *paused*, right at the point where the problem occurred, and the debugger is asking you what you would like to do about it.  The debugger is your friend.  It stops time so that you can look around.

Elsewhere in this book, errors in transcripts are shown as a single comment line.  In this exercise and the next, you will see exactly what SBCL prints, so that you can learn to read it.  Inside the debugger, the prompt changes to `0]`; lines marked with `>` below are what you type at that prompt.

### In the REPL

```lisp
(/ 10 0)
> abort

(defun per-person (total people)
  (format nil "~A each" (/ total people)))

(per-person 12 0)
> backtrace 3
> abort
```

### What You Should See

```lisp
* (/ 10 0)

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=331 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 10 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 10 0)
0] abort

* (defun per-person (total people)
    (format nil "~A each" (/ total people)))
PER-PERSON

* (per-person 12 0)

debugger invoked on a DIVISION-BY-ZERO in thread
#<THREAD tid=331 "main thread" RUNNING {1200038003}>:
  arithmetic error DIVISION-BY-ZERO signalled
Operation was (/ 12 0).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::INTEGER-/-INTEGER 12 0)
0] backtrace 3

Backtrace for: #<SB-THREAD:THREAD tid=331 "main thread" RUNNING {1200038003}>
0: (SB-KERNEL::INTEGER-/-INTEGER 12 0)
1: (PER-PERSON 12 0)
2: (SB-INT:SIMPLE-EVAL-IN-LEXENV (PER-PERSON 12 0) #<NULL-LEXENV>)

0] abort
```

When `(/ 10 0)` divides by zero, SBCL enters the debugger and tells you three things.  First, it names the *condition* that was signalled---here, a `DIVISION-BY-ZERO`---and describes it: the operation was `(/ 10 0)`.  The line about a "thread" you can safely ignore for now; its numbers will be different on your machine.  Second, it lists the *restarts* that are available, the ways you can choose to carry on.  Division by zero only offers one, `ABORT`, which abandons what you were doing and returns you to the top-level REPL.  You can choose a restart by typing its number or its name.  Third, it shows you the function that was running when the problem occurred, which here is one of SBCL's internal functions for dividing integers.

The second half of the exercise shows the debugger earning its keep.  When `per-person` divides by zero, the `backtrace` command shows you the chain of function calls that led to the error, most recent first.  Frame `0` is SBCL's division function, and frame `1` is the culprit, `(PER-PERSON 12 0)`, complete with the arguments it was called with.  In a larger program, the backtrace tells you exactly where to look.

Every Lisp has a debugger, but each one looks a little different.  If you use Emacs and SLIME, the debugger opens in its own window with the same information, and you can choose a restart by clicking it or pressing its number.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-02-eval/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-04-restarts/">Next &raquo;</a><li>
</ul>
