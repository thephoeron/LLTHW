<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Revisiting Loops with Iterate</li>
</ol>

## Chapter 1.17

# Revisiting Loops with Iterate

> TODO(epigraph): <em>Glory Road</em>, Ch. 22, "I explained the improvement".
> <footer>Robert A. Heinlein, <em>Glory Road</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from Glory Road, written from memory: Oscar (and his surname, Gordon), Star, Rufo, Jocko, Muri, Letva and Igli; the roles given them (Oscar hero, Star empress, Rufo squire, Jocko host, Muri daughter, Igli golem); Star and Rufo as Oscar's companions and Igli as not one of them (Exercise 1.17.9); and Nevia, the world where the quest begins (Exercises 1.17.3, 1.17.4 and 1.17.22). -->

In Chapter 1.16 you learned the `loop` macro, and you saw what Lispers like and dislike about it.  It covers almost every kind of iteration in a single form, but its clauses aren't Lisp forms: they're keywords strung together in a little language of their own, without parentheses to show where one clause ends and the next begins.  And you can't portably add clauses of your own to it.

Iterate is a library that answers both complaints.  Jonathan Amsterdam introduced it in a working paper from the MIT AI Lab called *Don't Loop, Iterate*, and it's still maintained today.  An Iterate form does most of what a `loop` does, and some things `loop` can't, but every clause in it is a parenthesized form that looks like a function call, and any other Lisp form can sit between the clauses with its usual meaning.  Iterate reads its whole body, expanding macros as it goes and finding clauses at any depth.  That's what makes it extensible: a new clause is just a macro, and you'll write clauses and drivers of your own before the end of this chapter.

Iterate isn't a replacement for everything you learned in Chapter 1.16.  It leaves some of `loop`'s features out on purpose---parallel stepping is the best-known one---and it moves some of your code around in ways you need to know about.  Some Lispers who learn Iterate go back to `loop`, and some never look back.  Either way, writing the same jobs both ways will teach you more about each of them, and at the end of the chapter you'll be able to choose for yourself.  In Chapter 2.8 you'll meet one more alternative, Series, which takes a different approach to the same problem.

This chapter contains:

* [Loading Iterate and Setting Up Your Package](/book/1-17-01-loading-iterate/)
* [Iterate and LOOP, Side by Side](/book/1-17-02-iterate-vs-loop/)
* [Numerical Drivers](/book/1-17-03-numerical-drivers/)
* [Sequence Drivers](/book/1-17-04-sequence-drivers/)
* [Generalized Drivers](/book/1-17-05-generalized-drivers/)
* [Drivers Stay Where You Put Them](/book/1-17-06-driver-placement/)
* [Generators](/book/1-17-07-generators/)
* [No Parallel Stepping: Using PREVIOUS](/book/1-17-08-previous/)
* [Variable Binding and Setting](/book/1-17-09-binding-setting/)
* [Destructuring](/book/1-17-10-destructuring/)
* [Accumulations](/book/1-17-11-accumulations/)
* [Reductions](/book/1-17-12-reductions/)
* [Multiple Accumulations](/book/1-17-13-multiple-accumulations/)
* [Finders](/book/1-17-14-finders/)
* [Aggregated Boolean Tests](/book/1-17-15-boolean-tests/)
* [Control Flow](/book/1-17-16-control-flow/)
* [Code Placement](/book/1-17-17-code-placement/)
* [Named Blocks and Nested Iterations](/book/1-17-18-named-blocks/)
* [Problems with Code Movement](/book/1-17-19-code-movement/)
* [Types and Declarations](/book/1-17-20-types-declarations/)
* [Writing Your Own Clauses](/book/1-17-21-own-clauses/)
* [Writing Your Own Drivers](/book/1-17-22-own-drivers/)
* [Iterate Style](/book/1-17-23-iterate-style/)
* Extra Credit: [What ITER Expands Into](/book/1-17-24-iter-expansion/)

<ul class="pager">
  <li class="previous"><a href="/book/1-16-25-alexandria-mapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-01-loading-iterate/">Next &raquo;</a><li>
</ul>
