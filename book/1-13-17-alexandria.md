<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">Additional Conditional Forms in Alexandria</li>
</ol>

## Extra Credit Exercise 1.13.17

# Additional Conditional Forms in Alexandria

Alexandria is the most widely used utility library for Common Lisp, and Exercise 1.12.17 loaded it as a dependency of your first Quicklisp project.  It adds several conditional forms that the Standard doesn't have: `xor`; `switch`, `eswitch` and `cswitch`; `if-let`, `when-let` and `when-let*`; `destructuring-case` with its `ccase` and `ecase` versions; and `whichever`, which evaluates one of its forms at random.  The rest of this chapter's Extra Credit exercises cover all of them except `whichever`.

If you use ocicl instead of Quicklisp, run `ocicl install alexandria` in your project's folder first.  You'll use each of these forms with the prefix `alex:`, a package-local nickname like the one in Exercise 1.12.7.  The package `NEW-MEN`, which you'll define below, sets it up, and the rest of this chapter's exercises use the same package.  If you start a new Lisp session along the way, evaluate its `defpackage` form again.

<!-- To be verified (2026-12-11): the ocicl command above follows ocicl's README; it has not been run here. -->

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defpackage :new-men
  (:use :cl)
  (:local-nicknames (:alex :alexandria)))

(in-package :new-men)

(if (macro-function 'alex:xor) :macro :function)

(if (macro-function 'alex:switch) :macro :function)

(if (macro-function 'alex:if-let) :macro :function)

(if (macro-function 'alex:destructuring-case) :macro :function)

(if (macro-function 'when) :macro :function)

(special-operator-p 'if)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defpackage :new-men
    (:use :cl)
    (:local-nicknames (:alex :alexandria)))
#<PACKAGE "NEW-MEN">

* (in-package :new-men)
#<PACKAGE "NEW-MEN">

* (if (macro-function 'alex:xor) :macro :function)
:MACRO

* (if (macro-function 'alex:switch) :macro :function)
:MACRO

* (if (macro-function 'alex:if-let) :macro :function)
:MACRO

* (if (macro-function 'alex:destructuring-case) :macro :function)
:MACRO

* (if (macro-function 'when) :macro :function)
:MACRO

* (special-operator-p 'if)
T
```

`macro-function` returns the function that expands a macro, or `nil` if its argument isn't the name of one, so it's a handy predicate for finding out how something is defined.  Every one of Alexandria's conditional forms is a macro, like `when`, and has to be: each one decides which of its argument forms get evaluated, which no function can do.

`if` is a different kind of operator, so `special-operator-p` is the right predicate to ask about it.  Special operators are built into the language, and every macro you'll ever use eventually expands into them and function calls.  The Standard does let an implementation define a macro for a special operator as well, so on some Lisps `macro-function` can return a function for `if`, too.

Alexandria has no `while`.  Its authors left iteration to `loop` and the other forms you'll meet in Chapter 1.16.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-16-conditional-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-18-xor/">Next &raquo;</a><li>
</ul>
