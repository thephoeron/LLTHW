<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">What a Domain-Specific Language Is</li>
</ol>

## Exercise 1.20.1

# What a Domain-Specific Language Is

A *domain-specific language* gives you a vocabulary and a grammar for one kind of problem, and nothing else.  You've already used three.  The `loop` macro from Chapter 1.17 is a language for iteration; the control strings of `format` from Chapter 1.19 are a language for producing text; and Iterate, from Chapter 1.18, is a language for iteration again, written as a library by someone who wanted a different syntax for the same job.

The first two show the two broad ways a DSL can sit inside Lisp.  A `loop` form is *embedded* syntax: its clauses are symbols and forms that the `loop` macro reads when your code is compiled, and turns into ordinary Lisp.  A `format` control string is *string-based*: Lisp sees only a string, and `format` parses it each time it's called.  Iterate is embedded too, but unlike `loop`, every clause in it is an S-Expression.

Here is one small job---printing a list of names separated by commas---written in all three.  Iterate needs loading first, just as you did in Exercise 1.18.1.

### In the REPL

```lisp
(ql:quickload "iterate" :silent t)

(defpackage :water-brothers
  (:use :cl :iterate))

(in-package :water-brothers)

(defparameter *names* '(mike jill ben))

(format nil "~{~A~^, ~}" *names*)

(with-output-to-string (out)
  (loop for (name . more) on *names*
        do (princ name out)
        when more
          do (princ ", " out)))

(with-output-to-string (out)
  (iter (for (name . more) on *names*)
        (princ name out)
        (when more
          (princ ", " out))))

(let ((control "~{~A~^ and ~}"))
  (format nil control *names*))
```

### What You Should See

```lisp
* (ql:quickload "iterate" :silent t)
("iterate")

* (defpackage :water-brothers
    (:use :cl :iterate))
#<PACKAGE "WATER-BROTHERS">

* (in-package :water-brothers)
#<PACKAGE "WATER-BROTHERS">

* (defparameter *names* '(mike jill ben))
*NAMES*

* (format nil "~{~A~^, ~}" *names*)
"MIKE, JILL, BEN"

* (with-output-to-string (out)
    (loop for (name . more) on *names*
          do (princ name out)
          when more
            do (princ ", " out)))
"MIKE, JILL, BEN"

* (with-output-to-string (out)
    (iter (for (name . more) on *names*)
          (princ name out)
          (when more
            (princ ", " out))))
"MIKE, JILL, BEN"

* (let ((control "~{~A~^ and ~}"))
    (format nil control *names*))
"MIKE and JILL and BEN"
```

All three give the same string, but they aren't equally good at it.  The control string says what the output looks like and almost nothing else: `~{...~}` loops over the list, `~A` prints each name, and `~^` stops before the last separator.  That's what a good DSL does---it lets you write in the terms of the domain, which here is a line of text.  The `loop` and `iter` versions have to spell out the iteration and the separator test themselves, because iteration is their domain, not text.

The last form shows what it means for a DSL to be string-based.  The control string is just a value, held in a variable and built at run time if you like, and `format` doesn't know what it says until it's called.  An embedded DSL is the other way round: the `loop` and `iter` forms are read and expanded once, when your code is compiled, and never parsed again.

Iterate's S-Expression syntax matters more than it looks.  Because every clause is a list, your editor indents it, `macroexpand` shows it, and other macros can produce it---which is how you wrote clauses of your own in Exercise 1.18.21.  A macro that wanted to write `loop` clauses would have to string keywords together in the right order, with nothing to mark where one clause ends.  When you design a DSL of your own, give it the same advantage: use S-Expressions wherever the domain will let you.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-00-dsl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-02-dsls-as-data/">Next &raquo;</a><li>
</ul>
