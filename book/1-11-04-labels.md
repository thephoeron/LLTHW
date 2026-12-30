<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">LABELS: Local Recursive Functions</li>
</ol>

## Exercise 1.11.4

# LABELS: Local Recursive Functions

`labels` defines local functions with exactly the same syntax as `flet`.  The difference is in what the functions can see: the names that `labels` defines are visible inside their own definitions, as well as in the body.  So a function defined with `labels` can call itself, and the functions defined by one `labels` form can all call each other.

### In the REPL

```lisp
(labels ((countdown (n)
           (if (zerop n)
               '(liftoff)
               (cons n (countdown (1- n))))))
  (countdown 5))

(flet ((countdown (n)
         (if (zerop n)
             '(liftoff)
             (cons n (countdown (1- n))))))
  (countdown 5))

(defun launch-sequence (from)
  (labels ((countdown (n)
             (if (zerop n)
                 '(liftoff)
                 (cons n (countdown (1- n))))))
    (cons :gay-deceiver (countdown from))))

(launch-sequence 3)
```

### What You Should See

```lisp
* (labels ((countdown (n)
             (if (zerop n)
                 '(liftoff)
                 (cons n (countdown (1- n))))))
    (countdown 5))
(5 4 3 2 1 LIFTOFF)

* (flet ((countdown (n)
           (if (zerop n)
               '(liftoff)
               (cons n (countdown (1- n))))))
    (countdown 5))
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::COUNTDOWN is undefined.

* (defun launch-sequence (from)
    (labels ((countdown (n)
               (if (zerop n)
                   '(liftoff)
                   (cons n (countdown (1- n))))))
      (cons :gay-deceiver (countdown from))))
LAUNCH-SEQUENCE

* (launch-sequence 3)
(:GAY-DECEIVER 3 2 1 LIFTOFF)
```

The first form counts down from 5 by calling `countdown` from inside `countdown`.  The second form is identical except for `flet`, and it fails: inside an `flet` definition, `countdown` means whatever it means outside the `flet`, and there's no global function by that name.  As in the last exercise, SBCL prints a style warning about the undefined function before the error.

`launch-sequence` uses `labels` the way you'll most often see it: a local recursive helper, written inside the function that needs it, where it can use the function's parameters if it needs to and stays out of everybody else's way.  Whenever you write `flet`, ask yourself whether any of the functions need to call themselves or each other; if one does, you need `labels`.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-03-flet/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-05-recursion/">Next &raquo;</a><li>
</ul>
