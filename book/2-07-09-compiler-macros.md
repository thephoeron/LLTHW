<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Compiler Macros</li>
</ol>

## Exercise 2.7.9

# Compiler Macros


A *compiler macro* is attached to a function, and lets the compiler rewrite calls to that function when it can do better, without changing what the function is.  The function still exists, and can be called with `funcall` or `apply`; the compiler macro only sees calls written out in code, and only when the compiler chooses to use it, which it never has to.  A compiler macro that doesn't want to rewrite a call *declines* by returning the call unchanged, which it gets through `&whole`.

The rule that follows, from the style guide in Exercise 1.1.7, is absolute: the rewritten call must mean exactly what the original meant, because you can't control whether it's used.

Here's `power`, which raises a number to a whole power, and a compiler macro that unrolls calls with a constant exponent into multiplications.

### In the REPL

```lisp
(defun power (base exponent)
  "Return BASE raised to EXPONENT, a non-negative integer."
  (let ((result 1))
    (dotimes (i exponent result)
      (setf result (* result base)))))

(define-compiler-macro power (&whole form base exponent)
  "Unroll calls with a small constant EXPONENT into multiplications."
  (if (and (integerp exponent) (<= 0 exponent 4))
      (let ((value (gensym "BASE")))
        `(let ((,value ,base))
           (* ,@(loop repeat exponent collect value) 1)))
      form))

(funcall (compiler-macro-function 'power) '(power x 3) nil)

(funcall (compiler-macro-function 'power) '(power x n) nil)

(defun cube-volume (side)
  "Return the volume of a cube with SIDE."
  (power side 3))

(list (cube-volume 2) (power 2 10) (funcall #'power 2 3))

(defun cube-volume-slowly (side)
  "Return the volume of a cube with SIDE, without the compiler macro."
  (declare (notinline power))
  (power side 3))

(cube-volume-slowly 2)
```

### What You Should See

```lisp
* (defun power (base exponent)
    "Return BASE raised to EXPONENT, a non-negative integer."
    (let ((result 1))
      (dotimes (i exponent result)
        (setf result (* result base)))))
POWER

* (define-compiler-macro power (&whole form base exponent)
    "Unroll calls with a small constant EXPONENT into multiplications."
    (if (and (integerp exponent) (<= 0 exponent 4))
        (let ((value (gensym "BASE")))
          `(let ((,value ,base))
             (* ,@(loop repeat exponent collect value) 1)))
        form))
POWER

* (funcall (compiler-macro-function 'power) '(power x 3) nil)
(LET ((#:BASE665 X))
  (* #:BASE665 #:BASE665 #:BASE665 1))

* (funcall (compiler-macro-function 'power) '(power x n) nil)
(POWER X N)

* (defun cube-volume (side)
    "Return the volume of a cube with SIDE."
    (power side 3))
CUBE-VOLUME

* (list (cube-volume 2) (power 2 10) (funcall #'power 2 3))
(8 1024 8)

* (defun cube-volume-slowly (side)
    "Return the volume of a cube with SIDE, without the compiler macro."
    (declare (notinline power))
    (power side 3))
CUBE-VOLUME-SLOWLY

* (cube-volume-slowly 2)
8
```

`compiler-macro-function` returns the compiler macro's expander, which you can call on a form to see what it does, as `macroexpand-1` shows a macro's.  With a constant exponent of 3, it writes three multiplications of the base, bound once to a gensym so that the base is evaluated once; with a variable exponent, it returns the form unchanged, declining.

`cube-volume` was compiled with the rewrite, `(power 2 10)` at the REPL wasn't rewritten because 10 is more than 4, and `funcall` never sees a compiler macro.  All three give the right answers, because the compiler macro and the function agree.  `notinline`, declared in `cube-volume-slowly`, forbids the compiler to use the compiler macro, which the Standard guarantees (CLHS 3.2.2.1.3), so that call goes through the loop.

That's the difference from a macro.  A macro *is* the operator, and there's no function behind it; a compiler macro is an optional optimization of a function that would work without it.  Use one when a function is the right interface, because it can be passed to `mapcar` and redefined, but some calls to it are common enough and simple enough to be worth compiling specially.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-08-eval-when/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-10-choosing/">Next &raquo;</a><li>
</ul>
