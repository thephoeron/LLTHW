<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Special Variables as Parameters</li>
</ol>

## Exercise 1.8.11

# Special Variables as Parameters

A parameter is a binding, and a special variable's bindings are always dynamic, so a parameter named by a special variable makes a dynamic binding too.  This is the surprise you met in Exercise 1.1.5, where a parameter named `foo` turned out to rebind a global variable that `defvar` had defined.  Now you can see exactly what happens.

### In the REPL

```lisp
(defvar *suit* "Oscar")

(defun suit-report ()
  *suit*)

(defun try-on (*suit*)
  (suit-report))

(try-on "Lars Eklund's suit")

*suit*

(defvar suit "Oscar")

(defun report-plain ()
  suit)

(defun wear (suit)
  (report-plain))

(wear "a borrowed suit")
```

### What You Should See

```lisp
* (defvar *suit* "Oscar")
*SUIT*

* (defun suit-report ()
    *suit*)
SUIT-REPORT

* (defun try-on (*suit*)
    (suit-report))
TRY-ON

* (try-on "Lars Eklund's suit")
"Lars Eklund's suit"

* *suit*
"Oscar"

* (defvar suit "Oscar")
SUIT

* (defun report-plain ()
    suit)
REPORT-PLAIN

* (defun wear (suit)
    (report-plain))
WEAR

* (wear "a borrowed suit")
"a borrowed suit"
```

`try-on` binds its parameter `*suit*`, but because `*suit*` is special, the binding is dynamic, and `suit-report` sees `"Lars Eklund's suit"` while `try-on` runs, just as it would inside a `let`.  When `try-on` returns, `*suit*` is `"Oscar"` again.  With earmuffs, at least, you can see it coming.

The second half of the example is the trap.  `(defvar suit "Oscar")` proclaims the plain symbol `suit` special, everywhere and for good.  From then on, every parameter named `suit`, in every function you write, is a dynamic binding, so `report-plain` sees the argument passed to `wear` even though `report-plain` takes no arguments at all.  Nothing in `wear` or `report-plain` warns you about it.  That's why the style guide in Exercise 1.1.7 tells you to give special variables earmuffs: so that a special variable can never be mistaken for an ordinary one.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-10-rebinding-specials/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-12-setq-setf/">Next &raquo;</a><li>
</ul>
