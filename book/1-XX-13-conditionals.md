<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-11):</strong> Chapter 1.13 has been written as one file per exercise, starting at <code>1-13-00-conditionals.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Conditionals</li>
</ol>

## Chapter 1.13

# Conditionals

> "Man is not a rational animal, he is a rationalizing animal."
> <footer>Robert A. Heinlein, <em>Assignment in Eternity</em></footer>

<!-- To be verified by the author (2026-12-11): this epigraph's wording and its attribution to Assignment in Eternity (the novella "Gulf") have not been checked against the book. -->

There are a lot of times when you need to control if, when, or how a particular piece of code will be evaluated.  Your code could depend on some file existing on your computer before it can run; or it expects a very specific type of data to work right; or maybe it needs a very specific value, like the command parser of the text adventure you wrote in Chapter 1.15.  If you think about your expectations ahead of time, and write your code so it checks them, you can catch a lot of common bugs before they ever reach the people using your program.

*Conditionals* is a loose, unofficial name for a group of the control-flow operators in Common Lisp.  Each of them evaluates a test first, and lets the test decide which code gets evaluated next---and which code doesn't get evaluated at all.  It's a simple idea, but an awfully important one.

Before you can write good tests, you have to know what Lisp means by true and false.  There is exactly one false value in Common Lisp: `nil`, which is also the empty list, `()`.  Every other object---`t`, the number `0`, the empty string `""`, a symbol, a function---counts as true.  The Common Lisp standard calls a value used this way a *generalized boolean*.  So a test doesn't have to return `t` to succeed; it can return any useful object at all, and Lisp code takes advantage of that all the time.

The functions written specifically to answer yes-or-no questions are called *predicates*.  You've already met a few of them, and you already know the naming convention for them from the style guide in Chapter 1.1.  In this chapter you'll learn the most important ones---the four equality predicates, and the comparisons for numbers, characters, and strings---and how to write your own.

Then you'll learn the conditional forms themselves: `if`, `when`, `unless`, `cond`, and the `case` and `typecase` families, along with `and`, `or`, and `not`, which you've used before but which turn out to be control flow, too.  You've seen most of these in passing already; now you'll learn exactly what each one does, and when to choose one over another.

Common Lisp gives you plenty of conditionals out of the box, and where it doesn't, it's surprisingly easy to write the one you want with a macro, as you learned in Chapter 1.11.  The Extra Credit exercises do just that, and then look at the extra conditional forms in Alexandria, the utility library you can load with Quicklisp from Chapter 1.12.

This chapter will contain exercises on:

* Generalized Booleans
* Predicate Functions
* The Equality Predicates: EQ, EQL, EQUAL, and EQUALP
* Comparing Numbers, Characters, and Strings
* AND, OR, and NOT
* IF, WHEN, and UNLESS
* COND
* CASE, ECASE, and CCASE
* TYPECASE and ETYPECASE

Extra Credit exercises on:

* Writing Your Own Conditional Macros
* Additional Conditional Forms in Alexandria
* XOR
* SWITCH, ESWITCH, and CSWITCH
* Conditional Bindings with IF-LET and WHEN-LET
* DESTRUCTURING-CASE

## Exercise 1.13.1

**Generalized Booleans: T, NIL, and Everything Else**

## Exercise 1.13.2

**Predicate Functions**

## Exercise 1.13.3

**Equality Predicates: EQ**

## Exercise 1.13.4

**Equality Predicates: EQL**

## Exercise 1.13.5

**Equality Predicates: EQUAL**

## Exercise 1.13.6

**Equality Predicates: EQUALP**

## Exercise 1.13.7

**Choosing an Equality Predicate**

## Exercise 1.13.8

**Comparing Numbers**

## Exercise 1.13.9

**Comparing Characters and Strings**

## Exercise 1.13.10

**AND, OR, and NOT**

## Exercise 1.13.11

**IF**

## Exercise 1.13.12

**WHEN and UNLESS**

## Exercise 1.13.13

**COND**

## Exercise 1.13.14

**CASE, ECASE, and CCASE**

## Exercise 1.13.15

**TYPECASE and ETYPECASE**

## Extra Credit Exercise 1.13.16

**Writing Your Own Conditional Macros**

## Extra Credit Exercise 1.13.17

**Additional Conditional Forms in Alexandria**

## Extra Credit Exercise 1.13.18

**XOR**

## Extra Credit Exercise 1.13.19

**Switches: SWITCH, ESWITCH, and CSWITCH**

## Extra Credit Exercise 1.13.20

**Conditional Bindings: IF-LET and WHEN-LET**

## Extra Credit Exercise 1.13.21

**DESTRUCTURING-CASE**

<ul class="pager">
  <li class="previous"><a href="/book/1-22-18-clack/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-23-command-line-utility/">Next &raquo;</a><li>
</ul>
