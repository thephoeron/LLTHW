<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">ASSERT with Places, and CHECK-TYPE</li>
</ol>

## Exercise 1.19.4

# ASSERT with Places, and CHECK-TYPE

An assertion doesn't have to be the end of the road.  If you list the places that the test depends on, `assert` offers to give them new values, and then tries the test again.  `check-type`, which you used in Exercise 1.3.4, does the same for the type of a single place.

As in Exercises 1.3.3 and 1.3.4, you'll see everything that SBCL prints in this one, because the debugger's half of the conversation is the lesson.  The lines that start with `> ` are the ones to type when it asks.

### In the REPL

```lisp
(defun ration (litres people)
  (assert (plusp people) (people)
          "Can't ration water for ~S people." people)
  (/ litres people))

(ration 6 0)
> continue
> y
> 3

(defun pack-weight (kilograms)
  (check-type kilograms (integer 0 *) "a whole number of kilograms")
  kilograms)

(pack-weight "heavy")
> store-value
> 12

(defparameter *tries* 0)

(defun next-try ()
  (assert (evenp (incf *tries*)))
  *tries*)

(next-try)
> continue
```

### What You Should See

```lisp
* (defun ration (litres people)
    (assert (plusp people) (people)
            "Can't ration water for ~S people." people)
    (/ litres people))
RATION

* (ration 6 0)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=601 "main thread" RUNNING {1200038003}>:
  Can't ration water for 0 people.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE] Retry assertion with new value for PEOPLE.
  1: [ABORT   ] Exit debugger, returning to top level.

(RATION 6 0)
   source: (ASSERT (PLUSP PEOPLE) (PEOPLE) "Can't ration water for ~S people."
                   PEOPLE)
0] continue

The old value of PEOPLE is 0.
Do you want to supply a new value?  (y or n) y

Type a form to be evaluated:
3
2

* (defun pack-weight (kilograms)
    (check-type kilograms (integer 0 *) "a whole number of kilograms")
    kilograms)
PACK-WEIGHT

* (pack-weight "heavy")

debugger invoked on a SIMPLE-TYPE-ERROR @B800BC126F in thread
#<THREAD tid=601 "main thread" RUNNING {1200038003}>:
  The value of KILOGRAMS is "heavy", which is not a whole number of kilograms.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [STORE-VALUE] Supply a new value for KILOGRAMS.
  1: [ABORT      ] Exit debugger, returning to top level.

(PACK-WEIGHT "heavy")
   source: (CHECK-TYPE KILOGRAMS (INTEGER 0 *) "a whole number of kilograms")
0] store-value

Enter a form to be evaluated: 12
12

* (defparameter *tries* 0)
*TRIES*

* (defun next-try ()
    (assert (evenp (incf *tries*)))
    *tries*)
NEXT-TRY

* (next-try)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=601 "main thread" RUNNING {1200038003}>:
  The assertion (EVENP (INCF *TRIES*)) failed with (INCF *TRIES*) = 1.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE] Retry assertion.
  1: [ABORT   ] Exit debugger, returning to top level.

(NEXT-TRY)
   source: (ASSERT (EVENP (INCF *TRIES*)))
0] continue
2
```

`ration` lists `people` as a place, so when the test failed, the `CONTINUE` restart asked for a new value, stored it in `people`, and tested again.  `3` passed, so the function carried on from there and returned `2`, just as if you'd called it with the right number in the first place.

`check-type` takes a place and a type, and its restart is called `STORE-VALUE`.  The string at the end is optional, and it reads better in the message than `(INTEGER 0 *)` does.  Use `check-type` when the question is "what kind of thing is this?", and `assert` for everything else, such as how one value compares with another.  `check-type` signals a `TYPE-ERROR`, too, which tells a handler more than the plain error that `assert` signals.

The last part is the counterexample.  `next-try` changes `*tries*` inside its test.  You called it once, and `*tries*` went up by two, because `CONTINUE` runs the whole test again.  A test should only look at things, and never change them.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-03-assert/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-05-handler-case/">Next &raquo;</a><li>
</ul>
