<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">The Control Stack and the Backtrace</li>
</ol>

## Exercise 1.20.3

# The Control Stack and the Backtrace

When a function calls another one, Lisp has to remember where to come back to.  It keeps that in a frame, and it keeps the frames in a pile called the *control stack*: each new call goes on top, and comes off again when it returns.  A backtrace is a list of what's on the stack, from the top down, so it reads from the newest call to the oldest.

### In the REPL

```lisp
(defun count-rooms (room)
  (if (zerop room)
      (error "No way out.")
      (1+ (count-rooms (1- room)))))

(count-rooms 3)
> backtrace 5
> abort

(defun find-egg (room)
  (if (zerop room)
      (error "No egg here.")
      (find-egg (1- room))))

(find-egg 3)
> backtrace 3
> abort

(defun march (miles)
  (1+ (march (1+ miles))))

(march 0)
> abort
```

### What You Should See

```lisp
* (defun count-rooms (room)
    (if (zerop room)
        (error "No way out.")
        (1+ (count-rooms (1- room)))))
COUNT-ROOMS

* (count-rooms 3)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=1484 "main thread" RUNNING {1200038003}>:
  No way out.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(COUNT-ROOMS 0)
   source: (ERROR "No way out.")
0] backtrace 5

Backtrace for: #<SB-THREAD:THREAD tid=1484 "main thread" RUNNING {1200038003}>
0: (COUNT-ROOMS 0)
1: (COUNT-ROOMS 1)
2: (COUNT-ROOMS 2)
3: (COUNT-ROOMS 3)
4: (SB-INT:SIMPLE-EVAL-IN-LEXENV (COUNT-ROOMS 3) #<NULL-LEXENV>)

0] abort

* (defun find-egg (room)
    (if (zerop room)
        (error "No egg here.")
        (find-egg (1- room))))
FIND-EGG

* (find-egg 3)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=1484 "main thread" RUNNING {1200038003}>:
  No egg here.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(FIND-EGG 0)
   source: (ERROR "No egg here.")
0] backtrace 3

Backtrace for: #<SB-THREAD:THREAD tid=1484 "main thread" RUNNING {1200038003}>
0: (FIND-EGG 0)
1: (SB-INT:SIMPLE-EVAL-IN-LEXENV (FIND-EGG 3) #<NULL-LEXENV>)
2: (EVAL (FIND-EGG 3))

0] abort

* (defun march (miles)
    (1+ (march (1+ miles))))
MARCH

* (march 0)
INFO: Control stack guard page unprotected "sbcl"
Control stack guard page temporarily disabled: proceed with caution

debugger invoked on a SB-KERNEL::CONTROL-STACK-EXHAUSTED in thread
#<THREAD tid=1484 "main thread" RUNNING {1200038003}>:
  Control stack exhausted (no more space for function call frames).
This is probably due to heavily nested or infinitely recursive function
calls, or a tail call that SBCL cannot or has not optimized away.

PROCEED WITH CAUTION.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::CONTROL-STACK-EXHAUSTED-ERROR)
0] abort
```

The first backtrace shows every call to `count-rooms`, from the last one, with `0`, back to the first, with `3`.  Below them come SBCL's own frames, starting with the one that evaluated what you typed.  When you're faced with a long backtrace, start at the top, and look for the first name that you recognize.

`find-egg` called itself just as many times, but only one of its calls is there.  The others were *tail calls*, as you learned in Exercise 1.11.8: there was nothing left to do after them, so SBCL reused the frame.  `count-rooms` still had to add one after each call, so it needed them all.  Keep that in mind when a function seems to be missing from a backtrace.  It may have been there, and handed its place to the function it called.

`march` has no base case, so it calls itself until there's no more room on the stack.  SBCL notices, and signals a condition before anything worse can happen.  It isn't really an error in the Standard's sense, but a `STORAGE-CONDITION`, which is a serious condition of another kind.  If you ever see "Control stack exhausted", look for a recursive function that never reaches its base case.  Choose `ABORT`, and your Lisp will be fine.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-02-debugger-frames/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-04-debug-quality/">Next &raquo;</a><li>
</ul>
