<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Tail Calls</li>
</ol>

## Exercise 1.11.8

# Tail Calls

A call is a *tail call* when it's the last thing a function does: whatever the called function returns, its caller returns too, without doing anything more.  You saw tail calls in Exercise 1.10.13.  An implementation can turn a tail call into a jump, reusing the caller's stack frame instead of adding a new one, so that a recursion made of tail calls runs in constant space, just like a loop.  Many Common Lisp implementations do this---but the Standard doesn't require it, so portable code can't rely on it.

### In the REPL

```lisp
(defun sum-to (n)
  (if (zerop n)
      0
      (+ n (sum-to (1- n)))))

(sum-to 100)

(sum-to 1000000)

(defun sum-to/acc (n &optional (total 0))
  (if (zerop n)
      total
      (sum-to/acc (1- n) (+ total n))))

(sum-to/acc 100)

(sum-to/acc 1000000)
```

### What You Should See

```lisp
* (defun sum-to (n)
    (if (zerop n)
        0
        (+ n (sum-to (1- n)))))
SUM-TO

* (sum-to 100)
5050

* (sum-to 1000000)
;; Error (STORAGE-CONDITION): Control stack exhausted (no more space for function call frames). This is probably due to heavily nested or infinitely recursive function calls, or a tail call that SBCL cannot or has not optimized away. PROCEED WITH CAUTION.

* (defun sum-to/acc (n &optional (total 0))
    (if (zerop n)
        total
        (sum-to/acc (1- n) (+ total n))))
SUM-TO/ACC

* (sum-to/acc 100)
5050

* (sum-to/acc 1000000)
500000500000
```

In `sum-to`, the recursive call isn't a tail call: after it returns, `+` still has to add `n` to its result, so every call needs its own stack frame until the recursion ends.  A sum to 100 is fine, but a sum to a million needs a million frames, and SBCL runs out of stack space.  It prints a message that its control stack guard page has been unprotected, and a warning to proceed with caution, then signals a `storage-condition`, as you saw in Chapter 1.10.

`sum-to/acc` carries the running total in an extra parameter, called an *accumulator*, so it can add as it goes.  Its recursive call is the last thing it does, a tail call, and SBCL, with its default settings, reuses the frame each time, so a million calls need no more stack than one.  The `/acc` in the name is only a convention, like the `/k` on the functions in Exercise 1.10.13.

An implementation is free not to optimize tail calls, though, and even SBCL may keep the frames when you ask for more debugging information.  When a recursion could run deep and you need your code to be portable, write it as a loop instead; Chapter 1.17 will show you how.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-07-mutual-recursion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-09-combinators/">Next &raquo;</a><li>
</ul>
