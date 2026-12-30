<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Functions and Macros</li>
</ol>

## Chapter 1.11

# Functions and Macros

> TODO(epigraph): <em>The Number of the Beast</em>, Ch. XVII, "'Magic,' I stated".
> <footer>Robert A. Heinlein, <em>The Number of the Beast</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from The Number of the Beast, written from memory: Jacob (Jake) Burroughs, his daughter Deety, Hilda, Zebadiah (Zeb) Carter, their car Gay Deceiver, and the travellers' visit to Barsoom; and that Zeb and Deety take turns telling the story (Exercise 1.11.7). -->

At the end of the day, most of the Lisp code you write will probably be Function or Macro definitions; after all, not only will they finally enable you to start doing some interesting programming, they are---arguably---the core of Lambda Calculus, Functional Programming, and the Lisp-family of programming languages.  Even if you choose to favour Object-Oriented Programming as your go-to paradigm, you'll be using what you've learned here in this chapter.

You've already seen some functions and macros in action; other than the low-level *special forms*, most of the Lisp language as defined in the ANSI Standard is actually implemented in Common Lisp as functions in the `COMMON-LISP` package---in other words, Common Lisp is primarily a self-defined language, built on top of a small set of primitives.  When working at the REPL, these functions are all available to you in your own personal namespace, `CL-USER`, which uses the `COMMON-LISP` package, as you'll see in Chapter 1.12.  But some of the Common Lisp language is also implemented as Macros---remember `with-open-file`?  That is a common use of Macros as used in the Common Lisp language itself, `with-...` forms.  But also, every standard definition form, even `defun` and `defmacro`, is *also* a macro itself.

You can think of Functions as lexically closed blocks of code.  You write functions to extend the vocabulary of Lisp.

Macros are, at least on the surface, very similar to functions; however, a function computes a value, while a macro computes *code*, which is then evaluated in its place.  Macros are usually written with *backquote syntax*, a highly expressive notation for marking-up code transformation.  Due to the expressive power of macros in Common Lisp, you can say that Lisp macros not only allow you to extend the vocabulary, but also modify the syntax of Lisp to your heart's desire.  Macros are often used to reduce repetitive, predictable code to a single line; combine related functionality into a simple call that expands into Lisp procedurally based on input; and for writing Domain-Specific Languages, a topic we will cover exclusively in Chapter 1.29.

For now, we will focus on defining global and local functions, writing recursive functions and tail calls, building functions out of other functions with combinators---including the famous Y combinator---and writing your first macros to keep your code tidy and expressive.

This chapter contains:

* [DEFUN: Function Definitions](/book/1-11-01-defun/)
* [BLOCK and RETURN-FROM](/book/1-11-02-block/)
* [FLET: Local Functions](/book/1-11-03-flet/)
* [LABELS: Local Recursive Functions](/book/1-11-04-labels/)
* [Recursive Functions](/book/1-11-05-recursion/)
* [Recursion on Trees](/book/1-11-06-tree-recursion/)
* [Mutual Recursion](/book/1-11-07-mutual-recursion/)
* [Tail Calls](/book/1-11-08-tail-calls/)
* [Combinators](/book/1-11-09-combinators/)
* [The SKI Combinators](/book/1-11-10-ski-combinators/)
* [The Y Combinator: Recursive Anonymous Functions](/book/1-11-11-y-combinator/)
* [More Y Combinator](/book/1-11-12-more-y-combinator/)
* [Defining Macros](/book/1-11-13-defining-macros/)
* [Macro Expansion](/book/1-11-14-macro-expansion/)
* [Backquote Syntax](/book/1-11-15-backquote/)
* [Unquoting](/book/1-11-16-unquoting/)
* [Splicing](/book/1-11-17-splicing/)
* [Variable Capture and GENSYM](/book/1-11-18-variable-capture/)
* [Symbol Macros](/book/1-11-19-symbol-macros/)
* [Macros and Combinators](/book/1-11-20-macros-combinators/)

<ul class="pager">
  <li class="previous"><a href="/book/1-10-14-y-combinator/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-01-defun/">Next &raquo;</a><li>
</ul>
