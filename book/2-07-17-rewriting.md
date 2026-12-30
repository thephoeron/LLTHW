<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Rewriting Code</li>
</ol>

## Exercise 2.7.17

# Rewriting Code


A rule rewrites a form when its pattern matches.  To rewrite a whole program, apply the rules everywhere: first to the innermost forms, so that the simplest parts are simplified first, then to the forms around them, and again to anything a rule produced, until no rule matches anywhere.  That's the strategy *innermost first*, and it's what `rewrite` does.  It skips quoted forms, because their contents are data, which Exercise 2.7.14 showed is the first thing a naive walk gets wrong.

`with-rewrites` is the macro that applies it: it takes the rules and a body, rewrites the body at macroexpansion time, and returns the result as its expansion, so that the compiler only ever sees the simplified code.

Add to the end of `rewrite.lisp`:

```lisp
(defun rewrite-once (form rules)
  "Return FORM rewritten by the first of RULES whose pattern matches it, and
T, or FORM and NIL if none does."
  (dolist (rule rules (values form nil))
    (multiple-value-bind (bindings ok) (match-pattern (first rule) form)
      (when ok
        (return (values (fill-template (second rule) bindings) t))))))

(defun rewrite (form rules)
  "Return FORM with RULES applied from the innermost forms out, until none applies."
  (cond ((atom form) form)
        ((eq (first form) 'quote) form)
        (t (let ((form (mapcar (lambda (part) (rewrite part rules)) form)))
             (multiple-value-bind (new changed) (rewrite-once form rules)
               (if changed (rewrite new rules) new))))))

(defmacro with-rewrites ((&rest rules) &body body)
  "Rewrite BODY with RULES, each (pattern template), at macroexpansion time,
and run the result."
  `(progn ,@(rewrite body rules)))
```

### In the REPL

```lisp
(load "rewrite.lisp")

(defparameter *rules*
  '(((+ ?x 0) ?x) ((+ 0 ?x) ?x) ((* ?x 1) ?x) ((* 1 ?x) ?x)
    ((* ?x 0) 0) ((* 0 ?x) 0) ((- ?x ?x) 0) ((expt ?x 1) ?x)))

(rewrite '(* (+ volume 0) (expt density 1)) *rules*)

(rewrite '(list '(+ x 0) (- (sin angle) (sin angle))) *rules*)

(macroexpand-1 '(with-rewrites (((+ ?x 0) ?x) ((* ?x 1) ?x) ((expt ?x 1) ?x))
                  (defun mass (volume density)
                    "Return the mass of VOLUME at DENSITY."
                    (* (+ volume 0) (expt density 1)))))

(with-rewrites (((+ ?x 0) ?x) ((* ?x 1) ?x) ((expt ?x 1) ?x))
  (defun mass (volume density)
    "Return the mass of VOLUME at DENSITY."
    (* (+ volume 0) (expt density 1))))

(mass 3 1000)

(with-rewrites (((* ?x 0) 0))
  (defun careless (n)
    "Return zero times the result of a call that prints."
    (* (print n) 0)))

(careless 5)
```

### What You Should See

```lisp
* (load "rewrite.lisp")
T

* (defparameter *rules*
    '(((+ ?x 0) ?x) ((+ 0 ?x) ?x) ((* ?x 1) ?x) ((* 1 ?x) ?x)
      ((* ?x 0) 0) ((* 0 ?x) 0) ((- ?x ?x) 0) ((expt ?x 1) ?x)))
*RULES*

* (rewrite '(* (+ volume 0) (expt density 1)) *rules*)
(* VOLUME DENSITY)

* (rewrite '(list '(+ x 0) (- (sin angle) (sin angle))) *rules*)
(LIST '(+ X 0) 0)

* (macroexpand-1 '(with-rewrites (((+ ?x 0) ?x) ((* ?x 1) ?x) ((expt ?x 1) ?x))
                    (defun mass (volume density)
                      "Return the mass of VOLUME at DENSITY."
                      (* (+ volume 0) (expt density 1)))))
(PROGN
 (DEFUN MASS (VOLUME DENSITY)
   "Return the mass of VOLUME at DENSITY."
   (* VOLUME DENSITY)))
T

* (with-rewrites (((+ ?x 0) ?x) ((* ?x 1) ?x) ((expt ?x 1) ?x))
    (defun mass (volume density)
      "Return the mass of VOLUME at DENSITY."
      (* (+ volume 0) (expt density 1))))
MASS

* (mass 3 1000)
3000

* (with-rewrites (((* ?x 0) 0))
    (defun careless (n)
      "Return zero times the result of a call that prints."
      (* (print n) 0)))
CARELESS

* (careless 5)
0
```

`rewrite` simplifies the inside of the product first, `(+ volume 0)` to `volume` and `(expt density 1)` to `density`, and then finds nothing more to do with `(* volume density)`.  The quoted `(+ x 0)` is left as it was, and the two `sin`s cancel.  The expansion of `with-rewrites` is a `progn` around a `defun` whose body is already simplified, and that's what gets compiled.

Notice what `rewrite` didn't avoid: it treated the `defun`'s lambda list and docstring as forms too.  No rule matched them, so no harm was done, but a rule like `((volume) ...)` would have rewritten the lambda list.  A full code walker, from Exercise 2.7.14, would know which parts are code; this one relies on the rules being about arithmetic, which never looks like a lambda list.

`careless` shows the deeper limit.  The rule `((* ?x 0) 0)` is true of numbers, but it also throws away `?x`, and here `?x` was a call to `print`, so the printing never happens.  Rewrite rules that delete or duplicate parts of code are only safe when those parts are pure, as in Chapter 2.4, and the rules can't tell.  The next exercise makes the macro check what it can about its rules; this limit is one it can't check, so it's a rule for whoever writes rules.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-16-matching/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-18-checking/">Next &raquo;</a><li>
</ul>
