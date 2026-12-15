<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Revisiting Loops with Iterate</li>
</ol>

## Chapter 1.18

# Revisiting Loops with Iterate

> "People do what they want to, every time.  If it pains them to make a choice---if the choice looks like a 'sacrifice'---you can be sure that it is no nobler than the discomfort caused by greediness... the necessity of deciding between two things you want when you can't have both."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph's wording and punctuation (the em dashes and the unspaced ellipsis) have not been checked against the novel; nor have the example names taken from it: Mike, Jill, Ben, Jubal (and his surname, Harshaw), Anne, Duke, Miriam and Dorcas; the roles given them (Mike martian, Jill nurse, Ben reporter, Jubal lawyer, Anne witness, Duke engineer); the description of Anne, Miriam and Dorcas as Jubal's three secretaries (Exercise 1.18.22); Jill and Ben as Mike's water brothers and Duke as not yet one (Exercise 1.18.9); and the coined words grok and water brother. -->

In Chapter 1.17 you learned the `loop` macro, and you saw what Lispers like and dislike about it.  It covers almost every kind of iteration in a single form, but its clauses aren't Lisp forms: they're keywords strung together in a little language of their own, without parentheses to show where one clause ends and the next begins.  And you can't portably add clauses of your own to it.

Iterate is a library that answers both complaints.  Jonathan Amsterdam introduced it in a working paper from the MIT AI Lab called *Don't Loop, Iterate*, and it's still maintained today.  An Iterate form does most of what a `loop` does, and some things `loop` can't, but every clause in it is a parenthesized form that looks like a function call, and any other Lisp form can sit between the clauses with its usual meaning.  Iterate reads its whole body, expanding macros as it goes and finding clauses at any depth.  That's what makes it extensible: a new clause is just a macro, and you'll write clauses and drivers of your own before the end of this chapter.

Iterate isn't a replacement for everything you learned in Chapter 1.17.  It leaves some of `loop`'s features out on purpose---parallel stepping is the best-known one---and it moves some of your code around in ways you need to know about.  Some Lispers who learn Iterate go back to `loop`, and some never look back.  Either way, writing the same jobs both ways will teach you more about each of them, and at the end of the chapter you'll be able to choose for yourself.  In Chapter 2.11 you'll meet one more alternative, Series, which takes a different approach to the same problem.

This chapter contains:

* [Loading Iterate and Setting Up Your Package](/book/1-18-01-loading-iterate/)
* [Iterate and LOOP, Side by Side](/book/1-18-02-iterate-vs-loop/)
* [Numerical Drivers](/book/1-18-03-numerical-drivers/)
* [Sequence Drivers](/book/1-18-04-sequence-drivers/)
* [Generalized Drivers](/book/1-18-05-generalized-drivers/)
* [Drivers Stay Where You Put Them](/book/1-18-06-driver-placement/)
* [Generators](/book/1-18-07-generators/)
* [No Parallel Stepping: Using PREVIOUS](/book/1-18-08-previous/)
* [Variable Binding and Setting](/book/1-18-09-binding-setting/)
* [Destructuring](/book/1-18-10-destructuring/)
* [Accumulations](/book/1-18-11-accumulations/)
* [Reductions](/book/1-18-12-reductions/)
* [Multiple Accumulations](/book/1-18-13-multiple-accumulations/)
* [Finders](/book/1-18-14-finders/)
* [Aggregated Boolean Tests](/book/1-18-15-boolean-tests/)
* [Control Flow](/book/1-18-16-control-flow/)
* [Code Placement](/book/1-18-17-code-placement/)
* [Named Blocks and Nested Iterations](/book/1-18-18-named-blocks/)
* [Problems with Code Movement](/book/1-18-19-code-movement/)
* [Types and Declarations](/book/1-18-20-types-declarations/)
* [Writing Your Own Clauses](/book/1-18-21-own-clauses/)
* [Writing Your Own Drivers](/book/1-18-22-own-drivers/)
* [Iterate Style](/book/1-18-23-iterate-style/)
* Extra Credit: [What ITER Expands Into](/book/1-18-24-iter-expansion/)

<ul class="pager">
  <li class="previous"><a href="/book/1-17-24-alexandria-mapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-01-loading-iterate/">Next &raquo;</a><li>
</ul>
