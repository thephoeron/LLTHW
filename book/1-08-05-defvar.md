<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">DEFVAR: Global Special Variables</li>
</ol>

## Exercise 1.8.5

# DEFVAR: Global Special Variables

`defvar` defines a global variable, like `defparameter`, and both *proclaim* the variable *special*: every binding of that name, anywhere, is dynamic rather than lexical, as you saw in Exercise 1.1.5.  The difference between them is what happens when the variable already has a value.  `defvar` assigns its initial value only if the variable is unbound---and if you leave the initial value out, it just proclaims the variable special and leaves it unbound.  `boundp` tells you whether a variable has a value, and `makunbound` takes its value away.

### In the REPL

```lisp
(defvar *pharmacy* "Charton's Pharmacy")

*pharmacy*

(defvar *pharmacy* "Jay's Drive-In")

*pharmacy*

(defvar *winner*)

(boundp '*winner*)

*winner*

(setf *winner* "Xenia Donahue")

(boundp '*winner*)

(makunbound '*winner*)

(boundp '*winner*)
```

### What You Should See

```lisp
* (defvar *pharmacy* "Charton's Pharmacy")
*PHARMACY*

* *pharmacy*
"Charton's Pharmacy"

* (defvar *pharmacy* "Jay's Drive-In")
*PHARMACY*

* *pharmacy*
"Charton's Pharmacy"

* (defvar *winner*)
*WINNER*

* (boundp '*winner*)
NIL

* *winner*
;; Error (UNBOUND-VARIABLE): The variable *WINNER* is unbound.

* (setf *winner* "Xenia Donahue")
"Xenia Donahue"

* (boundp '*winner*)
T

* (makunbound '*winner*)
*WINNER*

* (boundp '*winner*)
NIL
```

The first `defvar` gives `*pharmacy*` its value, but the second one does nothing at all: `*pharmacy*` already has a value, so `defvar` leaves it alone and doesn't even evaluate `"Jay's Drive-In"`.  That's exactly what you want for state your program builds up, like a database or a game in progress, because loading your source file again won't wipe it out.

`(defvar *winner*)`, with no initial value, makes `*winner*` special but leaves it unbound, so `boundp` is false and reading it signals an `unbound-variable` error.  Once you assign it with `setf`, it has a value; `makunbound` takes the value away again, so `boundp` is false once more.  Every one of these forms returns the variable's name, which is all `defvar` and `makunbound` promise to return.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-04-namespaces/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-06-defparameter/">Next &raquo;</a><li>
</ul>
