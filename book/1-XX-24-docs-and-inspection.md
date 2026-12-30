<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.24 has been written as one file per exercise, starting at <code>1-24-00-documentation-introspection.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Documentation and Introspection</li>
</ol>

## Chapter 1.24

# Documentation and Introspection

> "This non-system holds together by having no togetherness, no uniformity, never seeking perfection, no Utopias---just answers good enough to get by, with lots of looseness and room for many ways and attitudes."
> <footer>Robert A. Heinlein, <em>Glory Road</em></footer>

<!-- Outline revised on 2026-12-23.  This epigraph is from Glory Road, which Chapter 1.20 quotes already.  Starman Jones is proposed in its place, for its astrogation manuals; the author chooses the quotation, from the book. -->

When you explore a new library, its documentation is the first thing you look for, and often the last thing its author thought about.  Whether a project succeeds or fails can rest squarely on how well it has been documented.  And if you write a library that has no competition, people will use it even without documentation, and then they'll ask you.  How much time and effort can you save by providing clear documentation, examples and tutorials up-front?

The same goes for commenting your source code.  Sometimes you might think your code is perfectly self-explanatory, but then six months down the road---or even the next day!---you come back to it, and have no idea what you were thinking when you wrote a critical function.  Imagine how a newcomer to your source code might feel!

Another problem can be the opaqueness of objects.  In any serious project, you have all these complex, structured objects running in your program---they could be from any number of libraries, each of which could be using very different conventions.  If only there was some way to see inside these black boxes!

Oh right, this is Lisp.  You can get into the REPL of any running Lisp application, and inspect nearly *everything*.  Better still, you don't have to do it by hand.  Functions, packages, types and documentation are all part of the running program, so your code can ask about them, too.  When a program examines itself, it's called *introspection*, and it's one of the things that Lisp does best.

We'll start with the words that you write for other people, and then look inside a running Lisp, first by hand, and then from code.  Then we'll put the two together: you'll write a test that fails when a function has no documentation, and a program that writes a manual for your library.  In Chapter 2.23, you'll take the next step, to *reflection*, where a program doesn't only look at itself, but changes itself as well.

This chapter will contain exercises on:

* Comments That Help
* Docstrings That Help
* Documenting Everything Else
* APROPOS: Finding Things by Name
* DESCRIBE, Revisited
* INSPECT, Revisited
* Asking a Function about Itself
* Asking an Object What It Is
* Asking a Package What It Holds
* Asking Lisp about Itself
* Unreadable Objects
* Modifying the Lisp Printer
* Printing for the Reader
* Finding What Isn't Documented
* Writing a README
* A Manual from Your Docstrings

Extra Credit exercises on:

* Documentation Libraries
* Documentation and Introspection in Emacs+SLIME

## Exercise 1.24.1

**Comments That Help**

What a comment is for: why the code does what it does, not what it does.  Comments that have fallen out of date, and code that needs no comment once its names are better.  Two more ways to hide text from the reader: `#|...|#` and `#+(or)`.  Builds on the Style Guide in Exercise 1.1.7.

## Exercise 1.24.2

**Docstrings That Help**

What a caller needs to know: the arguments, the value, the conditions it may signal (Chapter 1.19), and any side effects.  The same function with a useless docstring and a useful one.  How to lay out a longer docstring.  Picks up from Exercise 1.11.1.

## Exercise 1.24.3

**Documenting Everything Else**

Docstrings for variables, constants, macros, packages, types and conditions, and reading each one with the right second argument to `documentation`.  Changing one with `(setf documentation)`.  The counterexample: the wrong kind returns `NIL`.

## Exercise 1.24.4

**APROPOS: Finding Things by Name**

`apropos` and `apropos-list`, with and without a package.  How to find a function when you only know what it might be called.

## Exercise 1.24.5

**DESCRIBE, Revisited**

`describe` on functions, macros, packages, conditions and numbers, after Exercise 1.8.2's variable.  Printing the description to a string.  What's in the Standard and what's up to the implementation.

## Exercise 1.24.6

**INSPECT, Revisited**

Walking through nested data: a hash table, a condition, and a function.  Using what you find when you leave the inspector.  Implementation-dependent, so the commands are SBCL's, as in Exercise 1.8.2.

## Exercise 1.24.7

**Asking a Function about Itself**

`fboundp`, `macro-function`, `special-operator-p`, `compiled-function-p` and `function-lambda-expression`, and which of their answers you can rely on.

## Exercise 1.24.8

**Asking an Object What It Is**

`type-of`, `class-of`, `typep` and `subtypep`.  Why `type-of` may answer more or less exactly than you expect, and why `typep` is the question to ask in code.  Picks up `typecase` from Exercise 1.13.15 and `subtypep` from Exercise 1.19.15.  Points ahead to 2.5 and 2.21, where classes get answers of their own.

## Exercise 1.24.9

**Asking a Package What It Holds**

`do-symbols`, `do-external-symbols`, `find-all-symbols`, `list-all-packages` and `package-used-by-list`.  Writing a function that sorts a package's exported names into functions, macros and variables, using the last two exercises.  Picks up from Chapter 1.12.

## Exercise 1.24.10

**Asking Lisp about Itself**

`*features*` and `#+`, `lisp-implementation-type`, `lisp-implementation-version`, `machine-type`, `software-type` and `room`.  Code that has to know where it's running, and how to keep it to a minimum.

## Exercise 1.24.11

**Unreadable Objects**

Why `#<` can't be read back, and what the reader does when it meets one.  Which objects can make the round trip through the printer and the reader, and which can't.  Exercise 1.18.9 covers how these objects look, so this one is about reading them.

## Exercise 1.24.12

**Modifying the Lisp Printer**

Binding `*print-length*`, `*print-level*`, `*print-case*`, `*print-base*` and `*print-radix*` around a form, to look at big or deeply nested data.  `*print-circle*` is recalled from Exercise 1.4.17.

## Exercise 1.24.13

**Printing for the Reader**

Saving data to a file and reading it back safely: `with-standard-io-syntax`, `*print-readably*`, and `*read-eval*` from Exercise 1.3.2.  The counterexample: `print-not-readable`.

## Exercise 1.24.14

**Finding What Isn't Documented**

Writing `undocumented`, which uses introspection to list the exported names of a package that have no docstring, and a FiveAM test (Chapter 1.20) that fails until there are none.

## Exercise 1.24.15

**Writing a README**

What a newcomer needs, in the order they need it: what the library is for, how to install it, a first example that really runs, and where to go next.  Tutorial, guide or reference, and which one a docstring is.

## Exercise 1.24.16

**A Manual from Your Docstrings**

Writing a small program that turns a package's exported names, lambda lists and docstrings into a Markdown reference page, so that the manual can't drift away from the code.  The Standard has no function that returns a lambda list, so this uses the `trivial-arguments` library.

## Extra Credit Exercise 1.24.17

**Documentation Libraries**

The same job done by a library: MGL-PAX, with transcripts that it checks against the code, and a comparison with Staple and Declt.

## Extra Credit Exercise 1.24.18

**Documentation and Introspection in Emacs+SLIME**

`slime-describe-symbol`, `slime-apropos`, `slime-documentation-lookup` for the HyperSpec, and the SLIME Inspector.  Builds on Extra Credit Exercises 1.1.10 and 1.20.20.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-19-lispworks-delivery/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-25-binary-octets-bits/">Next &raquo;</a><li>
</ul>
