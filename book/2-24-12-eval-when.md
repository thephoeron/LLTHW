<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">EVAL-WHEN</li>
</ol>

## Exercise 2.24.12

# EVAL-WHEN


A file of Lisp code lives through three times.  At *compile time*, `compile-file` reads each form, expands its macros and compiles it, without running it.  At *load time*, `load` runs the compiled forms, defining the functions and setting the variables.  And at *run time*, the program calls what was defined.  Most code only has to exist at load time and after, but a macro's expander runs at compile time, so anything the expander calls has to exist at compile time too, and a `defun` in the same file doesn't make its function exist then, only at load time.

`eval-when` says when its body is evaluated: `:compile-toplevel`, while the file is compiled; `:load-toplevel`, when the compiled file is loaded; and `:execute`, when the form is evaluated without compiling the file, as at the REPL or with `load` on the source.  Wrapping a helper in all three makes it exist at every time, which is what a macro's helper needs, and what `defmacro` itself does for the macro: the standard says a `defmacro` in a file being compiled makes the macro available for the rest of the file.

Here the macro is `km`, which converts kilometres to metres when the code is compiled, so the program never does the multiplication at all.  The first file defines its helper the ordinary way, and the second wraps it in `eval-when`.

Create `broken-units.lisp`:

```lisp
;;;; broken-units.lisp --- a macro whose helper doesn't exist at compile time

(defun %kilometres-to-metres (kilometres)
  "Return KILOMETRES in metres."
  (* kilometres 1000))

(defmacro km (kilometres)
  "Expand into KILOMETRES in metres, computed at compile time."
  (%kilometres-to-metres kilometres))

(defparameter *track* (km 3)
  "The length of the catapult's track, in metres.")
```

Create `units.lisp`:

```lisp
;;;; units.lisp --- the same macro, with its helper defined at compile time too

(eval-when (:compile-toplevel :load-toplevel :execute)
  (defun %kilometres-to-metres (kilometres)
    "Return KILOMETRES in metres."
    (* kilometres 1000)))

(defmacro km (kilometres)
  "Expand into KILOMETRES in metres, computed at compile time."
  (%kilometres-to-metres kilometres))

(defparameter *track* (km 3)
  "The length of the catapult's track, in metres.")
```

### In the REPL

```lisp
(fboundp '%kilometres-to-metres)

(nth-value 2 (compile-file "broken-units.lisp"))

(fboundp '%kilometres-to-metres)

(defparameter *compiled* (multiple-value-list (compile-file "units.lisp")))

(third *compiled*)

(fboundp '%kilometres-to-metres)

(boundp '*track*)

(load (first *compiled*))

*track*

(macroexpand-1 '(km 384400))
```

### What You Should See

```lisp
* (fboundp '%kilometres-to-metres)
NIL

* (nth-value 2 (compile-file "broken-units.lisp"))
T

* (fboundp '%kilometres-to-metres)
NIL

* (defparameter *compiled* (multiple-value-list (compile-file "units.lisp")))
*COMPILED*

* (third *compiled*)
NIL

* (fboundp '%kilometres-to-metres)
#<FUNCTION %KILOMETRES-TO-METRES>

* (boundp '*track*)
NIL

* (load (first *compiled*))
T

* *track*
3000

* (macroexpand-1 '(km 384400))
384400000
T
```

Compiling `broken-units.lisp` failed, its third value true: when the compiler expanded `(km 3)`, the helper didn't exist, since its `defun` had only been compiled, not run.  SBCL printed a report of the error while compiling, which is left out of the transcript here, and carried on with the rest of the file, as `compile-file` is allowed to, and the helper still didn't exist afterwards.

Compiling `units.lisp` succeeded, and the helper existed after compiling, before anything was loaded, because `eval-when` with `:compile-toplevel` evaluated its `defun` in the compiler's own image.  `*track*` still wasn't bound: its `defparameter` had only been compiled.  Loading the compiled file bound it to 3000, computed by the expansion, and the distance from Earth to Luna, in kilometres, expanded into a constant in metres.

That `fboundp` came back true after compiling is a reminder of what `:compile-toplevel` really does: it changes the image that's compiling, which is usually the image you're working in.  When you compile a file at the REPL, its compile-time definitions stay behind in your image, and a later build in a fresh image, which relies on them being there, can fail where your REPL didn't.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-11-declaim/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-13-disassemble/">Next &raquo;</a><li>
</ul>
