<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Closures</li>
</ol>

## Chapter 1.10

# Closures

<!-- To be verified by the author (2026-12-30): the names and things taken from Beyond This Horizon, written from memory: Hamilton Felix, Phyllis, Mordan, the Monroe-Alpha family, the Survivors Club, the planning of families, and pistols carried in a polite, armed society. -->

> TODO(epigraph): <em>Beyond This Horizon</em>, Ch. 15, p. 146, "You're mistaken, son. To believe".
> <footer>Robert A. Heinlein, <em>Beyond This Horizon</em></footer>

One of the neater features of Lisp that result from lexical scope is the *closure*.  You may well have met closures before, since many other languages have borrowed them, but they have always felt most at home in Lisp.  A closure is a function together with the lexical bindings of its *free variables*---the variables it uses but doesn't bind itself---captured at the moment the function is created.  For now, you can think of closures as a means to preserve state in functional programming.

The idea is older than Common Lisp.  The word *closure* comes from Peter Landin's SECD machine of 1964, which evaluated expressions in the lambda calculus mechanically, and Scheme, in 1975, was the first Lisp built around lexical closures.  Common Lisp has had them since its first published description, *Common Lisp the Language*, in 1984, and nowadays nearly every Lisp has them---as do Erlang, Haskell and ML, and most of the mainstream languages, which have adopted them one after another---although the S-Expression syntax of Lisp-family languages makes closures far more natural to express than the syntaxes of other languages.

In this chapter we will build on the first-class functions you met in Chapter 1.9, take a closer look at lexical environments and `let*`, and walk through a number of interesting examples of closures to make sure you have a good understanding of their use and potential: closures that keep state, closures that share it, the traps waiting for the unwary, and closures that stand in for objects.  You'll also get a sneak peek at `defun`, giving you more confidence in the material before you tackle the next chapter!

This chapter contains:

* [Lexical Environments](/book/1-10-01-lexical-environments/)
* [LET*: Sequential Binding](/book/1-10-02-let-star/)
* [Pure Functions](/book/1-10-03-pure-functions/)
* [Functions as Values, Revisited](/book/1-10-04-functions-as-values/)
* [Higher-Order Functions](/book/1-10-05-higher-order-functions/)
* [Your First Closure](/book/1-10-06-first-closure/)
* [Closures Sharing State](/book/1-10-07-sharing-state/)
* [Closures Capture Bindings, Not Values](/book/1-10-08-bindings-not-values/)
* [Closures and Special Variables](/book/1-10-09-special-variables/)
* [DEFUN and Closures](/book/1-10-10-defun-closures/)
* [Closures and Objects](/book/1-10-11-closures-objects/)
* [Partial Application](/book/1-10-12-partial-application/)
* [Continuation-Passing Style](/book/1-10-13-continuation-passing-style/)
* Extra Credit: [The Y Combinator](/book/1-10-14-y-combinator/)

<ul class="pager">
  <li class="previous"><a href="/book/1-09-16-funcallable-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-01-lexical-environments/">Next &raquo;</a><li>
</ul>
