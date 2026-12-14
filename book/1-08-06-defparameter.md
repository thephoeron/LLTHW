<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">DEFPARAMETER: Dynamic Binding Revisited</li>
</ol>

## Exercise 1.8.6

# DEFPARAMETER: Dynamic Binding Revisited

`defparameter` is the form you've used since Chapter 1.1, and now you can see how it differs from `defvar`.  It also defines a global special variable, but it *always* assigns its initial value, whether the variable already has one or not.  Use it for values your program reads but doesn't change, the *parameters* the chapter title refers to, so that editing the value in your source file and loading it again takes effect.

### In the REPL

```lisp
(defparameter *prize* "a trip to the Moon")

*prize*

(defparameter *prize* "a used space suit")

*prize*

(defvar *pharmacy* "Charton's Pharmacy")

(defparameter *pharmacy* "Jay's Drive-In")

*pharmacy*
```

### What You Should See

```lisp
* (defparameter *prize* "a trip to the Moon")
*PRIZE*

* *prize*
"a trip to the Moon"

* (defparameter *prize* "a used space suit")
*PRIZE*

* *prize*
"a used space suit"

* (defvar *pharmacy* "Charton's Pharmacy")
*PHARMACY*

* (defparameter *pharmacy* "Jay's Drive-In")
*PHARMACY*

* *pharmacy*
"Jay's Drive-In"
```

Each `defparameter` assigns `*prize*` a new value, so the second one replaces the first.  It does the same even to a variable that `defvar` defined: the `defvar` gives `*pharmacy*` its value, and the `defparameter` after it replaces that value unconditionally.

So the rule of thumb is simple.  Use `defparameter` for settings you might edit and reload, and `defvar` for state you want to survive a reload.  The Standard notes that the choice is often made for subjective reasons, but it does make a visible difference.  Whichever you use, give the variable earmuffs, because both make it special, and Exercises 1.8.10 and 1.8.11 show you why that matters.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-05-defvar/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-07-let/">Next &raquo;</a><li>
</ul>
