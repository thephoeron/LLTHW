<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Inlining and Compiler Macros</li>
</ol>

## Exercise 2.24.14

# Inlining and Compiler Macros


A function call costs a little time, and, more importantly, it hides the callee's code from the compiler at the call site: the compiler can't use what it knows about the arguments to optimize the callee's body, and can't know the type of what it returns.  *Inlining* a function, as Exercise 1.20.6 did with `(declaim (inline twice))`, makes the compiler copy the function's body into each call, where the caller's declarations apply to it.  The price is bigger code, and a redefinition of the function that doesn't reach the callers already compiled, which is why `inline` is for small functions that rarely change.

A *compiler macro*, from Exercise 2.7.9, does something more selective: it lets a function have a second definition, used only by the compiler, that rewrites particular calls into something faster that means exactly the same.  It's an optimization only, by the rules of the style guide: no implementation is required to use it, and none may inside `notinline`, so the rewritten code must behave exactly as the call would.  Here `power` raises a number to a non-negative integer power by repeated multiplication, and its compiler macro rewrites a call with a small constant exponent into the multiplications themselves, written out, and declines, by returning the call unchanged, for anything else.

Create `power.lisp`:

```lisp
;;;; power.lisp --- inlining, and a compiler macro

(declaim (inline square))

(defun square (x)
  "Return X times X."
  (* x x))

(defun power (x n)
  "Return X raised to N, a non-negative integer, by repeated multiplication."
  (if (zerop n)
      1
      (* x (power x (1- n)))))

(define-compiler-macro power (&whole form x n)
  "Rewrite a call to POWER with a constant exponent from 0 to 8 into multiplications; leave any
other call as it is."
  (if (and (integerp n) (<= 0 n 8))
      (let ((value (gensym "X")))
        `(let ((,value ,x))
           (* ,@(loop repeat n collect value))))
      form))
```

### In the REPL

```lisp
(load "bench.lisp")

(load "power.lisp")

(compiler-says '(lambda (speed)
                 (declare (double-float speed) (optimize speed))
                 (* 0.5d0 (square speed))))

(compiler-says '(lambda (speed)
                 (declare (double-float speed) (optimize speed) (notinline square))
                 (* 0.5d0 (square speed))))

(funcall (compiler-macro-function 'power) '(power (+ a b) 3) nil)

(funcall (compiler-macro-function 'power) '(power a n) nil)

(funcall (compiler-macro-function 'power) '(funcall #'power a 2) nil)

(list (power 2 10) (funcall #'power 2 10) (power 3 0))
```

### What You Should See

```lisp
* (load "bench.lisp")
T

* (load "power.lisp")
T

* (compiler-says '(lambda (speed)
                   (declare (double-float speed) (optimize speed))
                   (* 0.5d0 (square speed))))
("doing float to pointer coercion (cost 13) to \"<return value>\"")

* (compiler-says '(lambda (speed)
                   (declare (double-float speed) (optimize speed) (notinline square))
                   (* 0.5d0 (square speed))))
("forced to do GENERIC-* (cost 30)
      unable to do inline float arithmetic (cost 5) because:
      The first argument is a T, not a DOUBLE-FLOAT.
      The result is a (VALUES (OR DOUBLE-FLOAT (COMPLEX DOUBLE-FLOAT))
                              &OPTIONAL), not a (VALUES DOUBLE-FLOAT &OPTIONAL).
      unable to do inline float arithmetic (cost 5) because:
      The first argument is a T, not a (COMPLEX DOUBLE-FLOAT).
      The result is a (VALUES (OR DOUBLE-FLOAT (COMPLEX DOUBLE-FLOAT))
                              &OPTIONAL), not a (VALUES (COMPLEX DOUBLE-FLOAT)
                                                        &OPTIONAL).")

* (funcall (compiler-macro-function 'power) '(power (+ a b) 3) nil)
(LET ((#:X689 (+ A B)))
  (* #:X689 #:X689 #:X689))

* (funcall (compiler-macro-function 'power) '(power a n) nil)
(POWER A N)

* (funcall (compiler-macro-function 'power) '(funcall #'power a 2) nil)
(LET ((#:X690 A))
  (* #:X690 #:X690))

* (list (power 2 10) (funcall #'power 2 10) (power 3 0))
(1024 1024 1)
```

With `square` inlined, the compiler had only the boxed return value to report; with the same code compiled under `notinline`, it couldn't see inside `square`, so it didn't know what type `square` returned, and the multiplication by 0.5 became generic, which its note explains.  The declaration on the caller's variable only helped where the callee's body was visible.

The compiler macro rewrote `(power (+ a b) 3)` into a `let` that evaluates `(+ a b)` once and multiplies it by itself three times, which is why the gensym: without it, the argument would be evaluated three times, and a call to `power` with a side effect in its argument would have changed what it did.  It declined for a variable exponent, returning the form unchanged, and it worked for a call through `funcall` with `#'power`, since the standard has a compiler macro's lambda list destructure the arguments after the function in that shape too, while `&whole` is the whole form, which is what to return to decline.

The results were the same whether the rewrite happened or not, which is the one rule for compiler macros that matters: the program must mean the same thing with them or without them.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-13-disassemble/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-15-language/">Next &raquo;</a><li>
</ul>
