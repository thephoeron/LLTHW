<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Symbol Macros</li>
</ol>

## Exercise 1.11.19

# Symbol Macros

A *symbol macro* is a symbol that expands into a form wherever it's used as a variable.  `symbol-macrolet` defines symbol macros locally, the way `let` binds variables; `define-symbol-macro` defines one globally.  Setting a symbol macro with `setf`, or even `setq`, sets whatever place it expands into.  And in Exercise 1.8.16, you read that Common Lisp has no global lexical variables, but that a symbol macro can stand in for one.  This exercise shows how.

### In the REPL

```lisp
(let ((ship (list 100 :gay-deceiver)))
  (symbol-macrolet ((fuel (first ship)))
    (incf fuel 25)
    (list fuel ship)))

(setf (symbol-value '%population%) 1000)

(define-symbol-macro population (symbol-value '%population%))

population

(defun report-population ()
  (format nil "~D settlers on Barsoom" population))

(report-population)

(setf population 1200)

(report-population)

(let ((population 3))
  (report-population))

(defparameter *settler-counter*
  (let ((population 0))
    (lambda () (incf population))))

(funcall *settler-counter*)

(funcall *settler-counter*)

population
```

### What You Should See

```lisp
* (let ((ship (list 100 :gay-deceiver)))
    (symbol-macrolet ((fuel (first ship)))
      (incf fuel 25)
      (list fuel ship)))
(125 (125 :GAY-DECEIVER))

* (setf (symbol-value '%population%) 1000)
1000

* (define-symbol-macro population (symbol-value '%population%))
POPULATION

* population
1000

* (defun report-population ()
    (format nil "~D settlers on Barsoom" population))
REPORT-POPULATION

* (report-population)
"1000 settlers on Barsoom"

* (setf population 1200)
1200

* (report-population)
"1200 settlers on Barsoom"

* (let ((population 3))
    (report-population))
"1200 settlers on Barsoom"

* (defparameter *settler-counter*
    (let ((population 0))
      (lambda () (incf population))))
*SETTLER-COUNTER*

* (funcall *settler-counter*)
1

* (funcall *settler-counter*)
2

* population
1200
```

Inside the `symbol-macrolet`, `fuel` means `(first ship)`, so `(incf fuel 25)` increments the first element of `ship`, and the list itself shows the change.

`%population%` holds the real value, in its global value cell: setting a symbol's value with `symbol-value`, as you saw in Chapter 1.8, doesn't declare it special.  `population` is a global symbol macro that expands into a reference to that cell, so reading it, setting it with `setf`, and using it in a function all work as if it were a global variable.  But it isn't special.  The `let` that binds `population` to 3 makes an ordinary lexical variable, which shadows the symbol macro only in code written inside the `let`.  `report-population` was written outside, so it still sees 1200---and SBCL warns, in a style warning, that the local `population` is never used, which is quite true.  With `defvar`, a `let` like that would have changed what `report-population` sees, as Exercise 1.8.10 showed.

Since a `let` makes a lexical binding, a closure can capture it: `*settler-counter*` counts with its own private `population`, and the global value is unchanged.  That's what a global lexical variable gives you.  The `%` signs around `%population%` are only a convention, to warn people away from the real storage; Lispers who use this technique often write a macro, usually called `deflex` or `define-global-lexical`, to hide the two steps.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-18-variable-capture/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-20-macros-combinators/">Next &raquo;</a><li>
</ul>
