<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Recursive Grammars</li>
</ol>

## Exercise 1.21.17

# Recursive Grammars

In Exercise 1.21.11, you found out that a regular expression can't handle parentheses inside parentheses.  A grammar can, because a rule can use itself.  To show off what that means, here's a calculator that understands arithmetic the way that most people write it.

### In the REPL

```lisp
(ql:quickload "esrap" :silent t)

(defpackage :calculator
  (:use :cl :esrap))

(in-package :calculator)

(defrule spaces (* " ")
  (:constant nil))

(defrule number (and (+ (character-ranges (#\0 #\9))) spaces)
  (:function first)
  (:text t)
  (:function parse-integer))

(defrule add-or-subtract (and (or "+" "-") spaces)
  (:function first))

(defrule multiply-or-divide (and (or "*" "/") spaces)
  (:function first))

(defun build-form (first-value others)
  (reduce (lambda (form other)
            (destructuring-bind (operator value) other
              (list (find-symbol operator :cl) form value)))
          others
          :initial-value first-value))

(defrule factor (or number group))

(defrule group (and "(" spaces expression ")" spaces)
  (:function third))

(defrule term (and factor (* (and multiply-or-divide factor)))
  (:destructure (first-value others)
    (build-form first-value others)))

(defrule expression (and term (* (and add-or-subtract term)))
  (:destructure (first-value others)
    (build-form first-value others)))

(parse 'expression "2 + 3 * 4")

(parse 'expression "(2 + 3) * 4")

(parse 'expression "10 - 2 - 3")

(eval (parse 'expression "((1 + 2) * (3 + 4)) / 2"))

(defun calculate (text)
  (handler-case (eval (parse 'expression text))
    (esrap-parse-error (condition)
      (format nil "I got lost at character ~D."
              (1+ (esrap-error-position condition))))
    (division-by-zero () "I can't divide by zero.")))

(calculate "2 * (3 + 4)")

(calculate "2 * (3 + )")

(calculate "2 / (3 - 3)")

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "esrap" :silent t)
("esrap")

* (defpackage :calculator
    (:use :cl :esrap))
#<PACKAGE "CALCULATOR">

* (in-package :calculator)
#<PACKAGE "CALCULATOR">

* (defrule spaces (* " ")
    (:constant nil))
SPACES

* (defrule number (and (+ (character-ranges (#\0 #\9))) spaces)
    (:function first)
    (:text t)
    (:function parse-integer))
NUMBER

* (defrule add-or-subtract (and (or "+" "-") spaces)
    (:function first))
ADD-OR-SUBTRACT

* (defrule multiply-or-divide (and (or "*" "/") spaces)
    (:function first))
MULTIPLY-OR-DIVIDE

* (defun build-form (first-value others)
    (reduce (lambda (form other)
              (destructuring-bind (operator value) other
                (list (find-symbol operator :cl) form value)))
            others
            :initial-value first-value))
BUILD-FORM

* (defrule factor (or number group))
FACTOR

* (defrule group (and "(" spaces expression ")" spaces)
    (:function third))
GROUP

* (defrule term (and factor (* (and multiply-or-divide factor)))
    (:destructure (first-value others)
      (build-form first-value others)))
TERM

* (defrule expression (and term (* (and add-or-subtract term)))
    (:destructure (first-value others)
      (build-form first-value others)))
EXPRESSION

* (parse 'expression "2 + 3 * 4")
(+ 2 (* 3 4))
NIL
T

* (parse 'expression "(2 + 3) * 4")
(* (+ 2 3) 4)
NIL
T

* (parse 'expression "10 - 2 - 3")
(- (- 10 2) 3)
NIL
T

* (eval (parse 'expression "((1 + 2) * (3 + 4)) / 2"))
21/2

* (defun calculate (text)
    (handler-case (eval (parse 'expression text))
      (esrap-parse-error (condition)
        (format nil "I got lost at character ~D."
                (1+ (esrap-error-position condition))))
      (division-by-zero () "I can't divide by zero.")))
CALCULATE

* (calculate "2 * (3 + 4)")
14

* (calculate "2 * (3 + )")
"I got lost at character 8."

* (calculate "2 / (3 - 3)")
"I can't divide by zero."

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

Read the rules from the bottom up.  An `expression` is some `term`s, added or subtracted.  A `term` is some `factor`s, multiplied or divided.  And a `factor` is either a number, or a `group`, which is a whole `expression` in parentheses.  That's the circle, and it's what lets the parentheses go as deep as you like.  It's mutual recursion, as in Exercise 1.11.7, with rules for functions.

The rules also explain why `*` comes before `+`.  By the time an `expression` gets to add anything, each of its `term`s has already been multiplied out.  `build-form` goes from left to right, so `10 - 2 - 3` means `(10 - 2) - 3`, as it should.

Look at what comes out: `(+ 2 (* 3 4))`.  The parser's result is a Lisp form.  You didn't have to write a calculator at all, because `eval` has been one all along.  This is why Lispers are so fond of parsers.  In most languages, once you've parsed something, your work is only beginning, but here, your code and your data are the same thing, and you can hand the one straight to the other.

`calculate` uses what you learned in Chapter 1.19.  It handles the two problems that it expects, each by its own name, and `esrap-error-position` lets it say where the text went wrong.  Character 8 is the `+` with nothing after it: `esrap` had understood everything before that, and couldn't make sense of the rest.  It's also safe to use `eval` here, though it often isn't: whatever the user types, the only forms that can come out of this grammar are made of numbers and four operators.

You've now written a small language, with a grammar of its own, that compiles to Lisp.  Hold on to that thought until Chapter 1.29, which is all about domain-specific languages.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-16-grammar-values/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-18-own-matcher/">Next &raquo;</a><li>
</ul>
