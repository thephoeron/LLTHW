<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">Writing Your Own Conditional Macros</li>
</ol>

## Extra Credit Exercise 1.15.16

# Writing Your Own Conditional Macros

You've now seen that `when`, `unless`, `cond`, `case` and `and` are all macros, built on top of `if`.  Nothing stops you from writing conditionals of your own the same way, with what you learned about macros in Chapter 1.11.  This exercise writes two: `if-sign`, which picks one of three forms depending on whether a number is negative, zero or positive, and `implies`, the logical connective "if *p*, then *q*".

### In the REPL

```lisp
(defmacro if-sign (n negative zero positive)
  (let ((value (gensym)))
    `(let ((,value ,n))
       (cond ((minusp ,value) ,negative)
             ((zerop ,value) ,zero)
             (t ,positive)))))

(if-sign -3 :below :level :above)

(if-sign 0 :below :level :above)

(defparameter *counter* 0)

(if-sign (incf *counter*) :below :level :above)

*counter*

(macroexpand-1 '(if-sign (incf *counter*) :below :level :above))

(defmacro implies (p q)
  `(or (not ,p) ,q))

(implies t t)

(implies t nil)

(implies nil (print "never printed"))
```

### What You Should See

```lisp
* (defmacro if-sign (n negative zero positive)
    (let ((value (gensym)))
      `(let ((,value ,n))
         (cond ((minusp ,value) ,negative)
               ((zerop ,value) ,zero)
               (t ,positive)))))
IF-SIGN

* (if-sign -3 :below :level :above)
:BELOW

* (if-sign 0 :below :level :above)
:LEVEL

* (defparameter *counter* 0)
*COUNTER*

* (if-sign (incf *counter*) :below :level :above)
:ABOVE

* *counter*
1

* (macroexpand-1 '(if-sign (incf *counter*) :below :level :above))
(LET ((#:G367 (INCF *COUNTER*)))
  (COND ((MINUSP #:G367) :BELOW) ((ZEROP #:G367) :LEVEL) (T :ABOVE)))
T

* (defmacro implies (p q)
    `(or (not ,p) ,q))
IMPLIES

* (implies t t)
T

* (implies t nil)
NIL

* (implies nil (print "never printed"))
T
```

`if-sign` expands into a `cond` that tests the number's sign, and it only ever evaluates one of its three branches.  The interesting part is the `let`.  The macro could have put the number form `n` into each of the three tests directly, but then a form with a side effect, like `(incf *counter*)`, would run up to three times.  Instead, the expansion evaluates it once and binds the result to a variable whose name comes from `gensym`, so it can't capture any variable in the code you pass in---the problem you met in Exercise 1.11.18.  `*counter*` is `1` afterwards, proving the form ran once.  The gensym's name in your expansion will have a different number.

`implies` is a one-liner, because "*p* implies *q*" is the same as "not *p*, or *q*".  Since the expansion uses `or`, it inherits `or`'s short-circuit: when *p* is false, the implication is true no matter what *q* is, so *q* is never evaluated, and nothing is printed.

You might expect a `while` macro here, too, and many languages have one.  But `while` repeats its body; it doesn't choose between bodies, so it's a form of iteration rather than a conditional.  Chapter 1.17 covers iteration, and `loop` already has a `while` clause built in.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-15-typecase/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-17-alexandria/">Next &raquo;</a><li>
</ul>
