<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-06):</strong> Chapter 1.11 has been written as one file per exercise, starting at <code>1-11-00-functions.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Functions and Macros</li>
</ol>

## Chapter 1.11

# Functions and Macros

> "The greatest productive force is human selfishness."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-06): this epigraph's wording and its attribution to Time Enough for Love have not been checked against the book. -->

At the end of the day, most of the Lisp code you write will probably be Function or Macro definitions; after all, not only will they finally enable you to start doing some interesting programming, they are---arguably---the core of Lambda Calculus, Functional Programming, and the Lisp-family of programming languages.  Even if you choose to favor Object-Oriented Programming as your go-to paradigm, you'll be using what you've learned here in this chapter.

You've already seen some functions and macros in action; other than the low-level *special forms*, most of the Lisp language as defined in the ANSI Standard is actually implemented in Common Lisp as functions in the `COMMON-LISP` package---in other words, Common Lisp is primarily a self-defined language, built on top of a small set of primitives.  When working at the REPL, these functions are all imported for you into your own personal namespace, `CL-USER`.  But some of the Common Lisp language is also implemented as Macros---remember `with-open-file`?  That is a common use of Macros as used in the Common Lisp language itself, `with-...` forms.  But also, every definition form, even `defun` and `defmacro`, are *also* macros themselves.

You can think of Functions as lexically closed blocks of code.  You write functions to extend the vocabulary of Lisp.

Macros are, at least on the surface, very similar to functions; however, they also allow the programmer to use *backquote syntax*, a highly expressive notation for marking-up code transformation.  Due to the expressive power of macros in Common Lisp, you can say that Lisp macros not only allow you to extend the vocabulary, but also modify the syntax of Lisp to your heart's desire.  Macros are often used to reduce repetitive, predictable code to a single line; combine related functionality into a simple call that expands into Lisp procedurally based on input; and for writing Domain-Specific Languages, a topic we will cover exclusively in Chapter 1.29.

For now, we will focus on defining global and local functions, writing recursive functions and tail calls, building functions out of other functions with combinators---including the famous Y combinator---and writing your first macros to keep your code tidy and expressive.

This chapter will contain exercises on:

* DEFUN: Function Definitions
* BLOCK and RETURN-FROM
* FLET: Local Functions
* LABELS: Local Recursive Functions
* Recursive Functions
* Recursion on Trees
* Mutual Recursion
* Tail Calls
* Combinators
* The SKI Combinators
* The Y Combinator: Recursive Anonymous Functions
* More Y Combinator
* Defining Macros
* Macro Expansion
* Backquote Syntax
* Unquoting
* Splicing
* Variable Capture and GENSYM
* Symbol Macros
* Macros and Combinators

## Exercise 1.11.1

**DEFUN: Function Definitions**

```lisp

```

## Exercise 1.11.2

**BLOCK and RETURN-FROM**

```lisp

```

## Exercise 1.11.3

**FLET: Local Functions**

```lisp

```

## Exercise 1.11.4

**LABELS: Local Recursive Functions**

```lisp

```

## Exercise 1.11.5

**Recursive Functions**

```lisp

```

## Exercise 1.11.6

**Recursion on Trees**

```lisp

```

## Exercise 1.11.7

**Mutual Recursion**

```lisp

```

## Exercise 1.11.8

**Tail Calls**

```lisp

```

## Exercise 1.11.9

**Combinators**

```lisp

```

## Exercise 1.11.10

**The SKI Combinators**

```lisp

```

## Exercise 1.11.11

**The Y Combinator: Recursive Anonymous Functions**

```lisp

```

## Exercise 1.11.12

**More Y Combinator**

```lisp

```

## Exercise 1.11.13

**Defining Macros**

```lisp

```

## Exercise 1.11.14

**Macro Expansion**

```lisp

```

## Exercise 1.11.15

**Backquote Syntax**

```lisp

```

## Exercise 1.11.16

**Unquoting**

```lisp

```

## Exercise 1.11.17

**Splicing**

```lisp

```

## Exercise 1.11.18

**Variable Capture and GENSYM**

```lisp

```

## Exercise 1.11.19

**Symbol Macros**

```lisp

```

## Exercise 1.11.20

**Macros and Combinators**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-10-14-y-combinator/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-15-text-adventure/">Next &raquo;</a><li>
</ul>
