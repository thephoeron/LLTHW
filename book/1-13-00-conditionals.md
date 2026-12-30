<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Conditionals</li>
</ol>

## Chapter 1.13

# Conditionals

> TODO(epigraph): <em>Assignment in Eternity</em>, "Man is not a rational animal".
> <footer>Robert A. Heinlein, <em>Assignment in Eternity</em></footer>

<!-- To be verified by the author (2026-12-11): this epigraph's wording and its attribution to Assignment in Eternity (the novella "Gulf") have not been checked against the book; nor have the example names taken from it: Joe Greene, code-named Gilead, Gail and Kettle Belly Baldwin from "Gulf", Speedtalk and the New Men, and Jerry from "Jerry Was a Man". -->

There are a lot of times when you need to control if, when, or how a particular piece of code will be evaluated.  Your code could depend on some file existing on your computer before it can run; or it expects a very specific type of data to work right; or maybe it needs a very specific value, like the whole number your prompt insisted on in Exercise 1.3.15.  If you think about your expectations ahead of time, and write your code so it checks them, you can catch a lot of common bugs before they ever reach the people using your program.

*Conditionals* is a loose, unofficial name for a group of the control-flow operators in Common Lisp.  Each of them evaluates a test first, and lets the test decide which code gets evaluated next---and which code doesn't get evaluated at all.  It's a simple idea, but an awfully important one.

Before you can write good tests, you have to know what Lisp means by true and false.  There is exactly one false value in Common Lisp: `nil`, which is also the empty list, `()`.  Every other object---`t`, the number `0`, the empty string `""`, a symbol, a function---counts as true.  The Common Lisp standard calls a value used this way a *generalized boolean*.  So a test doesn't have to return `t` to succeed; it can return any useful object at all, and Lisp code takes advantage of that all the time.

The functions written specifically to answer yes-or-no questions are called *predicates*.  You've already met a few of them, and you already know the naming convention for them from the style guide in Chapter 1.1.  In this chapter you'll learn the most important ones---the four equality predicates, and the comparisons for numbers, characters, and strings---and how to write your own.

Then you'll learn the conditional forms themselves: `if`, `when`, `unless`, `cond`, and the `case` and `typecase` families, along with `and`, `or`, and `not`, which you've used before but which turn out to be control flow, too.  You've seen most of these in passing already; now you'll learn exactly what each one does, and when to choose one over another.

Common Lisp gives you plenty of conditionals out of the box, and where it doesn't, it's surprisingly easy to write the one you want with a macro, as you learned in Chapter 1.11.  The Extra Credit exercises do just that, and then look at the extra conditional forms in Alexandria, the utility library you can load with Quicklisp from Chapter 1.12.

This chapter contains:

* [Generalized Booleans: T, NIL, and Everything Else](/book/1-13-01-generalized-booleans/)
* [Predicate Functions](/book/1-13-02-predicates/)
* [Equality Predicates: EQ](/book/1-13-03-eq/)
* [Equality Predicates: EQL](/book/1-13-04-eql/)
* [Equality Predicates: EQUAL](/book/1-13-05-equal/)
* [Equality Predicates: EQUALP](/book/1-13-06-equalp/)
* [Choosing an Equality Predicate](/book/1-13-07-choosing-equality/)
* [Comparing Numbers](/book/1-13-08-comparing-numbers/)
* [Comparing Characters and Strings](/book/1-13-09-comparing-characters-strings/)
* [AND, OR, and NOT](/book/1-13-10-and-or-not/)
* [IF](/book/1-13-11-if/)
* [WHEN and UNLESS](/book/1-13-12-when-unless/)
* [COND](/book/1-13-13-cond/)
* [CASE, ECASE, and CCASE](/book/1-13-14-case/)
* [TYPECASE and ETYPECASE](/book/1-13-15-typecase/)
* Extra Credit: [Writing Your Own Conditional Macros](/book/1-13-16-conditional-macros/)
* Extra Credit: [Additional Conditional Forms in Alexandria](/book/1-13-17-alexandria/)
* Extra Credit: [XOR](/book/1-13-18-xor/)
* Extra Credit: [Switches: SWITCH, ESWITCH, and CSWITCH](/book/1-13-19-switch/)
* Extra Credit: [Conditional Bindings: IF-LET and WHEN-LET](/book/1-13-20-if-let/)
* Extra Credit: [DESTRUCTURING-CASE](/book/1-13-21-destructuring-case/)

<ul class="pager">
  <li class="previous"><a href="/book/1-12-17-quicklisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-01-generalized-booleans/">Next &raquo;</a><li>
</ul>
