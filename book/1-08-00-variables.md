<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Variables, Parameters, and Constants</li>
</ol>

## Chapter 1.8

# Variables, Parameters, and Constants

<!-- To be verified by the author (2026-12-06): this epigraph's wording and its attribution to Have Space Suit---Will Travel have not been checked against the book. -->

> TODO(epigraph): <em>Have Space Suit&mdash;Will Travel</em>, Ch. 5, "Daddy says that, in a dilemma".
> <footer>Robert A. Heinlein, <em>Have Space Suit&mdash;Will Travel</em></footer>

By this point, you've been binding and assigning variables for quite a while---`defparameter` and `let` have turned up in nearly every chapter since Chapter 1.1---without looking too closely at what they actually do.  Whenever you want to use or re-use data---say, a string, number, list, or whatever else your program might need to pass around---you *bind* a symbol and *assign* a value to it.  Now it's time to find out exactly what that means.

In keeping with the idea that "Lisp is different," variables are very different in Lisp from other programming languages.  Some Lispers like to compare them to pointers in C and C++, but I have found that such a comparison overcomplicates a much simpler system.  Once you know that the variable's *symbol* is not the variable itself, it is easy to see that a variable simply *refers* to an object---and that two variables can refer to the same object---without worrying about memory addresses, pointer arithmetic, or any of the other complications that come with pointers in C or C++.

You may have also heard that Common Lisp is a "Lisp-2": it keeps separate namespaces for variables and functions, so you can have both a function and a variable with the same name in the same scope, and the position of the symbol in a form tells Lisp which one you mean.  Emacs Lisp is a Lisp-2 as well, while Scheme, Racket, and Clojure are each a "Lisp-1," with a single namespace for both.  Common Lisp also gives you both lexical and dynamic scope---a neat feature that we will cover in this chapter's exercises as well as extend upon in the chapters on Lambda Lists and Closures.  Not every Lisp has always had both: Emacs Lisp, for example, used dynamic binding alone for most of its history.

This chapter contains:

* [Symbols and Variables](/book/1-08-01-symbols-variables/)
* [Inspecting Objects: DESCRIBE and INSPECT](/book/1-08-02-inspecting/)
* [Binding and Assignment](/book/1-08-03-binding-assignment/)
* [Variable and Function Namespaces](/book/1-08-04-namespaces/)
* [DEFVAR: Global Special Variables](/book/1-08-05-defvar/)
* [DEFPARAMETER: Dynamic Binding Revisited](/book/1-08-06-defparameter/)
* [LET: Lexical Binding of Variables](/book/1-08-07-let/)
* [Parameters Are Bindings](/book/1-08-08-parameters-bindings/)
* [Parameters Share Objects](/book/1-08-09-parameters-objects/)
* [Rebinding Special Variables](/book/1-08-10-rebinding-specials/)
* [Special Variables as Parameters](/book/1-08-11-special-parameters/)
* [SETQ vs SETF](/book/1-08-12-setq-setf/)
* [INCF and DECF](/book/1-08-13-incf-decf/)
* [DEFCONSTANT](/book/1-08-14-defconstant/)
* [Constants Can't Be Parameters](/book/1-08-15-constant-parameters/)
* Extra Credit: [Local Special Declarations](/book/1-08-16-local-special-declarations/)
* Extra Credit: [Parallel Assignment](/book/1-08-17-parallel-assignment/)

<ul class="pager">
  <li class="previous"><a href="/book/1-07-13-octet-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-01-symbols-variables/">Next &raquo;</a><li>
</ul>
