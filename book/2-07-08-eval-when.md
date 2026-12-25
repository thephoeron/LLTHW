<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">EVAL-WHEN</li>
</ol>

## Exercise 2.7.8

# EVAL-WHEN


A macro's expander runs at compile time, so any function it calls has to exist at compile time.  At the REPL, where everything is evaluated as soon as you type it, that's automatic.  In a file compiled with `compile-file`, it isn't: a `defun` in the file is compiled, but not run, until the compiled file is loaded, so a macro later in the same file can't call it while the file is being compiled.  `eval-when` fixes that.  `(eval-when (:compile-toplevel :load-toplevel :execute) ...)` around a definition makes the compiler evaluate it as it compiles the file, as well as compiling it for loading, and evaluating it as usual when it isn't in a file.

Here's a file with a macro that needs a helper at compile time, compiled with and without `eval-when`.

Create `units.lisp`:

```lisp
;;;; units.lisp -- a macro whose helper is needed at compile time

(defun unit-factor (unit)
  "Return how many base units are in one UNIT."
  (ecase unit
    (:tonne 1000)
    (:kilogram 1)
    (:gram 1/1000)))

(defmacro in-base-units (amount unit)
  "Expand into AMOUNT converted to base units, working out the factor at compile time."
  `(* ,amount ,(unit-factor unit)))

(defun crate-mass ()
  "Return the mass of a three-tonne crate, in kilograms."
  (in-base-units 3 :tonne))
```

Create `units-fixed.lisp`:

```lisp
;;;; units-fixed.lisp -- the same, with the helper available at compile time

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun fixed-unit-factor (unit)
    "Return how many base units are in one UNIT."
    (ecase unit
      (:tonne 1000)
      (:kilogram 1)
      (:gram 1/1000))))

(defmacro fixed-in-base-units (amount unit)
  "Expand into AMOUNT converted to base units, working out the factor at compile time."
  `(* ,amount ,(fixed-unit-factor unit)))

(defun fixed-crate-mass ()
  "Return the mass of a three-tonne crate, in kilograms."
  (fixed-in-base-units 3 :tonne))
```

### In the REPL

```lisp
(nth-value 2 (compile-file "units-fixed.lisp"))

(load "units-fixed")

(fixed-crate-mass)

(macroexpand-1 '(fixed-in-base-units 3 :gram))
```

### What You Should See

```lisp
* (nth-value 2 (compile-file "units-fixed.lisp"))
NIL

* (load "units-fixed")
T

* (fixed-crate-mass)
3000

* (macroexpand-1 '(fixed-in-base-units 3 :gram))
(* 3 1/1000)
T
```

The fixed file compiles cleanly: the third value of `compile-file`, which says whether compiling failed, is `NIL`, and `fixed-crate-mass` returns 3000 when the compiled file is loaded.  Now compile the first file the same way:

```lisp
* (compile-file "units.lisp")
; compiling file "/home/you/meta/units.lisp" (written 24 DEC 2026 04:54:48 PM):

; file: /home/you/meta/units.lisp
; in: DEFUN CRATE-MASS
;     (IN-BASE-UNITS 3 :TONNE)
;
; caught ERROR:
;   during macroexpansion of (IN-BASE-UNITS 3 :TONNE). Use *BREAK-ON-SIGNALS* to
;   intercept.
;
;    The function COMMON-LISP-USER::UNIT-FACTOR is undefined.
;    It is defined earlier in the file but is not available at compile-time.
;
; compilation unit finished
;   caught 1 ERROR condition


; wrote /home/you/meta/units.fasl
; compilation finished in 0:00:00.012
#P"/home/you/meta/units.fasl"
T
T
```

Compiling `units.lisp` fails at `crate-mass`, where the compiler expands `in-base-units`, whose expander calls `unit-factor`, which was compiled but never run, so it doesn't exist yet.  SBCL even says so: the function is defined earlier in the file, but isn't available at compile time.  It still writes a compiled file, but its third value, `T`, says that compiling failed, and the compiled `crate-mass` would signal the error if it were called.  The expansion shows the conversion factor worked out at compile time and written into the code as a constant.

The three situations mean: `:compile-toplevel`, evaluate the form while compiling the file; `:load-toplevel`, compile it into the file so it's evaluated when the file is loaded; `:execute`, evaluate it when it isn't being compiled from a file, as at the REPL.  The three together, as here, mean "everywhere", which is what a macro's helpers need.

The same applies to anything else a macro uses at compile time: constants, variables, and classes, which is why Variorum's `define-data`, in Exercise 2.6.16, wrapped its classes in `eval-when`.  A common layout puts macro helpers in a file of their own, loaded before the files that use the macros, which ASDF's `:serial t` from Chapter 1.20 makes easy.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-07-symbol-macrolet/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-09-compiler-macros/">Next &raquo;</a><li>
</ul>
