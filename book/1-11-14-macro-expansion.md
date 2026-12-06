<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Macro Expansion</li>
</ol>

## Exercise 1.11.14

# Macro Expansion

You've used `macroexpand-1` before, to see what `defun` and `lambda` expand into.  It expands a macro call once, and returns two values: the expansion, and `T` if the form was a macro call that it expanded.  `macroexpand` keeps expanding the result until it's no longer a macro call.  This exercise also looks at *when* expansion happens, which matters as soon as you change a macro.

### In the REPL

```lisp
(defmacro unless-zero (n &body body)
  (list 'unless (list 'zerop n) (cons 'progn body)))

(macroexpand-1 '(unless-zero fuel (print fuel)))

(macroexpand '(unless-zero fuel (print fuel)))

(defmacro fuel-units ()
  1000)

(defun tanks-needed (litres)
  (ceiling litres (fuel-units)))

(tanks-needed 2500)

(defmacro fuel-units ()
  500)

(tanks-needed 2500)

(defun tanks-needed (litres)
  (ceiling litres (fuel-units)))

(tanks-needed 2500)
```

### What You Should See

```lisp
* (defmacro unless-zero (n &body body)
    (list 'unless (list 'zerop n) (cons 'progn body)))
UNLESS-ZERO

* (macroexpand-1 '(unless-zero fuel (print fuel)))
(UNLESS (ZEROP FUEL) (PROGN (PRINT FUEL)))
T

* (macroexpand '(unless-zero fuel (print fuel)))
(IF (ZEROP FUEL)
    NIL
    (PROGN (PRINT FUEL)))
T

* (defmacro fuel-units ()
    1000)
FUEL-UNITS

* (defun tanks-needed (litres)
    (ceiling litres (fuel-units)))
TANKS-NEEDED

* (tanks-needed 2500)
3
-500

* (defmacro fuel-units ()
    500)
FUEL-UNITS

* (tanks-needed 2500)
3
-500

* (defun tanks-needed (litres)
    (ceiling litres (fuel-units)))
TANKS-NEEDED

* (tanks-needed 2500)
5
0
```

This version of `unless-zero` expands into `unless`, which is a standard macro itself.  `macroexpand-1` stops after one step, showing the `unless`; `macroexpand` goes on and expands the `unless` too, into SBCL's own expansion for it, here an `if`.  The Standard doesn't say what a standard macro expands into, so yours may differ.  Neither function expands macro calls nested inside the result: only the form as a whole.

`fuel-units` is a macro with no arguments, whose expansion is a number, and `tanks-needed` uses it.  After `fuel-units` is redefined to expand into 500, `tanks-needed` still gives the old answer.  SBCL compiles every function as you define it, and the Standard requires the compiler to expand every macro call at compile time, so that it isn't expanded again when the code runs: the 1000 is built into the compiled function.  Only when `tanks-needed` is defined again does it pick up the new expansion.  `ceiling`, from Chapter 1.6, returns the remainder as a second value, which is why you see two lines.

So whenever you change a macro, redefine---or, in a file, recompile---the code that uses it.  An implementation that interprets code rather than compiling it may expand a macro each time the code runs, so don't depend on the old expansion surviving, either.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-13-defining-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-15-backquote/">Next &raquo;</a><li>
</ul>
