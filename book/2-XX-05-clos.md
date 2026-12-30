<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.5 has been written as one file per exercise, starting at <code>2-05-00-clos.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">CLOS Object-Oriented Programming</li>
</ol>

## Chapter 2.5

# CLOS Object-Oriented Programming

> "Wisdom includes not getting angry unnecessarily. The Law ignores trifles and the wise man does, too."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph is kept from the old Chapter 2.3; the names taken from the book (Alec Hergensheimer and Margrethe) have not been checked against it. -->

<!-- Revised by Claude (2026-12-24), from the four paragraphs of the old Chapter 2.3's introduction: the points about generic functions and packages, structs and their generated functions, slots, and readers, writers and accessors are kept.  Three statements were corrected: generic functions are named by symbols, not scoped to the current package; structs are compared to C's structs alone, since JavaScript's prototypes are a different idea, which this chapter builds in Exercise 2.5.17; and methods can specialize on structure classes too, so that isn't the difference between structs and classes. -->

In most object-oriented languages, an object owns its methods: you send it a message, and the object's class decides what to do.  CLOS, the Common Lisp Object System, turns that around.  Behaviour belongs to *generic functions*, which are ordinary functions named by symbols, and each generic function holds a set of *methods*, each specialized on the classes of the arguments it applies to.  A call to a generic function looks at the classes of its arguments, all of them, and runs the methods that fit.  There's no special distinction in CLOS between public and private methods: you make part of a class's interface public by exporting the generic functions' names from your package, as with any other symbol.

Before CLOS, there are structures.  A *struct* in Lisp is much like a struct in C: a fixed set of named fields, with a lot of code written for you when you define it, a constructor, a predicate, a copier, and an accessor for each field, all of them sane defaults that other languages make you write by hand.  Structs are quick and lightweight, and good for state you know the shape of in advance, like the state machines of Chapter 2.2.  Their limits show when a program grows: single inheritance only, and redefining one while instances of it exist is undefined.  Unless you're certain that your program only needs what structs offer, start with CLOS.

Both structs and classes hold their data in *slots*, much like the data members of an object in other languages.  Defining a struct or a class means defining its slots; generic functions and methods are defined separately, and a method can specialize on a struct's type as easily as on a class.  The differences between the two run deeper than that, and you'll come to see them in this chapter.

You can always reach the slots of an object directly, with `slot-value`, but it's usually bad style, because it ties your code to the way the object stores its data.  `defstruct` writes an accessor for every slot; `defclass` gives you a choice of readers, writers or accessors, which are themselves generic functions you can add methods to.  CLOS also gives you control over how objects are made, with `initialize-instance`, and over how methods combine, with `:before`, `:after` and `:around` methods that wrap the main one.

The chapter's language takes the other road to objects, the one JavaScript and Self took: *prototypes*, objects without classes, which inherit from other objects and answer messages.  It's a small language built on a struct and some closures, and building it shows by contrast what CLOS's classes and generic functions are for.  Alec, the narrator of the epigraph's novel, is moved from world to world without warning, and wakes up each time as a slightly different man; CLOS can do that to an object too, changing its class while it lives.

This chapter will contain exercises on:

* Generic Functions, Not Messages
* Structures
* Structure Options
* Classes
* Slots
* Readers, Writers and Accessors
* Inheritance
* Multiple Inheritance
* Generic Functions
* Methods
* Multiple Dispatch
* CALL-NEXT-METHOD
* :BEFORE, :AFTER and :AROUND
* Initializing Objects
* Printing and Describing Objects
* Changing an Object's Class
* A Prototype Language
* Checking Prototypes
* What Objects Cost

Extra Credit exercises on:

* Double Dispatch without Multimethods
* Other Method Combinations

## Exercise 2.5.1

**Generic Functions, Not Messages**

How CLOS differs from the object systems of Smalltalk, Java and Python: methods belong to generic functions, not to classes, and dispatch looks at every required argument, not only the first.  A first generic function with methods for numbers, strings and lists, before there's a class of your own in sight.

## Exercise 2.5.2

**Structures**

`defstruct` and what it writes for you: a constructor with keyword arguments, a predicate, a copier, and an accessor for each slot, which works with `setf`.  Default values, and how a struct prints.

## Exercise 2.5.3

**Structure Options**

`:conc-name`, a constructor with positional arguments, `:include` for single inheritance, `:read-only` slots, and `:type` for structs built on lists or vectors.  Why redefining a struct that has instances is undefined, and what that means at the REPL.

## Exercise 2.5.4

**Classes**

`defclass` and `make-instance`, `class-of`, `find-class` and `type-of`, and `typep` on your own classes.  A class with no slots is still a type you can dispatch on.

## Exercise 2.5.5

**Slots**

Slot options: `:initarg`, `:initform`, `:type` and `:documentation`.  `slot-value`, `slot-boundp` and the `unbound-slot` error, and `:allocation :class` for a slot that every instance shares.

## Exercise 2.5.6

**Readers, Writers and Accessors**

`:reader`, `:writer` and `:accessor`, which define generic functions, and `with-slots` and `with-accessors` for code that uses several slots at once.  Why accessors are the better interface, since you can add methods to them later.

## Exercise 2.5.7

**Inheritance**

A class built on another: inherited slots, slot options that a subclass overrides or adds to, and `subtypep` on the result.  Methods written for the superclass working on instances of the subclass.

## Exercise 2.5.8

**Multiple Inheritance**

A class with several superclasses, and the *class precedence list* that orders them, read with `closer-mop:class-precedence-list` from the closer-mop library.  Mixins, small classes that add one ability, and how CLOS resolves a conflict between two superclasses' slots.

## Exercise 2.5.9

**Generic Functions**

`defgeneric` with documentation, and the rule that every method's lambda list must be congruent with its generic function's.  What happens when no method applies, and `no-applicable-method`.

## Exercise 2.5.10

**Methods**

`defmethod` specialized on your own classes, on built-in classes like `integer` and `string`, and on single objects with `eql` specializers.  How CLOS picks the most specific method.

## Exercise 2.5.11

**Multiple Dispatch**

Methods specialized on more than one argument: a `greet` generic function whose behaviour depends on who's speaking and who's listening.  The table of cases that single dispatch would turn into a chain of type tests, and how multimethods spread it across methods instead.

## Exercise 2.5.12

**CALL-NEXT-METHOD**

Running the next most specific method from inside a method, with the same arguments or new ones, and `next-method-p`.  Extending a superclass's behaviour instead of replacing it.

## Exercise 2.5.13

**:BEFORE, :AFTER and :AROUND**

Standard method combination: `:before` methods, most specific first, then the primary method, then `:after` methods, least specific first, and `:around` methods wrapped round all of them.  Logging and checking added to a generic function without touching its primary methods.

## Exercise 2.5.14

**Initializing Objects**

How `make-instance` fills an object's slots: `:default-initargs`, and an `:after` method on `initialize-instance` that computes a slot from the others or checks the arguments.  `reinitialize-instance`, and `shared-initialize` underneath both.

## Exercise 2.5.15

**Printing and Describing Objects**

`print-object` with `print-unreadable-object`, so that your objects print as something useful at the REPL, and `describe-object` for `describe`.  Methods on generic functions that Common Lisp itself calls.

## Exercise 2.5.16

**Changing an Object's Class**

A class redefined while instances of it exist, and the instances updated the next time they're touched, through `update-instance-for-redefined-class`.  Then `change-class`, which moves a live object to another class, as Alec is moved from world to world, with `update-instance-for-different-class` to fill in the new slots.

## Exercise 2.5.17

**A Prototype Language**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: objects without classes, as in Self and JavaScript.  A `prototype` macro that makes an object with slots and methods and a parent to inherit from, `send` to deliver a message by looking for a method up the chain of parents, and `@` inside a method to read or set a slot of the object that received the message.

## Exercise 2.5.18

**Checking Prototypes**

Paradigm-Oriented Programming for an object frame: the macro refuses a prototype that defines the same slot or method twice, or whose methods use a slot that it doesn't have when it has no parent to inherit one from, with an error at macroexpansion time that names the slot.  What the check can't know, since parents are chosen at run time.

## Exercise 2.5.19

**What Objects Cost**

The time a generic function call takes against an ordinary function call, a struct accessor and a prototype `send`, measured with `time`, and why CLOS's dispatch caches make the difference small.  The cost that matters more, mutable state with an identity, which Chapters 2.2 and 2.4 measured from both sides, and where each frame fits in one program.

## Extra Credit Exercise 2.5.20

**Double Dispatch without Multimethods**

How single-dispatch languages get the effect of Exercise 2.5.11: the visitor pattern, written with methods on one argument that call back with the other.  The same `greet` table both ways, and what the extra methods cost in code.

## Extra Credit Exercise 2.5.21

**Other Method Combinations**

The built-in method combinations, `progn`, `+`, `list`, `append`, `and`, `or`, `max` and `min`, which combine the results of every applicable method instead of choosing one, and the short form of `define-method-combination`.  Adding up the weight of a pack from methods on every class it inherits from.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-21-threading-state/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-06-extended-types/">Next &raquo;</a><li>
</ul>
