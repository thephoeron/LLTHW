<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Programming Paradigms</li>
</ol>

## Chapter 2.1

# Programming Paradigms

> "A human being should be able to change a diaper, plan an invasion, butcher a hog, conn a ship, design a building, write a sonnet, balance accounts, build a wall, set a bone, comfort the dying, take orders, give orders, cooperate, act alone, solve equations, analyze a new problem, pitch manure, program a computer, cook a tasty meal, fight efficiently, die gallantly. Specialization is for insects."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and any names taken from the book, have not been checked against it. -->

Every way of writing a program lets you say some things easily and makes other things hard, and the choice you make before you write the first line decides which is which.  The usual name for those choices is *programming paradigms*: imperative, functional, object-oriented, logic, and a few dozen more.  Part Two is organized around them, so this chapter starts by asking what a paradigm actually is, because the people who study programming languages don't agree.

Peter Van Roy defines a paradigm by the set of concepts it's built from, such as records, closures, concurrency and named state, and argues that a good language supports many of them in a well-factored way, so you can use the ones a problem needs without being encumbered by the rest.  He also names Common Lisp as a language that has many concepts without factoring them.  Shriram Krishnamurthi goes further, and calls paradigms a legacy of a bygone age: modern languages borrow features as they please, and the useful thing to study is the features, and how they interact.  This book takes the middle ground.  A paradigm is a *frame*: a choice of a subset of the design patterns and language features available to you, made so that a problem becomes easier to state and to reason about.

Common Lisp doesn't make that choice for you, and that's both Van Roy's complaint and its strength.  With packages, macros and the Metaobject Protocol, you can build the frame yourself, as part of your program, and enforce it: a package that offers only the features of one paradigm, a macro that refuses code outside it, a class whose instances can't be changed.  This book calls that *Paradigm-Oriented Programming*.  Each paradigm chapter in Part Two builds or uses a domain-specific language in that spirit, which transforms its domain into Lisp without compromising either the domain or the language underneath.

This chapter is the map for the rest of Part Two.  It defines paradigms, shows you how to build one in Common Lisp, takes you on a short tour of every paradigm that Part Two explores, with a small working example of each and the chapter where it's covered in full, and ends with how to combine paradigms without letting them interfere with each other.

This chapter contains:

* [Paradigms, Concepts and Languages](/book/2-01-01-concepts/)
* [Features, Not Taxonomies](/book/2-01-02-features/)
* [A Paradigm Is a Frame](/book/2-01-03-frames/)
* [Interference](/book/2-01-04-interference/)
* [A Paradigm as a Package](/book/2-01-05-package-frame/)
* [A Paradigm as a Macro](/book/2-01-06-macro-frame/)
* [A Paradigm as a Metaclass](/book/2-01-07-metaclass-frame/)
* [Languages for Domains](/book/2-01-08-domain-languages/)
* [Imperative Programming](/book/2-01-09-imperative/)
* [Structured Programming](/book/2-01-10-structured/)
* [Pure Functional Programming](/book/2-01-11-pure-functional/)
* [Object-Oriented Programming with CLOS](/book/2-01-12-clos/)
* [Metaprogramming](/book/2-01-13-metaprogramming/)
* [Dataflow with Series](/book/2-01-14-series/)
* [Concurrent Programming](/book/2-01-15-concurrency/)
* [Cooperative Programming](/book/2-01-16-cooperative/)
* [Interactive Programming](/book/2-01-17-interactive/)
* [Reactive Programming](/book/2-01-18-reactive/)
* [Logic Programming](/book/2-01-19-logic/)
* [Agent-Oriented Programming](/book/2-01-20-agents/)
* [Constraint Programming](/book/2-01-21-constraints/)
* [Probabilistic Programming](/book/2-01-22-probabilistic/)
* [Array Programming](/book/2-01-23-arrays/)
* [Reflective and Aspect-Oriented Programming](/book/2-01-24-reflection-aspects/)
* [Combining Paradigms](/book/2-01-25-combining/)
* [Choosing a Paradigm](/book/2-01-26-choosing/)
* Extra Credit: [Paradigms as Data](/book/2-01-27-paradigms-as-data/)
* Extra Credit: [Languages at the Reader](/book/2-01-28-reader/)

<ul class="pager">
  <li class="previous"><a href="/book/2-0-0-overview/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-01-concepts/">Next &raquo;</a><li>
</ul>
