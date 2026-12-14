<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Extra Credit: The Y Combinator</li>
</ol>

## Extra Credit Exercise 1.10.14

# The Y Combinator

Every recursive function you've written has called itself by name.  Can an anonymous function be recursive?  It has no name to call---but it can be handed itself as an argument.  The *Y combinator*, from Haskell Curry's work on the lambda calculus, packages that trick: given a function that describes a single step of a recursion, it returns the recursive function, built from nothing but `lambda` and function calls.

### In the REPL

```lisp
((lambda (fact) (funcall fact fact 5))
 (lambda (self n)
   (if (zerop n)
       1
       (* n (funcall self self (1- n))))))

(defparameter *fact-step*
  (lambda (fact)
    (lambda (n)
      (if (zerop n)
          1
          (* n (funcall fact (1- n)))))))

(defparameter *y*
  (lambda (f)
    (funcall (lambda (x) (funcall f (funcall x x)))
             (lambda (x) (funcall f (funcall x x))))))

(funcall (funcall *y* *fact-step*) 5)

(defparameter *z*
  (lambda (f)
    (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
             (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n)))))))

(funcall (funcall *z* *fact-step*) 5)

(funcall (funcall *z* *fact-step*) 20)

(funcall ((lambda (f)
            (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
                     (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))))
          (lambda (fact)
            (lambda (n)
              (if (zerop n)
                  1
                  (* n (funcall fact (1- n)))))))
         5)
```

### What You Should See

```lisp
* ((lambda (fact) (funcall fact fact 5))
   (lambda (self n)
     (if (zerop n)
         1
         (* n (funcall self self (1- n))))))
120

* (defparameter *fact-step*
    (lambda (fact)
      (lambda (n)
        (if (zerop n)
            1
            (* n (funcall fact (1- n)))))))
*FACT-STEP*

* (defparameter *y*
    (lambda (f)
      (funcall (lambda (x) (funcall f (funcall x x)))
               (lambda (x) (funcall f (funcall x x))))))
*Y*

* (funcall (funcall *y* *fact-step*) 5)
;; Error (STORAGE-CONDITION): Control stack exhausted (no more space for function call frames). This is probably due to heavily nested or infinitely recursive function calls, or a tail call that SBCL cannot or has not optimized away. PROCEED WITH CAUTION.

* (defparameter *z*
    (lambda (f)
      (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
               (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n)))))))
*Z*

* (funcall (funcall *z* *fact-step*) 5)
120

* (funcall (funcall *z* *fact-step*) 20)
2432902008176640000

* (funcall ((lambda (f)
              (funcall (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))
                       (lambda (x) (funcall f (lambda (n) (funcall (funcall x x) n))))))
            (lambda (fact)
              (lambda (n)
                (if (zerop n)
                    1
                    (* n (funcall fact (1- n)))))))
           5)
120
```

The first form is a lambda form, from Exercise 1.9.2.  It passes the anonymous factorial function to itself as `self`, and the function recurses with `(funcall self self ...)`: no name anywhere, only a function that has been handed itself.

`*fact-step*` describes one step of the factorial, given a function `fact` to call for the rest, and the Y combinator's job is to supply that function.  The combinators themselves are anonymous functions too; `*y*` and `*z*` only hold them so that you can refer to them while you experiment.  `*y*` follows the textbook definition, and it fails.  Common Lisp evaluates arguments before it calls a function, so `(funcall x x)` has to be evaluated before `f` is ever called---and evaluating it evaluates `(funcall x x)` again, forever, until the stack runs out.  SBCL warns that its control stack guard page has been disabled, then reports a `storage-condition`, a serious condition that the Standard distinguishes from an error.  The textbook Y works in the lambda calculus because there, nothing forces arguments to be evaluated first.

`*z*` wraps each self-application in a `lambda`, so `(funcall x x)` is evaluated only when the recursive function is actually called with an argument.  This *applicative-order* Y combinator, often called the Z combinator, works in Common Lisp.  The last form proves that nothing depends on a name: the combinator and the factorial step are both written out in full, the combinator is applied in a lambda form, and the recursive function it returns computes 5! without any function in the whole expression ever having a name.  Notice the `funcall` on every call: since Common Lisp is a Lisp-2, a function held in a variable can't be called just by writing the variable first in a form, which makes the code noisier than the same combinator in Scheme.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-13-continuation-passing-style/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-00-functions/">Next &raquo;</a><li>
</ul>
