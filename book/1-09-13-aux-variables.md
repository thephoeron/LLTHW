<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Auxiliary Variables: &AUX</li>
</ol>

## Exercise 1.9.13

# Auxiliary Variables: &AUX

Variables after `&aux` aren't parameters at all: no argument is ever matched to them.  They're local variables, bound after all the parameters, each to the value of its form, in order---just like a `let*` wrapped around the function's body.

### In the REPL

```lisp
(defun average (&rest scores &aux (n (length scores)))
  (if (zerop n)
      0
      (/ (apply #'+ scores) n)))

(average 120 90 150)

(average)

(defun average-with-let* (&rest scores)
  (let* ((n (length scores)))
    (if (zerop n)
        0
        (/ (apply #'+ scores) n))))

(average-with-let* 120 90 150)
```

### What You Should See

```lisp
* (defun average (&rest scores &aux (n (length scores)))
    (if (zerop n)
        0
        (/ (apply #'+ scores) n)))
AVERAGE

* (average 120 90 150)
120

* (average)
0

* (defun average-with-let* (&rest scores)
    (let* ((n (length scores)))
      (if (zerop n)
          0
          (/ (apply #'+ scores) n))))
AVERAGE-WITH-LET*

* (average-with-let* 120 90 150)
120
```

`average` binds `n` to the number of scores after `scores` itself is bound, so the body can use both.  Three scores average 120, and with no scores at all, the body avoids dividing by zero.  `average-with-let*` does exactly the same with `let*`, which binds its variables one after another, so that each initial value can see the variables before it; you'll learn it properly in Chapter 1.10.

You'll see the `let*` version far more often.  A lambda list is the function's contract with its callers, and `&aux` variables are none of the callers' business, so many Lispers prefer to keep them out of it.  You'll still meet `&aux` in older code, so it's worth recognizing.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-12-more-keywords/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-14-combining-keywords/">Next &raquo;</a><li>
</ul>
