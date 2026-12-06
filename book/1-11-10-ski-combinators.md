<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">The SKI Combinators</li>
</ol>

## Exercise 1.11.10

# The SKI Combinators

In a talk in 1920, published in 1924, Moses Schönfinkel showed that a few combinators were enough to express any function, without ever naming a variable; Haskell Curry later rediscovered and greatly extended the idea as *combinatory logic*.  Three combinators became the classic set: I and K from the last exercise, and S, which applies two functions to the same argument and then applies one result to the other.  Here, every combinator is *curried*: it takes one argument at a time, returning a function that waits for the next.

### In the REPL

```lisp
(defparameter *i* (lambda (x) x))

(defparameter *k* (lambda (x) (lambda (y) (declare (ignore y)) x)))

(defparameter *s*
  (lambda (x)
    (lambda (y)
      (lambda (z)
        (funcall (funcall x z) (funcall y z))))))

(funcall *i* "Lazarus")

(funcall (funcall *k* "Lazarus") "Ira")

(funcall (funcall (funcall *s* *k*) *k*) "Lazarus")

(defparameter *skk* (funcall (funcall *s* *k*) *k*))

(funcall *skk* 42)

(defparameter *b* (funcall (funcall *s* (funcall *k* *s*)) *k*))

(funcall (funcall (funcall *b* #'1+) (lambda (n) (* n 2))) 20)
```

### What You Should See

```lisp
* (defparameter *i* (lambda (x) x))
*I*

* (defparameter *k* (lambda (x) (lambda (y) (declare (ignore y)) x)))
*K*

* (defparameter *s*
    (lambda (x)
      (lambda (y)
        (lambda (z)
          (funcall (funcall x z) (funcall y z))))))
*S*

* (funcall *i* "Lazarus")
"Lazarus"

* (funcall (funcall *k* "Lazarus") "Ira")
"Lazarus"

* (funcall (funcall (funcall *s* *k*) *k*) "Lazarus")
"Lazarus"

* (defparameter *skk* (funcall (funcall *s* *k*) *k*))
*SKK*

* (funcall *skk* 42)
42

* (defparameter *b* (funcall (funcall *s* (funcall *k* *s*)) *k*))
*B*

* (funcall (funcall (funcall *b* #'1+) (lambda (n) (* n 2))) 20)
41
```

`*i*` and `*k*` are I and K, written as curried anonymous functions; the `declare` form in `*k*`, which you met with special declarations in Exercise 1.8.16, here declares `y` *ignored*, telling the compiler that ignoring it is deliberate, so SBCL doesn't print a style warning about an unused variable.  `*s*` takes `x`, `y` and `z` one at a time, and calls `x` on `z` and `y` on `z`, then calls the first result on the second.  Every argument needs its own `funcall`, which makes curried code in Common Lisp long-winded, but each step is simple.

Now follow `S K K` applied to `"Lazarus"`.  S calls the first K on `"Lazarus"`, which gives a constant function that returns `"Lazarus"`, and calls the second K on `"Lazarus"`, giving another function.  Then it calls the constant function on that other function---which it ignores, returning `"Lazarus"`.  Whatever the argument, `S K K` returns it unchanged, so `*skk*` behaves exactly like I, and I isn't really needed.

The last form builds B, composition, from S and K alone, as `S (K S) K`: composed this way, `1+` and doubling turn 20 into 41.  In the same way, S and K can express every function that the lambda calculus can---anything computable---although the expressions grow very long very quickly.  Nobody writes real programs like this, but it's worth seeing once: functions alone, combined with nothing but function calls, are enough to compute anything.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-09-combinators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-11-y-combinator/">Next &raquo;</a><li>
</ul>
