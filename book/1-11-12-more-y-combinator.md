<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">More Y Combinator</li>
</ol>

## Exercise 1.11.12

# More Y Combinator

The Z combinator from the last exercise only works for functions of one argument, because the `lambda` it wraps around each self-application takes exactly one.  With the `&rest` parameter from Exercise 1.9.10 and `apply` from Exercise 1.9.6, it can pass along any number of arguments instead.  And because the combinator stands between each step of the recursion and the next, you can wrap a step with extra behaviour that every recursive call goes through.

### In the REPL

```lisp
(defparameter *z*
  (lambda (f)
    (funcall (lambda (x)
               (funcall f (lambda (&rest args) (apply (funcall x x) args))))
             (lambda (x)
               (funcall f (lambda (&rest args) (apply (funcall x x) args)))))))

(defparameter *gcd-step*
  (lambda (euclid)
    (lambda (a b)
      (if (zerop b)
          a
          (funcall euclid b (mod a b))))))

(funcall (funcall *z* *gcd-step*) 1071 462)

(defparameter *traced*
  (lambda (step)
    (lambda (self)
      (lambda (&rest args)
        (format t "called with ~S~%" args)
        (apply (funcall step self) args)))))

(funcall (funcall *z* (funcall *traced* *gcd-step*)) 1071 462)

(defparameter *fib-step*
  (lambda (fib)
    (lambda (n)
      (if (< n 2)
          n
          (+ (funcall fib (- n 1))
             (funcall fib (- n 2)))))))

(defparameter *calls* 0)

(defparameter *counted*
  (lambda (step)
    (lambda (self)
      (lambda (n)
        (incf *calls*)
        (funcall (funcall step self) n)))))

(funcall (funcall *z* (funcall *counted* *fib-step*)) 20)

*calls*

(defparameter *memoized*
  (lambda (step)
    (let ((known '()))
      (lambda (self)
        (lambda (n)
          (let ((entry (assoc n known)))
            (if entry
                (cdr entry)
                (let ((value (funcall (funcall step self) n)))
                  (push (cons n value) known)
                  value))))))))

(setf *calls* 0)

(funcall (funcall *z* (funcall *memoized* (funcall *counted* *fib-step*))) 20)

*calls*
```

### What You Should See

```lisp
* (defparameter *z*
    (lambda (f)
      (funcall (lambda (x)
                 (funcall f (lambda (&rest args) (apply (funcall x x) args))))
               (lambda (x)
                 (funcall f (lambda (&rest args) (apply (funcall x x) args)))))))
*Z*

* (defparameter *gcd-step*
    (lambda (euclid)
      (lambda (a b)
        (if (zerop b)
            a
            (funcall euclid b (mod a b))))))
*GCD-STEP*

* (funcall (funcall *z* *gcd-step*) 1071 462)
21

* (defparameter *traced*
    (lambda (step)
      (lambda (self)
        (lambda (&rest args)
          (format t "called with ~S~%" args)
          (apply (funcall step self) args)))))
*TRACED*

* (funcall (funcall *z* (funcall *traced* *gcd-step*)) 1071 462)
called with (1071 462)
called with (462 147)
called with (147 21)
called with (21 0)
21

* (defparameter *fib-step*
    (lambda (fib)
      (lambda (n)
        (if (< n 2)
            n
            (+ (funcall fib (- n 1))
               (funcall fib (- n 2)))))))
*FIB-STEP*

* (defparameter *calls* 0)
*CALLS*

* (defparameter *counted*
    (lambda (step)
      (lambda (self)
        (lambda (n)
          (incf *calls*)
          (funcall (funcall step self) n)))))
*COUNTED*

* (funcall (funcall *z* (funcall *counted* *fib-step*)) 20)
6765

* *calls*
21891

* (defparameter *memoized*
    (lambda (step)
      (let ((known '()))
        (lambda (self)
          (lambda (n)
            (let ((entry (assoc n known)))
              (if entry
                  (cdr entry)
                  (let ((value (funcall (funcall step self) n)))
                    (push (cons n value) known)
                    value))))))))
*MEMOIZED*

* (setf *calls* 0)
0

* (funcall (funcall *z* (funcall *memoized* (funcall *counted* *fib-step*))) 20)
6765

* *calls*
21
```

This `*z*` collects whatever arguments the recursive function receives and applies the next step to all of them, so `*gcd-step*` can take two.  It's Euclid's algorithm: the greatest common divisor of `a` and `b` is the greatest common divisor of `b` and the remainder of `a` divided by `b`, until the remainder is zero.  Since `gcd` is already the name of a standard function, the step calls its argument `euclid`.

`*traced*` takes a step and returns a new step that prints its arguments before doing the original step's work.  Because the combinator feeds the *wrapped* step back to itself, every recursive call goes through the wrapper, and you see all four calls.  Unlike `trace`, this works on a function with no name.

`*counted*` counts calls instead, in a global counter: computing the twentieth Fibonacci number the naive way takes 21,891 calls, because the same smaller numbers are computed again and again.  `*memoized*` keeps an alist, like those in Chapter 1.5, of the answers it already knows, and only calls the wrapped step when it doesn't know one.  Wrapped around the counted step, it cuts the work to 21 calls, one for each number from 0 to 20.  Neither wrapper knows anything about Fibonacci numbers, and `*fib-step*` didn't change at all.  That's what the combinator buys you: since a step doesn't call itself directly, you can put anything you like between one step and the next.  You'll see memoization done more efficiently, with hash tables, in Chapter 2.12.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-11-y-combinator/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-13-defining-macros/">Next &raquo;</a><li>
</ul>
