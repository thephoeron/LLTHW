<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Recursion instead of Loops</li>
</ol>

## Exercise 2.4.11

# Recursion instead of Loops


A loop that counts or accumulates usually changes a variable on each pass.  The pure frame does the same work by recursion: instead of changing the variable, each call passes the new value to the next call as an argument.  The variable that a loop would update becomes an *accumulator*, a parameter that carries the result so far, as in Exercise 1.11.8.

When the recursive call is the last thing a function does, it's a *tail call*, and there's nothing left for the caller to do once it returns.  An implementation can then reuse the caller's stack frame for the callee, so that the recursion runs in constant stack space, like a loop.  The Standard doesn't require this, and some implementations don't do it, but SBCL does at its default settings, as long as the `debug` optimization quality is below 3.

### In the REPL

```lisp
(defun sum-to (n)
  "Return the sum of the integers from 1 to N, without a tail call."
  (if (zerop n)
      0
      (+ n (sum-to (1- n)))))

(defun sum-to-tail (n &optional (total 0))
  "Return the sum of the integers from 1 to N, with an accumulator and a tail call."
  (if (zerop n)
      total
      (sum-to-tail (1- n) (+ total n))))

(list (sum-to 100) (sum-to-tail 100))

(sum-to-tail 1000000)

(defun count-matches (test list &optional (count 0))
  "Return how many elements of LIST pass TEST, by tail recursion."
  (cond ((null list) count)
        ((funcall test (first list))
         (count-matches test (rest list) (1+ count)))
        (t (count-matches test (rest list) count))))

(count-matches #'evenp '(1 2 3 4 5 6))
```

### What You Should See

```lisp
* (defun sum-to (n)
    "Return the sum of the integers from 1 to N, without a tail call."
    (if (zerop n)
        0
        (+ n (sum-to (1- n)))))
SUM-TO

* (defun sum-to-tail (n &optional (total 0))
    "Return the sum of the integers from 1 to N, with an accumulator and a tail call."
    (if (zerop n)
        total
        (sum-to-tail (1- n) (+ total n))))
SUM-TO-TAIL

* (list (sum-to 100) (sum-to-tail 100))
(5050 5050)

* (sum-to-tail 1000000)
500000500000

* (defun count-matches (test list &optional (count 0))
    "Return how many elements of LIST pass TEST, by tail recursion."
    (cond ((null list) count)
          ((funcall test (first list))
           (count-matches test (rest list) (1+ count)))
          (t (count-matches test (rest list) count))))
COUNT-MATCHES

* (count-matches #'evenp '(1 2 3 4 5 6))
3
```

Both versions add up to 5050 for 100, and the tail-recursive version adds up to a million without trouble.  Try the other one on a million too:

```lisp
* (sum-to 1000000)
INFO: Control stack guard page unprotected "sbcl"
Control stack guard page temporarily disabled: proceed with caution

debugger invoked on a SB-KERNEL::CONTROL-STACK-EXHAUSTED in thread
#<THREAD tid=17288 "main thread" RUNNING {1200038003}>:
  Control stack exhausted (no more space for function call frames).
This is probably due to heavily nested or infinitely recursive function
calls, or a tail call that SBCL cannot or has not optimized away.

PROCEED WITH CAUTION.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [ABORT] Exit debugger, returning to top level.

(SB-KERNEL::CONTROL-STACK-EXHAUSTED-ERROR)
0]
```

Each call to `sum-to` waits for the next one to return before it can do its `+`, so a million calls need a million frames, and SBCL's control stack holds far fewer.  The condition is a `storage-condition`, not an `error`, because running out of stack isn't a mistake in the program's logic the way a type error is, and SBCL's message even suggests the cure: a tail call.  Choose the `abort` restart to get back to the REPL.

`count-matches` has two tail calls, one in each branch of the `cond`, and passes the count along in both.  That's the shape of most tail-recursive functions: a test for the end, which returns the accumulator, and one or more branches that call the function again with the rest of the input and an updated accumulator.

Recursion with an accumulator is how pure functional languages loop, and Scheme requires its implementations to make tail calls run in constant space so that it always works.  In Common Lisp, `loop`, `do` and `reduce` are just as pure when the variables they update are their own, which Chapter 2.3 relied on, so recursion is one tool among several.  Reach for it when the problem is recursive in shape, like the trees of Exercise 2.4.7, or when a tail-recursive definition reads more clearly than the loop.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-10-folds/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-12-laziness/">Next &raquo;</a><li>
</ul>
