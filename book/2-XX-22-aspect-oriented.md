<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.22 has been written as one file per exercise, starting at <code>2-22-00-aspect-oriented.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Aspect-Oriented Programming</li>
</ol>

## Chapter 2.22

# Aspect-Oriented Programming

> "Come on, you apes! You wanna live forever?"
> <footer>Robert A. Heinlein, <em>Starship Troopers</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory, and the names taken from the book (Juan Rico, Sergeant Zim, Lieutenant Rasczak, Ace, Dizzy Flores, Carl, Carmen, the Roughnecks), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Library check: cl-advice, which advises ordinary functions, is in the 2026-11-29 Quicklisp dist (its release there is from 2023-02-14); no library of pointcuts and weaving was found, so the chapter builds its own with the Metaobject Protocol of Chapter 2.21.  Exercises 2.22.1 to 2.22.18 are regular; 2.22.19 and 2.22.20 are Extra Credit, and build only on this chapter. -->

Some concerns don't belong to any one part of a program.  Logging every order a trooper is given, checking every order against the trooper's rank, timing every drill: each touches dozens of functions, and written into each of them, it *tangles* the functions' real work with code that has nothing to do with it, and *scatters* the concern itself across the program, so that changing how logging works means changing every function that logs.  These are *cross-cutting concerns*, and *aspect-oriented programming* is the paradigm that writes each one in one place, as an *aspect*, and adds it to the program from outside.

Common Lisp has had the essential mechanism since before the paradigm had a name.  Flavors, on the Lisp Machine, had *daemons*, methods that ran before and after a primary method, and CLOS inherited them as `:before`, `:after` and `:around` methods, from Chapter 2.5: code that a generic function runs without its primary methods knowing.  Gregor Kiczales, one of the authors of the Metaobject Protocol, went on to lead the team at Xerox PARC that named aspect-oriented programming and built AspectJ for Java.

This chapter starts from methods as advice, adds advice to ordinary functions with the cl-advice library, then builds the rest of the paradigm with the MOP of Chapter 2.21: *join points*, the places advice can apply, *pointcuts*, which pick them out, and *weaving*, which applies an aspect to every join point a pointcut picks, and *unweaving*, which takes it away again.  Method combinations, defined with `define-method-combination`, give another way to build aspects into the object system itself.  The chapter's language is an `aspect` form that states a pointcut and its advice, checked at macroexpansion time, and woven by a function.

This chapter will cover:

* Cross-cutting concerns, and aspect-oriented programming as a paradigm
* Advice with standard method combination: `:before`, `:after` and `:around` methods (Chapter 2.5)
* Advising ordinary functions, with the cl-advice library
* Join points, pointcuts, weaving and unweaving, with the Metaobject Protocol (Chapter 2.21)
* `define-method-combination`, in its short and long forms, and contracts as a method combination
* Mixins as aspects, and aspects that apply only for a dynamic extent
* A small DSL for aspects, with checks at macroexpansion time

## Exercise 2.22.1

**Cross-Cutting Concerns**

Logging written into every function, and why it tangles and scatters.

## Exercise 2.22.2

**Advice with Methods**

`:before` and `:after` methods as advice, added from outside.

## Exercise 2.22.3

**Around Advice**

`:around` methods that time, guard and cache.

## Exercise 2.22.4

**An Aspect in Its Own File**

Advice kept apart from the code it advises, and removed again.

## Exercise 2.22.5

**Advising Ordinary Functions**

cl-advice: advice for functions that aren't generic.

## Exercise 2.22.6

**Join Points and Pointcuts**

Where advice can go, and predicates that choose where it does.

## Exercise 2.22.7

**Finding Join Points**

Every generic function in a package, and its methods, through the MOP.

## Exercise 2.22.8

**Weaving**

Adding an aspect's advice, as methods, at every join point a pointcut picks.

## Exercise 2.22.9

**Unweaving**

Remembering the methods an aspect added, and removing them.

## Exercise 2.22.10

**Method Combinations**

The built-in combinations, and `define-method-combination`'s short form.

## Exercise 2.22.11

**Contracts as a Method Combination**

The long form: `:require` and `:ensure` methods around the primary methods.

## Exercise 2.22.12

**Mixins as Aspects**

A class whose `:around` methods add a concern to any class that inherits it.

## Exercise 2.22.13

**A Language of Aspects**

The `aspect` form: a pointcut and its advice.

## Exercise 2.22.14

**Checking Aspects**

Refusing unknown pointcut clauses, kinds of advice and malformed advice, at macroexpansion time.

## Exercise 2.22.15

**Aspects for a Dynamic Extent**

Weaving an aspect for the duration of a form, and unweaving it however the form exits.

## Exercise 2.22.16

**The Roughnecks' Drill**

Logging, checking and timing a platoon's drill, each as an aspect of its own.

## Exercise 2.22.17

**Aspects Elsewhere**

AspectJ, Emacs Lisp's advice, and what each borrowed from Lisp.

## Exercise 2.22.18

**What Aspects Cost**

The time advice adds to every call, and the harder cost of code that does things it doesn't show.

## Extra Credit Exercise 2.22.19

**Slots as Join Points**

Advising slot access, with a metaclass from Chapter 2.21.

## Extra Credit Exercise 2.22.20

**Advice on Advice**

Ordering aspects that apply at the same join point, and aspects that advise each other.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-20-funcallable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-23-reflective/">Next &raquo;</a><li>
</ul>
