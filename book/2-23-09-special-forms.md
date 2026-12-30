<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">Special Forms from Inside</li>
</ol>

## Exercise 2.23.9

# Special Forms from Inside


A special form is an operator that doesn't evaluate all its operands in the ordinary way: `if` evaluates only one of its branches, `quote` none of its operand.  In Common Lisp, a program adds special forms with macros, which rewrite code before it runs, as Chapter 1.11 showed.  In a reflective language, a program can add them with reflective procedures, which decide at run time which operands to evaluate, and in what environment, as the interpreter itself does.

`when`, `unless` and `and` are written here in the little Lisp, as reflective procedures.  Each takes its operands unevaluated, evaluates them with `eval` in the environment of the call, only as far as it needs to, and hands the result to the call's continuation.  `and` builds a smaller `and` form from the operands it hasn't used, and evaluates that, so it's recursive in the way a macro's expansion is.

Create `forms.lisp`:

```lisp
;;;; forms.lisp --- special forms of the little Lisp, written in the little Lisp

(defparameter *forms*
  '((define when
      (reflective (operands env k)
        (if (eval (first operands) env)
            (k (eval (cons 'begin (rest operands)) env))
            (k nil))))
    (define unless
      (reflective (operands env k)
        (if (eval (first operands) env)
            (k nil)
            (k (eval (cons 'begin (rest operands)) env)))))
    (define and
      (reflective (operands env k)
        (if (null operands)
            (k t)
            ((lambda (value)
               (if (null (rest operands))
                   (k value)
                   (if value
                       (k (eval (cons 'and (rest operands)) env))
                       (k nil))))
             (eval (first operands) env))))))
  "WHEN, UNLESS and AND, as definitions in the little Lisp.")
```

### In the REPL

```lisp
(load "tower.lisp")

(load "forms.lisp")

(mapcar #'run *forms*)

(run '(when (> 3 2) (show 'pouring) 'served))

(run '(unless (> 3 2) (show 'pouring) 'served))

(run '(and 1 2 3))

(run '(and 1 nil (show 'never-evaluated)))

(run '((lambda (glass) (and glass (first glass))) (list 'gin 'tonic)))

(run 'when)
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (load "forms.lisp")
T

* (mapcar #'run *forms*)
(WHEN UNLESS AND)

* (run '(when (> 3 2) (show 'pouring) 'served))
POURING
SERVED

* (run '(unless (> 3 2) (show 'pouring) 'served))
NIL

* (run '(and 1 2 3))
3

* (run '(and 1 nil (show 'never-evaluated)))
NIL

* (run '((lambda (glass) (and glass (first glass))) (list 'gin 'tonic)))
GIN

* (run 'when)
#<REFLECTIVE (OPERANDS ENV K)>
```

`when` evaluated its body only when the test was true; `unless`, only when it was false.  `and` stopped at the first false operand, so `show` never printed, and returned the last value when every operand was true, just as Common Lisp's does.  Inside the procedure, `and` evaluated `glass` in the procedure's frame, through the environment it was given.

The last form shows the difference from a macro: `when` is a value, a reflective procedure bound to a global variable like any other, so it could be passed as an argument, stored in a list, or redefined while the program runs.  A Common Lisp macro is expanded once, at compile time, and the code that used it keeps the expansion, while a reflective procedure runs every time it's called, and pays for it, a cost Exercise 2.23.16 comes back to.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-08-reflection/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-10-changing/">Next &raquo;</a><li>
</ul>
