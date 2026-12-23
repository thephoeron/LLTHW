<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Mapping and Looping</li>
</ol>

## Chapter 1.16

# Mapping and Looping

> "The Snake That Eats Its Own Tail, Forever and Ever . . . I know where I came from---but where did all you zombies come from?"
> <footer>Robert A. Heinlein, <em>&mdash;All You Zombies&mdash;</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph's wording and punctuation (the spaced ellipsis, and the em dash versus a comma before "but") have not been checked against the story; nor have the example names and years taken from it: Jane, the bartender, Pop's Place, and the years of the story's time jumps, 1945, 1963, 1964, 1970, 1985 and 1993. -->

Chapter 1.13 was about choosing one thing to do out of many.  This chapter is about the opposite: doing the same thing---or very nearly the same thing---to every item in a list, a vector, or a string.  You've been doing that since Chapter 1.1, when you first wrote a `dolist`, and you've met `dotimes`, `mapcar` and `apply` along the way, too.  Now it's time to look at all of Common Lisp's tools for repetition side by side, learn the ones you haven't seen yet, and work out which one fits which job.

There are three families of them.  The first is *iteration*: the `do` family of macros---`dotimes`, `dolist`, `do` and `do*`---which step variables through values and run a body of code each time around.  The second is *mapping*: functions like `mapcar` and `map`, which take a function and call it on each element of one or more sequences, collecting the results or not, as you choose.  The two families overlap more than they differ.  If you want to pair the elements of two lists into an alist, for example, you can step through both lists with `do`, or you can just map `cons` over them with `mapcar`; the result is the same.  The third family takes a whole sequence at once: `apply` spreads a list out into the arguments of a single function call, and `reduce` combines the elements of a sequence, two at a time, into a single result.

And then there's the `loop` macro.  It has its own little language inside it, with keywords like `for`, `collect` and `finally` that read more like English---or like an imperative language---than like Lisp, and Lispers have argued about it for decades because of that.  It has stuck around anyway, because it covers almost every kind of iteration you'll need in a single form.  It isn't the last word, though: you can't portably add your own clauses to it, and that's one of the reasons you'll meet an alternative, Iterate, in the next chapter.  In Chapter 2.8 you'll meet another, Series, which takes a different approach altogether: you write in the style of the mapping functions, and Series turns your code into a loop for you.

Hash tables have a mapping function of their own, `maphash`, which you met in Chapter 1.14.

<!-- To do (Decision 36, 2026-12-23): hash tables now come before this chapter, so add an exercise on `loop`'s hash-table clauses (`being the hash-keys of`, `being the hash-values of`, `using`), formerly part of Exercise 2.8.3. -->

This chapter contains:

* [Iteration and Mapping: Three Ways to Do the Same Thing](/book/1-16-01-iteration-mapping/)
* [DOTIMES](/book/1-16-02-dotimes/)
* [DOLIST](/book/1-16-03-dolist/)
* [DO](/book/1-16-04-do/)
* [DO\*](/book/1-16-05-do-star/)
* [Leaving a Loop Early with BLOCK NIL and RETURN](/book/1-16-06-return/)
* [MAPCAR](/book/1-16-07-mapcar/)
* [MAPC](/book/1-16-08-mapc/)
* [MAPLIST and MAPL](/book/1-16-09-maplist-mapl/)
* [MAPCAN and MAPCON](/book/1-16-10-mapcan-mapcon/)
* [MAP](/book/1-16-11-map/)
* [MAP-INTO](/book/1-16-12-map-into/)
* [Mapping Predicates: EVERY, SOME, NOTANY and NOTEVERY](/book/1-16-13-mapping-predicates/)
* [APPLY](/book/1-16-14-apply/)
* [REDUCE](/book/1-16-15-reduce/)
* [Choosing between APPLY and REDUCE](/book/1-16-16-apply-or-reduce/)
* [The LOOP Macro: Counting](/book/1-16-17-loop-counting/)
* [LOOP over Lists, Vectors, and Strings](/book/1-16-18-loop-sequences/)
* [LOOP Accumulation](/book/1-16-19-loop-accumulation/)
* [LOOP Termination and Conditional Clauses](/book/1-16-20-loop-termination/)
* [LOOP Variables, Prologues, and Epilogues](/book/1-16-21-loop-variables/)
* [LOOP Style](/book/1-16-22-loop-style/)
* Extra Credit: [TAGBODY, GO, and PROG: What DO Expands Into](/book/1-16-23-tagbody-go-prog/)
* Extra Credit: [Alexandria's Mapping Utilities](/book/1-16-24-alexandria-mapping/)

<ul class="pager">
  <li class="previous"><a href="/book/1-15-12-running/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-01-iteration-mapping/">Next &raquo;</a><li>
</ul>
