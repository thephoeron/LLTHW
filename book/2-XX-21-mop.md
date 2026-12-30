<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.21 has been written as one file per exercise, starting at <code>2-21-00-mop.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">The Metaobject Protocol</li>
</ol>

## Chapter 2.21

# The Metaobject Protocol

> "It's white on this side."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, Anne's answer as a Fair Witness, quoted from memory, and the names taken from the book (Valentine Michael Smith, Jubal Harshaw, Jill Boardman, Ben Caxton, Anne, Duke), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note and the empty Exercise 2.21.1.  The old introduction's points are kept: CLOS and the MOP are elegant, daunting at first, and rarely needed, but invaluable when they are.  Its claim that they are "the be-all and end-all" of object systems, "far improving on" Smalltalk, Java, C#, C++ and Objective-C, is kept as the opinion of many Lisp programmers rather than as a fact, since Smalltalk has a metaobject system of its own.  The chapter uses closer-mop, in the 2026-11-29 Quicklisp dist, for portable MOP code.  Its language, defdata, is a definer for algebraic data types whose types are first-class CLOS classes with a metaclass of their own, which the style guide allows.  Exercises 2.21.1 to 2.21.18 are regular; 2.21.19 and 2.21.20 are Extra Credit, and build only on this chapter. -->

CLOS, with its Metaobject Protocol, is considered by many Lisp programmers the most capable object system there is: more flexible than the object systems of Java, C#, C++ or Objective-C, and a match for Smalltalk, whose own classes are objects too.  The MOP is the reason.  In CLOS, classes, slots, generic functions and methods are themselves objects, *metaobjects*, instances of classes of their own, and the protocol is the set of generic functions that CLOS uses to do its work: to make an instance, compute a class's slots, read a slot, or decide which methods apply.  Because they're generic functions, a program can add methods to them, and change what CLOS does.

That makes the MOP daunting at first, since it exposes the machinery under everything Chapter 2.5 built with `defclass` and `defmethod`.  But its design is elegant, and it fits Lisp perfectly: the object system is written in itself, and can be examined and extended in itself.  Most programs never need to touch it; on the rare occasions when one does, such as an object database, a persistence layer, or a new kind of class, you'll be glad it's there.

This chapter goes from looking to changing.  It starts with *introspection*, asking classes and generic functions about themselves, picking up from Chapter 1.24, then makes classes and methods without `defclass` and `defmethod`, then defines *metaclasses*, classes of classes, that count their instances, check their slots and record their history.  The MOP isn't part of the ANSI standard, and implementations differ in the details, so the chapter uses closer-mop, which smooths the differences over.

The chapter's language is `defdata`, a definer for *algebraic data types*: types made of named variants, each with its own fields, like the shapes of a drawing or the states of a ship.  Each type and variant is a CLOS class of a metaclass of the language's own, so they work with `typep`, `print-object` and every other part of CLOS, and a `match` form takes them apart, checking at macroexpansion time that it handles every variant, and gives each the right number of fields.

This chapter will cover:

* What a metaobject is, and the ones CLOS is made of: classes, slots, generic functions, methods and method combinations
* Introspection with the MOP: asking a class for its slots, superclasses and subclasses, and a generic function for its methods, through `closer-mop`, picking up from the introspection of Chapter 1.24
* Making classes and methods with the MOP's functions instead of `defclass` and `defmethod`
* Changing what CLOS does, with metaclasses of your own: instance counting, the slot-access protocol, and slot definitions with options of your own
* Algebraic data types as first-class CLOS classes, with exhaustive matching checked at macroexpansion time
* What the MOP costs, and how implementations keep it fast

## Exercise 2.21.1

**The Metaobject Protocol**

Classes, generic functions and methods as objects, and the protocol that makes CLOS work.

## Exercise 2.21.2

**Classes as Objects**

`find-class`, `class-of`, and the classes of classes.

## Exercise 2.21.3

**Superclasses and Precedence**

Direct superclasses, the class precedence list, and finalizing inheritance.

## Exercise 2.21.4

**Subclasses**

Walking a class hierarchy downwards.

## Exercise 2.21.5

**Slots as Metaobjects**

Direct and effective slot definitions, and what they record.

## Exercise 2.21.6

**Generic Functions and Methods**

A generic function's methods, their specializers and qualifiers.

## Exercise 2.21.7

**Which Methods Apply**

Computing the applicable methods, and the method combination that orders them.

## Exercise 2.21.8

**Classes without DEFCLASS**

`ensure-class`, and making classes at run time.

## Exercise 2.21.9

**Methods without DEFMETHOD**

`ensure-method`, and adding methods at run time.

## Exercise 2.21.10

**Metaclasses**

Classes of classes, and `validate-superclass`.

## Exercise 2.21.11

**Counting Instances**

A metaclass whose classes know how many instances they've made.

## Exercise 2.21.12

**The Slot-Access Protocol**

`slot-value-using-class`, and slots that check what's stored in them.

## Exercise 2.21.13

**Slot Options of Your Own**

Custom slot definition classes, and computing effective slots.

## Exercise 2.21.14

**Slots with a History**

A metaclass that remembers every value a slot has held.

## Exercise 2.21.15

**Algebraic Data Types**

`defdata`: types and variants as classes of a metaclass of their own.

## Exercise 2.21.16

**Matching Variants**

`match`, checked at macroexpansion time for every variant and the right number of fields.

## Exercise 2.21.17

**The Nest's Records**

Jubal Harshaw's household, with data types, history and checked slots together.

## Exercise 2.21.18

**What the MOP Costs**

The cost of custom slot access, and how implementations cache and optimize.

## Extra Credit Exercise 2.21.19

**Changing Classes**

Redefining a class with live instances, and `change-class`.

## Extra Credit Exercise 2.21.20

**Funcallable Instances**

Objects that can be called as functions, with `funcallable-standard-class`.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-20-real/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-22-aspect-oriented/">Next &raquo;</a><li>
</ul>
