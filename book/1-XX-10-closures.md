<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-06):</strong> Chapter 1.10 has been written as one file per exercise, starting at <code>1-10-00-closures.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: Closures</li>
</ol>

## Chapter 1.10 --- Extra Credit

# Closures

> "Everything is theoretically impossible, until it is done."
> <footer>Robert A. Heinlein, <em>The Rolling Stones</em></footer>

One of the neater features of Lisp that result from lexical scope is the *closure*.  You may well have met closures before, since many other languages have borrowed them, but they have always felt most at home in Lisp.  A closure is a function together with the lexical bindings of its *free variables*---the variables it uses but doesn't bind itself---captured at the moment the function is created.  For now, you can think of closures as a means to preserve state in functional programming.

The idea is older than Common Lisp.  The word *closure* comes from Peter Landin's SECD machine of 1964, which evaluated expressions in the lambda calculus mechanically, and Scheme, in 1975, was the first Lisp built around lexical closures.  Common Lisp has had them since its first published description, *Common Lisp the Language*, in 1984, and nowadays nearly every Lisp has them---as do Erlang, Haskell and ML, and most of the mainstream languages, which have adopted them one after another---although the S-Expression syntax of Lisp-family languages makes closures far more natural to express than the syntaxes of other languages.

In this chapter we will build on the first-class functions you met in Chapter 1.9, take a closer look at lexical environments and `let*`, and walk through a number of interesting examples of closures to make sure you have a good understanding of their use and potential: closures that keep state, closures that share it, the traps waiting for the unwary, and closures that stand in for objects.  You'll also get a sneak peek at `defun`, giving you more confidence in the material before you tackle the next chapter!

This chapter will contain exercises on:

* Lexical Environments
* LET\*: Sequential Binding
* Pure Functions
* Functions as Values, Revisited
* Higher-Order Functions
* Your First Closure
* Closures Sharing State
* Closures Capture Bindings, Not Values
* Closures and Special Variables
* DEFUN and Closures
* Closures and Objects
* Partial Application
* Extra Credit: Continuation-Passing Style
* Extra Credit: The Y Combinator

## Exercise 1.10.1

**Lexical Environments**

```lisp

```

## Exercise 1.10.2

**LET\*: Sequential Binding**

```lisp

```

## Exercise 1.10.3

**Pure Functions**

```lisp

```

## Exercise 1.10.4

**Functions as Values, Revisited**

```lisp

```

## Exercise 1.10.5

**Higher-Order Functions**

```lisp

```

## Exercise 1.10.6

**Your First Closure**

```lisp

```

## Exercise 1.10.7

**Closures Sharing State**

```lisp

```

## Exercise 1.10.8

**Closures Capture Bindings, Not Values**

```lisp

```

## Exercise 1.10.9

**Closures and Special Variables**

```lisp

```

## Exercise 1.10.10

**DEFUN and Closures**

```lisp

```

## Exercise 1.10.11

**Closures and Objects**

```lisp

```

## Exercise 1.10.12

**Partial Application**

```lisp

```

## Extra Credit Exercise 1.10.13

**Continuation-Passing Style**

```lisp

```

## Extra Credit Exercise 1.10.14

**The Y Combinator**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-09-16-funcallable-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-11-functions/">Next &raquo;</a><li>
</ul>
