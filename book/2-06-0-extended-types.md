<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.6 has been written as one file per exercise, starting at <code>2-06-00-extended-types.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Extended Types</li>
</ol>

## Chapter 2.6

# Extended Types

> "Always listen to experts. They'll tell you what can't be done, and why. Then do it."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the names taken from the epigraph's book (Lazarus Long, and Minerva, the computer) have not been checked against it. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's three paragraphs and their points.  The second paragraph now describes the type system instead of the specialized types themselves, since bytes, bit vectors and specialized arrays are covered in Chapters 1.7 and 1.25; a fourth paragraph introduces the chapter's language. -->

Besides the data types we've already seen---strings, integers, floats, complex numbers, vectors, arrays, lists, first-class functions, structs and CLOS classes---Common Lisp has a diverse set of specialized types to serve almost every need, and a language for describing them: *type specifiers*, which can say "an integer from 0 to 100", "a vector of double floats", "a list or a string", or "anything that passes this test".

Many of these types have their own functions for working with them, and you've met the most important in Part One.  In this chapter, I'll be covering the type system itself: how to name a type, test for it, check it, declare it to the compiler, and convert between types, and what the compiler does with what you tell it.

Where the ANSI standard falls short of your needs, it provides a mature and rich type definition system.  You can also, if needs must, mercilessly abuse CLOS to define your more complicated, structured types with classes---which also allows you to use generic functions and methods to provide operator overloading for them.

That's what the chapter's language does.  Languages in the ML family, like Haskell, OCaml and Rust, describe their data with *algebraic data types*: a type is a fixed set of variants, each with its own fields, and a `match` on a value of that type must handle every variant, or the compiler refuses it.  You'll build the same thing in Lisp, out of CLOS classes with a metaclass of their own, with a `match` that checks at macroexpansion time that every variant is covered.

This chapter will contain exercises on:

* Types and Classes
* Compound Type Specifiers
* SATISFIES
* DEFTYPE
* SUBTYPEP
* Checking Types
* Declaring Types
* Specialized Arrays
* Sets as Lists
* Sets as Bits
* Function Types
* Classes as Types
* Operator Overloading
* Algebraic Data Types
* A Language for Data Types
* Defining Data Types with CLOS
* Matching on Variants
* Checking Every Case
* What Types Cost

Extra Credit exercises on:

* Recursive Data Types
* What SBCL Infers

## Exercise 2.6.1

**Types and Classes**

A type is a set of objects, named by a *type specifier*; a class is an object that describes the structure and behaviour of its instances.  Every class names a type, but not every type is a class.  `typep`, `type-of` and `class-of` on numbers, strings and lists, and what each one tells you.

## Exercise 2.6.2

**Compound Type Specifiers**

Type specifiers built from others: ranges like `(integer 0 100)` and `(float 0.0 1.0)`, `(mod 256)` and `(unsigned-byte 8)`, combinations with `and`, `or` and `not`, and sets of objects with `member` and `eql`.  Testing them with `typep` on Minerva's readings.

## Exercise 2.6.3

**SATISFIES**

`(satisfies predicate)` as the type of everything a predicate accepts, and the rule that the predicate has to be the name of a global function of one argument.  An `even-integer` type made from `and` and `satisfies`.

## Exercise 2.6.4

**DEFTYPE**

Naming a type specifier with `deftype`, so that the name can go anywhere a type can.  Types with parameters, like a `vector-of` that takes an element type and a length, and why a `deftype` is expanded, never instantiated.

## Exercise 2.6.5

**SUBTYPEP**

Asking whether one type is a subtype of another, and `subtypep`'s two values: the answer, and whether it's sure.  Why it can't be sure about `satisfies`, and what that means for code that relies on it.

## Exercise 2.6.6

**Checking Types**

`check-type`, which signals a correctable error with a `store-value` restart, against `assert` with `typep`, and `etypecase` from Exercise 2.3.3.  Checking the arguments of a function that loads cargo onto Lazarus's ship.

## Exercise 2.6.7

**Declaring Types**

Telling the compiler about types with `declare` and `the`, for variables, arguments and results.  What SBCL does with a declaration at its default safety, which is to check it, and at safety 0, which is to trust it; compile-time warnings when a declaration and the code disagree.

## Exercise 2.6.8

**Specialized Arrays**

Arrays whose element type the implementation can store compactly, from Exercise 1.7.3: `upgraded-array-element-type`, and what `(simple-array double-float (*))` promises the compiler.  Asking for an element type the implementation doesn't have, and getting the type it upgrades to.

## Exercise 2.6.9

**Sets as Lists**

Lists used as sets: `adjoin`, `union`, `intersection`, `set-difference`, `set-exclusive-or` and `subsetp`, with `:test` and `:key`.  Why the order of their results is unspecified, and when to use FSet's sets from Exercise 2.4.8 instead.

## Exercise 2.6.10

**Sets as Bits**

Small sets as integers, one bit for each member, with `logior`, `logand`, `logandc2`, `logbitp` and `logcount` from Chapter 1.25, and as bit vectors with `bit-ior` and `bit-and`.  The crew's watch rota as a set of bits.

## Exercise 2.6.11

**Function Types**

Type specifiers for functions, `(function (integer integer) integer)`, and for multiple values, `(values integer &optional)`.  Declaring a function's type with `ftype`, and what SBCL checks when the declaration and a call disagree.

## Exercise 2.6.12

**Classes as Types**

Structs and CLOS classes as types, the built-in classes behind the standard types, and the types that have no class, like `(integer 0 10)` and `(satisfies evenp)`.  `find-class` on types and on classes, and dispatch on classes against `typecase` on types.

## Exercise 2.6.13

**Operator Overloading**

Common Lisp's `+` isn't a generic function, so you can't add methods to it, but you can write a generic function of your own for it: a `plus` that adds numbers, two-dimensional vectors of a CLOS class, and a number to a vector, through multiple dispatch.  Why the standard arithmetic was kept out of CLOS.

## Exercise 2.6.14

**Algebraic Data Types**

Types made of variants, the *sum*, each made of fields, the *product*, as in ML and Haskell.  How Common Lisp approximates them with `(or ...)` of struct types, and what that leaves out: a name for the whole, and a check that code handles every variant.

## Exercise 2.6.15

**A Language for Data Types**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: `define-data`, which names a type and its variants, each with its fields, and `match`, which takes a value apart by variant and binds its fields.  The data types it has to describe: shapes, cargo, and expressions.

## Exercise 2.6.16

**Defining Data Types with CLOS**

`define-data` as a macro that makes a CLOS class for the type and a subclass for each variant, all with a metaclass of their own, defined with closer-mop and `validate-superclass`, and for each variant a constructor that takes its fields by position, a predicate, readers, and a `print-object` method that prints the variant as the call that made it.  The definer the style guide allows, because its types have to be first-class.

## Exercise 2.6.17

**Matching on Variants**

A `match` macro that compiles into `etypecase`, with each pattern's names bound to the variant's fields.  Areas of shapes, and an `otherwise` clause for the variants a function doesn't care about.

## Exercise 2.6.18

**Checking Every Case**

Paradigm-Oriented Programming for a typed frame: the macro looks up the data type in its metaclass at macroexpansion time, and refuses a `match` that leaves out a variant, names one that doesn't exist, or gives a pattern the wrong number of fields, with an error that names what's wrong.  What happens to every `match` in a program when a variant is added.

## Exercise 2.6.19

**What Types Cost**

What declarations buy: a numeric loop with and without type declarations, measured with `time`, and compile-time warnings that catch a bug before the program runs.  What they cost: code that can't take a value it wasn't written for, and errors at safety 0 that nothing catches.  Where the typed frame fits in Lisp, where types are optional.

## Extra Credit Exercise 2.6.20

**Recursive Data Types**

A data type whose variants hold values of the same type: arithmetic expressions, as numbers, sums and products, and an evaluator and a printer written with `match`, which the check keeps complete.  Adding a variant and letting the macro find every function that needs a new case.

## Extra Credit Exercise 2.6.21

**What SBCL Infers**

SBCL's type inference: the types it works out for a function's result without any declarations, shown by `describe`, and the warnings it gives when a call can't succeed.  Where inference stops, at calls to functions it might not know the definition of.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-21-method-combinations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-0-metaprogramming/">Next &raquo;</a><li>
</ul>
