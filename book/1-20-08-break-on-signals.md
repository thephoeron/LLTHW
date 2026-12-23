<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">\*BREAK-ON-SIGNALS\*</li>
</ol>

## Exercise 1.20.8

# \*BREAK-ON-SIGNALS\*

In Exercise 1.19.6, you saw how a careless handler can hide a mistake.  You'll meet handlers like that in other people's code, and now and then in your own.  Nothing ends up in the debugger, because the error was handled, and you're left with a wrong answer and no clue.  `*break-on-signals*` gives you the clue.

### In the REPL

```lisp
(defun chest-gold (chest)
  (getf chest :glod))

(defun count-gold (chests)
  (handler-case (reduce #'+ (mapcar #'chest-gold chests))
    (error () 0)))

(count-gold '((:gold 5) (:gold 7)))

(setf *break-on-signals* 'error)

(count-gold '((:gold 5) (:gold 7)))
> backtrace 4
> continue

(setf *break-on-signals* nil)
```

### What You Should See

```lisp
* (defun chest-gold (chest)
    (getf chest :glod))
CHEST-GOLD

* (defun count-gold (chests)
    (handler-case (reduce #'+ (mapcar #'chest-gold chests))
      (error () 0)))
COUNT-GOLD

* (count-gold '((:gold 5) (:gold 7)))
0

* (setf *break-on-signals* 'error)
ERROR

* (count-gold '((:gold 5) (:gold 7)))

debugger invoked on a SIMPLE-CONDITION @B8000116AD in thread
#<THREAD tid=1769 "main thread" RUNNING {1200038003}>:
  The value
    NIL
  is not of type
    NUMBER
BREAK was entered because of *BREAK-ON-SIGNALS* (now rebound to NIL).

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE] Return from BREAK.
  1: [RESET   ] Set *BREAK-ON-SIGNALS* to NIL and continue.
  2: [REASSIGN] Return from BREAK and assign a new value to *BREAK-ON-SIGNALS*.
  3: [ABORT   ] Exit debugger, returning to top level.

(+ NIL NIL)
0] backtrace 4

Backtrace for: #<SB-THREAD:THREAD tid=1769 "main thread" RUNNING {1200038003}>
0: (+ NIL NIL)
1: (REDUCE #<FUNCTION +> (NIL NIL))
2: (COUNT-GOLD ((:GOLD 5) (:GOLD 7)))
3: (SB-INT:SIMPLE-EVAL-IN-LEXENV (COUNT-GOLD (QUOTE ((:GOLD 5) (:GOLD 7)))) #<NU
LL-LEXENV>)

0] continue
0

* (setf *break-on-signals* nil)
NIL
```

There are 12 pieces of gold in those chests, and `count-gold` says that there are none.

`*break-on-signals*` holds a condition type.  Whenever a condition of that type is signalled, Lisp enters the debugger *before* it looks for a handler.  With `error` in it, the second call stopped at the very moment when things went wrong.  The message says that something added up a `NIL`, and the backtrace shows the list that was being added, `(NIL NIL)`.  So `chest-gold` found nothing in either chest, and it doesn't take long to see why: it's looking for `:glod`.

`CONTINUE` lets the condition go on its way.  The handler catches it, as it always did, and you get the same wrong answer as before.  Nothing about the program has changed, except that you know what's happening inside it.

Set the variable back to `NIL` when you've finished.  Plenty of good code signals conditions and handles them as a normal part of its work, and you don't want to stop for every one.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-07-break/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-09-step/">Next &raquo;</a><li>
</ul>
