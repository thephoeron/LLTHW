<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-12):</strong> Chapter 1.16 has been written as one file per exercise, starting at <code>1-16-00-map-loop.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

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

<!-- To be verified by the author (2026-12-11): this epigraph's wording and punctuation (the spaced ellipsis, and the em dash versus a comma before "but") have not been checked against the story. -->

Chapter 1.13 was about choosing one thing to do out of many.  This chapter is about the opposite: doing the same thing---or very nearly the same thing---to every item in a list, a vector, or a string.  You've been doing that since Chapter 1.1, when you first wrote a `dolist`, and you've met `dotimes`, `mapcar`, `apply` and `reduce` along the way, too.  Now it's time to look at all of Common Lisp's tools for repetition side by side, learn the ones you haven't seen yet, and work out which one fits which job.

There are three families of them.  The first is *iteration*: the `do` family of macros---`dotimes`, `dolist`, `do` and `do*`---which step variables through values and run a body of code each time around.  The second is *mapping*: functions like `mapcar` and `map`, which take a function and call it on each element of one or more sequences, collecting the results or not, as you choose.  The two families overlap more than they differ.  If you want to pair the elements of two lists into an alist, for example, you can step through both lists with `do`, or you can just map `cons` over them with `mapcar`; the result is the same.  The third family takes a whole sequence at once: `apply` spreads a list out into the arguments of a single function call, and `reduce` combines the elements of a sequence, two at a time, into a single result.

And then there's the `loop` macro.  It has its own little language inside it, with keywords like `for`, `collect` and `finally` that read more like English---or like an imperative language---than like Lisp, and it has been criticized for that since before Common Lisp was standardized.  It has stuck around anyway, because it covers almost every kind of iteration you'll need in a single form.  It isn't the last word, though: you can't portably add your own clauses to it, and that's one of the reasons you'll meet an alternative, Iterate, in the next chapter.

Hash tables have a mapping function and `loop` clauses of their own, but you won't learn about hash tables until Chapter 2.5, so they're covered there.

This chapter will contain exercises on:

* Iteration and Mapping: Three Ways to Do the Same Thing
* `DOTIMES`
* `DOLIST`
* `DO`
* `DO*`
* Leaving a Loop Early with `BLOCK NIL` and `RETURN`
* `MAPCAR`
* `MAPC`
* `MAPLIST` and `MAPL`
* `MAPCAN` and `MAPCON`
* `MAP`
* `MAP-INTO`
* Mapping Predicates: `EVERY`, `SOME`, `NOTANY` and `NOTEVERY`
* `APPLY`
* `REDUCE`
* Choosing between `APPLY` and `REDUCE`
* The `LOOP` Macro: Counting
* `LOOP` over Lists, Vectors, and Strings
* `LOOP` Accumulation
* `LOOP` Termination and Conditional Clauses
* `LOOP` Variables, Prologues, and Epilogues
* `LOOP` Style

Extra Credit exercises on:

* `TAGBODY`, `GO`, and `PROG`: What `DO` Expands Into
* Alexandria's Mapping Utilities

## Exercise 1.16.1

**Iteration and Mapping: Three Ways to Do the Same Thing**

One small job---say, printing each element of a list along with its position---written with `dolist`, `mapc`, and `loop`.  A recap of where you've already used each of these tools: `dolist` since Exercise 1.1.8, `dotimes` in Chapter 1.7, `mapcar` in Chapters 1.10 and 1.11, and `apply` and `reduce` in Chapters 1.6 and 1.9.

## Exercise 1.16.2

**DOTIMES**

Counting from zero below a limit; the count variable; the optional result form, and what the count variable holds when it's evaluated; `dotimes` returns `NIL` by default.

## Exercise 1.16.3

**DOLIST**

Stepping through the elements of a list; the optional result form; why you shouldn't add or remove elements of the list you're looping over, pointing back to shared structure in Exercise 1.4.18.

## Exercise 1.16.4

**DO**

The general form: variable specs with initial values and step forms, the end test, and the result forms; a body that can be empty, because all the work is done by the step forms; pairing two lists into an alist by stepping through both at once.

## Exercise 1.16.5

**DO\***

Sequential binding and stepping, compared side by side with `do`'s parallel binding, in the same way `let*` compares with `let` from Chapter 1.8; a Fibonacci sequence that gives different answers with each.

## Exercise 1.16.6

**Leaving a Loop Early with BLOCK NIL and RETURN**

Every `do`-family macro, and `loop`, wraps its body in an implicit `block` named `NIL`; using `return` to stop early with a value, compared with `return-from` from Chapter 1.11.

## Exercise 1.16.7

**MAPCAR**

Calling a function on each element and collecting the results; mapping over several lists at once, and stopping at the end of the shortest one; pairing two lists into an alist with `(mapcar #'cons keys values)`, compared with `do` from Exercise 1.16.4 and `pairlis` from Exercise 1.5.5; passing a lambda expression, pointing back to Chapter 1.9.

## Exercise 1.16.8

**MAPC**

Mapping for side effects alone; `mapc` returns its first list argument, not a list of results.

## Exercise 1.16.9

**MAPLIST and MAPL**

Mapping over successive *tails* of a list instead of its elements, as the `cdr`s you walked by hand in Chapter 1.4; `maplist` collects the results and `mapl` is for side effects, the same split as `mapcar` and `mapc`.

## Exercise 1.16.10

**MAPCAN and MAPCON**

Joining the results together with `nconc` instead of collecting them in a list; the filtering idiom, where the function returns either a one-element list or `NIL`; the trap of destructively joining quoted or shared lists, and how to avoid it.

## Exercise 1.16.11

**MAP**

Mapping over any kind of sequence, not just lists; the result-type argument, with `'list`, `'vector`, `'string`, and `NIL` for side effects only; mapping over strings, pointing back to Chapter 1.2.

## Exercise 1.16.12

**MAP-INTO**

Storing the results in a sequence you already have, building on Exercise 1.7.13; how the length of the destination sequence decides how many elements are mapped.

## Exercise 1.16.13

**Mapping Predicates: EVERY, SOME, NOTANY and NOTEVERY**

Testing whether a predicate holds for all, any, or none of the elements of one or more sequences; `some` returns the true value it found, not just `T`, pointing back to generalized booleans in Exercise 1.13.1.

## Exercise 1.16.14

**APPLY**

Spreading a list into the arguments of a function call; extra arguments before the final list; how `apply` meets `&rest` parameters from Chapter 1.9; the limit on how many arguments a call can take, `call-arguments-limit`, from Exercise 1.9.6.

## Exercise 1.16.15

**REDUCE**

Combining the elements of a sequence two at a time; `:initial-value`, and what `reduce` returns for an empty sequence; `:from-end`, `:key`, `:start` and `:end`.

## Exercise 1.16.16

**Choosing between APPLY and REDUCE**

`(apply #'+ numbers)` and `(reduce #'+ numbers)` give the same answer---until the list is longer than `call-arguments-limit`; when each one is the right choice, and which functions only work with one of them.

## Exercise 1.16.17

**The LOOP Macro: Counting**

The simple `loop` that runs forever until you `return`; extended `loop` with `for` and `as`; counting clauses with `from`, `to`, `below`, `downfrom`, `downto`, and `by`; `repeat`.

## Exercise 1.16.18

**LOOP over Lists, Vectors, and Strings**

`for ... in` for elements and `for ... on` for tails, matching `mapcar` and `maplist`; `for ... across` for vectors and strings; `for ... = ... then ...` for general stepping, like `do`; destructuring a list of pairs in a `for` clause.

## Exercise 1.16.19

**LOOP Accumulation**

`collect`, `append`, `nconc`, `sum`, `count`, `maximize` and `minimize`; accumulating into a named variable with `into`; several accumulations in the same `loop`.

## Exercise 1.16.20

**LOOP Termination and Conditional Clauses**

`while` and `until`; `always`, `never` and `thereis`, compared with the mapping predicates from Exercise 1.16.13; conditional clauses with `when`, `unless`, `if`, `else` and `end`; using `it` to refer to the value of the test.

## Exercise 1.16.21

**LOOP Variables, Prologues, and Epilogues**

Local variables with `with`; `initially` and `finally`; returning a value from `finally` with `return`; naming a loop with `named` and leaving it with `return-from`; the difference between `for ... and ...` (parallel stepping, like `do`) and one `for` after another (sequential, like `do*`).

## Exercise 1.16.22

**LOOP Style**

Rewriting a few of this chapter's examples with `loop`, and a few `loop`s without it, to see when `loop` makes code clearer and when it doesn't; how to lay out a long `loop` so it's easy to read; a look ahead to Iterate in Chapter 1.17.

## Extra Credit Exercise 1.16.23

**TAGBODY, GO, and PROG: What DO Expands Into**

Expanding a `do` form with `macroexpand-1`, pointing back to Chapter 1.11, and reading the `block`, `tagbody`, and `go` forms it turns into; `prog` and `prog*`, which bundle a `block`, a `let`, and a `tagbody` together, and why you'll rarely write them yourself.

## Extra Credit Exercise 1.16.24

**Alexandria's Mapping Utilities**

Loading Alexandria with Quicklisp, as in Exercise 1.12.17; `mappend`, `map-product`, and `map-iota`, and how each one saves you a `mapcan`, a pair of nested `mapcar`s, or a `dotimes`.

<ul class="pager">
  <li class="previous"><a href="/book/1-23-19-lispworks-delivery/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-17-iterate/">Next &raquo;</a><li>
</ul>
