<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-06):</strong> Chapter 1.8 has been written as one file per exercise, starting at <code>1-08-00-variables.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Variables, Parameters, and Constants</li>
</ol>

## Chapter 1.8

# Variables, Parameters, and Constants

> "In a dilemma, it is helpful to change any variable, then reexamine the problem."
> <footer>Robert A. Heinlein, <em>Have Space Suit&mdash;Will Travel</em></footer>

By this point, you've been binding and assigning variables for quite a while---`defparameter` and `let` have turned up in nearly every chapter since Chapter 1.1---without looking too closely at what they actually do.  Whenever you want to use or re-use data---say, a string, number, list, or whatever else your program might need to pass around---you *bind* a symbol and *assign* a value to it.  Now it's time to find out exactly what that means.

In keeping with the idea that "Lisp is different," variables are very different in Lisp from other programming languages.  Some Lispers like to compare them to pointers in C and C++, but I have found that such a comparison overcomplicates a much simpler system.  Once you know that the variable's *symbol* is not the variable itself, it is easy to see that a variable simply *refers* to an object---and that two variables can refer to the same object---without worrying about memory addresses, pointer arithmetic, or any of the other complications that come with pointers in C or C++.

You may have also heard that Common Lisp is a "Lisp-2": it keeps separate namespaces for variables and functions, so you can have both a function and a variable with the same name in the same scope, and the position of the symbol in a form tells Lisp which one you mean.  Emacs Lisp is a Lisp-2 as well, while Scheme, Racket, and Clojure are each a "Lisp-1," with a single namespace for both.  Common Lisp also gives you both lexical and dynamic scope---a neat feature that we will cover in this chapter's exercises as well as extend upon in the chapters on Lambda Lists and Closures.  Not every Lisp has always had both: Emacs Lisp, for example, used dynamic binding alone for most of its history.

This chapter will contain exercises on:

* Symbols and Variables
* Inspecting Objects
* Binding and Assignment
* Variable and Function Namespaces
* (Global) Special Variables: DEFVAR and DEFPARAMETER
* (Local) Lexical Variables: LET
* Function Parameters as Variables
* Rebinding Special Variables
* Assignment with SETQ, SETF, INCF, and DECF
* Constants

## Exercise 1.8.1

**Symbols and Variables**

```lisp

```

## Exercise 1.8.2

**Inspecting Objects: DESCRIBE and INSPECT**

```lisp

```

## Exercise 1.8.3

**Binding and Assignment**

```lisp

```

## Exercise 1.8.4

**Variable and Function Namespaces**

```lisp

```

## Exercise 1.8.5

**DEFVAR: Global Special Variables**

```lisp

```

## Exercise 1.8.6

**DEFPARAMETER: Dynamic Binding Revisited**

```lisp

```

## Exercise 1.8.7

**LET: Lexical Binding of Variables**

```lisp

```

## Exercise 1.8.8

**Parameters Are Bindings**

```lisp

```

## Exercise 1.8.9

**Parameters Share Objects**

```lisp

```

## Exercise 1.8.10

**Rebinding Special Variables**

```lisp

```

## Exercise 1.8.11

**Special Variables as Parameters**

```lisp

```

## Exercise 1.8.12

**SETQ vs SETF**

```lisp

```

## Exercise 1.8.13

**INCF and DECF**

```lisp

```

## Exercise 1.8.14

**DEFCONSTANT**

```lisp

```

## Exercise 1.8.15

**Constants Can't Be Parameters**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-07-13-octet-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-09-lambda-lists/">Next &raquo;</a><li>
</ul>
