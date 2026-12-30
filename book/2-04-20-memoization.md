<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Memoization</li>
</ol>

## Extra Credit Exercise 2.4.20

# Memoization


A pure function always gives the same result for the same arguments, so it can remember its results and return the remembered one the next time it's asked.  That's *memoization*, and it can turn an exponential algorithm into a fast one without changing a line of it.  The memory is a hash table inside a closure, a private change of the kind Exercise 2.4.12 used, so the memoized function is still pure from the outside, as long as the original was.

The Fibonacci numbers are the classic case.  The obvious recursive definition computes the same smaller numbers over and over, an exponential number of times.

### In the REPL

```lisp
(defun memoize (function)
  "Return a function that does what FUNCTION does, remembering each result
by its arguments, compared with EQUAL."
  (let ((results (make-hash-table :test #'equal)))
    (lambda (&rest arguments)
      (multiple-value-bind (value found) (gethash arguments results)
        (if found
            value
            (setf (gethash arguments results) (apply function arguments)))))))

(defun fibonacci (n)
  "Return the Nth Fibonacci number, by the obvious recursion."
  (if (< n 2)
      n
      (+ (fibonacci (- n 1)) (fibonacci (- n 2)))))

(time (fibonacci 35))

(progn (setf (symbol-function 'fibonacci) (memoize #'fibonacci))
       'memoized)

(time (fibonacci 35))

(fibonacci 100)

(defvar *clock* 0
  "A pretend clock, which MINUTES-SINCE reads.")

(defun minutes-since (start)
  "Return the minutes from START to *CLOCK*.  Impure: it reads a global."
  (- *clock* start))

(defparameter *memo-minutes* (memoize #'minutes-since))

(list (funcall *memo-minutes* 10) (progn (setf *clock* 60) (funcall *memo-minutes* 10))
      (minutes-since 10))
```

### What You Should See

```lisp
* (defun memoize (function)
    "Return a function that does what FUNCTION does, remembering each result
by its arguments, compared with EQUAL."
    (let ((results (make-hash-table :test #'equal)))
      (lambda (&rest arguments)
        (multiple-value-bind (value found) (gethash arguments results)
          (if found
              value
              (setf (gethash arguments results) (apply function arguments)))))))
MEMOIZE

* (defun fibonacci (n)
    "Return the Nth Fibonacci number, by the obvious recursion."
    (if (< n 2)
        n
        (+ (fibonacci (- n 1)) (fibonacci (- n 2)))))
FIBONACCI

* (time (fibonacci 35))
Evaluation took:
  0.135 seconds of real time
  0.134809 seconds of total run time (0.134809 user, 0.000000 system)
  100.00% CPU
  283,197,012 processor cycles
  0 bytes consed

9227465

* (progn (setf (symbol-function 'fibonacci) (memoize #'fibonacci))
         'memoized)
MEMOIZED

* (time (fibonacci 35))
Evaluation took:
  0.000 seconds of real time
  0.000013 seconds of total run time (0.000013 user, 0.000000 system)
  100.00% CPU
  27,432 processor cycles
  32,944 bytes consed

9227465

* (fibonacci 100)
354224848179261915075

* (defvar *clock* 0
    "A pretend clock, which MINUTES-SINCE reads.")
*CLOCK*

* (defun minutes-since (start)
    "Return the minutes from START to *CLOCK*.  Impure: it reads a global."
    (- *clock* start))
MINUTES-SINCE

* (defparameter *memo-minutes* (memoize #'minutes-since))
*MEMO-MINUTES*

* (list (funcall *memo-minutes* 10) (progn (setf *clock* 60) (funcall *memo-minutes* 10))
        (minutes-since 10))
(-10 -10 50)
```

The plain `fibonacci` takes a noticeable time for 35, because it makes nearly thirty million calls.  Replacing its definition with a memoized version, through `symbol-function`, also memoizes its recursive calls in SBCL, since they go through the function's name, so the second `(fibonacci 35)` computes each smaller number once and takes almost no time, and `(fibonacci 100)`, which the plain version would never finish, comes back at once.  The Standard lets a compiler treat a function's calls to itself as calls to the same definition, when it's compiled with `compile-file`, so on another implementation, or in a compiled file, the recursive calls might skip the memo.

`minutes-since` shows what goes wrong with an impure function.  Its result depends on `*clock*` as well as its argument, so after the clock moves to 60, the memoized version still returns the -10 it remembered from when the clock was 0, while the real function gives 50.  The memo table assumed that the arguments were the whole story, which is exactly the assumption that purity guarantees and nothing else does.

Memoization also costs memory, one table entry for every different argument list, forever, which is fine for Fibonacci numbers and not for a function called with millions of different arguments.  Libraries such as `function-cache`, in Quicklisp, add limits and expiry; for the pure frame, the lesson is that every pure function is a cache waiting to happen.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-21-threading-state/">Next &raquo;</a><li>
</ul>
