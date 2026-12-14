<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Lambda Lists</li>
</ol>

## Chapter 1.9

# Lambda Lists

<!-- To be verified by the author (2026-12-06): this epigraph is from a quotation site citing Farnham's Freehold, Chapter 15 (p. 221), and has not been checked against the book. -->

> "We are all free---to walk our appointed paths.  Just as a stone is free to fall when you toss it into the air."
> <footer>Robert A. Heinlein, <em>Farnham's Freehold</em></footer>

In the last chapter, you learned that a function's parameters are variables, bound afresh on every call.  Now it's time to look at the other half of that bargain: the *lambda list*, the list of parameters that says exactly what a function will accept---how many arguments, in what order, which ones are optional, which ones are named---and what it will do with them.

To see a lambda list on its own, without a name getting in the way, we'll start with *anonymous functions*.  The `lambda` form is as old as Lisp itself; John McCarthy borrowed the notation from Alonzo Church's lambda calculus: a function with no name, just a lambda list and a body.  From there, you'll learn what it means to be callable in Common Lisp---what `funcall` and `apply` will accept, and why `#'car` and `'car` aren't quite the same thing---and then every keyword a lambda list can hold, and the rules for combining them.

Lambda lists turn up everywhere in Common Lisp: in `defun` and `defmacro`, in the methods of the Common Lisp Object System, and in `destructuring-bind`.  Learn them well here, and you'll recognize them every time you meet them.

This chapter contains:

* [LAMBDA: Anonymous Functions](/book/1-09-01-lambda/)
* [Lambda Expressions in the Operator Position](/book/1-09-02-lambda-forms/)
* [FUNCTION and #'](/book/1-09-03-function/)
* [Function Designators](/book/1-09-04-function-designators/)
* [FUNCALL](/book/1-09-05-funcall/)
* [APPLY](/book/1-09-06-apply/)
* [Required Parameters](/book/1-09-07-required-parameters/)
* [Optional Parameters: &OPTIONAL](/book/1-09-08-optional-parameters/)
* [Default Values and Supplied-P Parameters](/book/1-09-09-default-values/)
* [Rest Parameters: &REST](/book/1-09-10-rest-parameters/)
* [Keyword Parameters: &KEY](/book/1-09-11-keyword-parameters/)
* [More Keywords: Names and Other Keys](/book/1-09-12-more-keywords/)
* [Auxiliary Variables: &AUX](/book/1-09-13-aux-variables/)
* [Combining Lambda-List Keywords](/book/1-09-14-combining-keywords/)
* [Lambda Lists Everywhere](/book/1-09-15-lambda-lists-everywhere/)
* Extra Credit: [Funcallable Objects](/book/1-09-16-funcallable-objects/)

<ul class="pager">
  <li class="previous"><a href="/book/1-08-17-parallel-assignment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-01-lambda/">Next &raquo;</a><li>
</ul>
