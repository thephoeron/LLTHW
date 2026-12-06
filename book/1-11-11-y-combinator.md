<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">The Y Combinator: Recursive Anonymous Functions</li>
</ol>

## Exercise 1.11.11

# The Y Combinator: Recursive Anonymous Functions

Every recursive function in this chapter so far has called itself by name, through `defun` or `labels`.  An anonymous function has no name to call.  It can still recurse, though, if it's handed itself as an argument---and the *Y combinator*, the best known of Curry's combinators, packages that trick: given a function that describes one step of a recursion, it returns the recursive function, built from nothing but `lambda` and function calls.  If you worked through Extra Credit Exercise 1.10.14, part of this will be familiar; this exercise takes it further.

### In the REPL

```lisp
(labels ((fib (n)
           (if (< n 2)
               n
               (+ (fib (- n 1)) (fib (- n 2))))))
  (fib 10))

((lambda (fib) (funcall fib fib 10))
 (lambda (self n)
   (if (< n 2)
       n
       (+ (funcall self self (- n 1))
          (funcall self self (- n 2))))))

(defparameter *fib-step*
  (lambda (fib)
    (lambda (n)
      (if (< n 2)
          n
          (+ (funcall fib (- n 1))
             (funcall fib (- n 2)))))))

(defparameter *z*
  (lambda (f)
    (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
             (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n)))))))

(funcall (funcall *z* *fib-step*) 10)

(mapcar (funcall *z* *fib-step*) '(0 1 2 3 4 5 6 7 8 9))

(defparameter *fact-step*
  (lambda (fact)
    (lambda (n)
      (if (zerop n)
          1
          (* n (funcall fact (1- n)))))))

(funcall (funcall *z* *fact-step*) 10)
```

### What You Should See

```lisp
* (labels ((fib (n)
             (if (< n 2)
                 n
                 (+ (fib (- n 1)) (fib (- n 2))))))
    (fib 10))
55

* ((lambda (fib) (funcall fib fib 10))
   (lambda (self n)
     (if (< n 2)
         n
         (+ (funcall self self (- n 1))
            (funcall self self (- n 2))))))
55

* (defparameter *fib-step*
    (lambda (fib)
      (lambda (n)
        (if (< n 2)
            n
            (+ (funcall fib (- n 1))
               (funcall fib (- n 2)))))))
*FIB-STEP*

* (defparameter *z*
    (lambda (f)
      (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
               (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n)))))))
*Z*

* (funcall (funcall *z* *fib-step*) 10)
55

* (mapcar (funcall *z* *fib-step*) '(0 1 2 3 4 5 6 7 8 9))
(0 1 1 2 3 5 8 13 21 34)

* (defparameter *fact-step*
    (lambda (fact)
      (lambda (n)
        (if (zerop n)
            1
            (* n (funcall fact (1- n)))))))
*FACT-STEP*

* (funcall (funcall *z* *fact-step*) 10)
3628800
```

The first form is the familiar way, with `labels`, to compute the tenth Fibonacci number: every number in the sequence is the sum of the two before it.  The second form does the same without any name.  It's a lambda form, from Exercise 1.9.2, which passes the anonymous Fibonacci function to itself as `self`, and the function recurses by calling `self` and passing it `self` again.

That works, but every recursive call has to remember to pass `self` along, and the function's logic is tangled up with the plumbing.  `*fib-step*` keeps only the logic: given a function `fib` to call for the smaller cases, it returns a function that computes one Fibonacci number.  It doesn't recurse; it describes one step.  The Y combinator's job is to supply the `fib` that the step calls---which has to be the recursive function itself.

`*z*` does that by self-application, `(funcall x x)`, the same trick as the second form, hidden inside the combinator.  It's not quite the textbook Y combinator from the lambda calculus.  The textbook version calls `(funcall x x)` directly, and since Common Lisp evaluates every argument before calling a function, that call would have to finish before `f` could even start---so it never finishes at all, until the stack runs out.  `*z*` wraps each self-application in a `lambda` that only calls it when the recursive function is given a number.  This version for languages that evaluate arguments first is often called the Z combinator.

The combinator works for any step function.  `mapcar` applies the recursive function it returns to ten numbers in turn, and the same `*z*` turns `*fact-step*` into factorial.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-10-ski-combinators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-12-more-y-combinator/">Next &raquo;</a><li>
</ul>
