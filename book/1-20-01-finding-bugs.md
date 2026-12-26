<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">How to Find a Bug</li>
</ol>

## Exercise 1.20.1

# How to Find a Bug

The debugger can only help you when your program stops.  The harder bugs are the ones where it doesn't: it runs to the end, and calmly gives you the wrong answer.  For those, you need a method, and the best one there is comes from science.  You make a guess, work out what else would have to be true if the guess is right, and then try as hard as you can to prove yourself wrong.

`runner-up` is supposed to return the second-highest score in a tournament.  Type it in just as it is.

### In the REPL

```lisp
(defun runner-up (scores)
  (let ((best 0)
        (next 0))
    (dolist (score scores next)
      (when (> score best)
        (setf next best
              best score)))))

(runner-up '(3 5 7 9))

(runner-up '(3 9 5 7))

(runner-up '(3 9 7))

(runner-up '(9 7))

(runner-up '(7 9))

(runner-up '(1 2 3 4 5 6 7 8 9))

(runner-up '(7 9 3))

(runner-up '(3 7 9 8))

(defun runner-up (scores)
  (let ((best 0)
        (next 0))
    (dolist (score scores next)
      (cond ((> score best)
             (setf next best
                   best score))
            ((> score next)
             (setf next score))))))

(runner-up '(3 9 5 7))

(runner-up '(9 7))
```

### What You Should See

```lisp
* (defun runner-up (scores)
    (let ((best 0)
          (next 0))
      (dolist (score scores next)
        (when (> score best)
          (setf next best
                best score)))))
RUNNER-UP

* (runner-up '(3 5 7 9))
7

* (runner-up '(3 9 5 7))
3

* (runner-up '(3 9 7))
3

* (runner-up '(9 7))
0

* (runner-up '(7 9))
7

* (runner-up '(1 2 3 4 5 6 7 8 9))
8

* (runner-up '(7 9 3))
7

* (runner-up '(3 7 9 8))
7

* (defun runner-up (scores)
    (let ((best 0)
          (next 0))
      (dolist (score scores next)
        (cond ((> score best)
               (setf next best
                     best score))
              ((> score next)
               (setf next score))))))
RUNNER-UP

* (runner-up '(3 9 5 7))
7

* (runner-up '(9 7))
7
```

The first answer is right.  The second isn't: it should be `7`, and it's `3`.  Here's what the forms after it are for.

*Make it happen on demand, and make it small.*  The same list always gives the same wrong answer, so that part is done.  Then take scores away for as long as it keeps failing, and you end up with `(9 7)`.  Two scores are a lot easier to think about than four, or than the four hundred that a real tournament might have.

*Make a guess, and test it.*  A first guess might be that `runner-up` can't handle a long list.  If that's true, a list of nine scores should fail, but it doesn't, so the guess is wrong.  Here's a second one: it goes wrong when the best score comes *before* the second-best.  That makes two predictions: `(7 9 3)` should work, and `(3 7 9 8)` should fail.  Both come true.

*Then read the code.*  With a guess that good, there's only one place to look.  When a score isn't better than the best so far, the function ignores it, even if it's better than the runner-up.  That's the missing clause in the new version.

*Check that it's fixed.*  Go back to the smallest input that failed, and to the first one, and try them both again.

It helps to write all of this down, in three columns: what you tried, what you expected, and what you got.  When you've been at it for an hour, you'll be glad to know what you've already ruled out.  Change only one thing at a time, too, or you'll never know which change did it.

This is the scientific method, applied to a program.  Andreas Zeller calls it *Scientific Debugging* in his book *Why Programs Fail*, and he teaches it again in [*The Debugging Book*](https://www.debuggingbook.org/), which you can read online for free.  Its code is in Python, but the ideas work in any language.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-00-debugging-testing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-02-debugger-frames/">Next &raquo;</a><li>
</ul>
