<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Extended Types</li>
</ol>

## Chapter 2.6

# Extended Types

> TODO(epigraph): <em>The Star Beast</em>, Ch. 3, "The law is whatever you can convince a court".
> <footer>Robert A. Heinlein, <em>The Star Beast</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from The Star Beast, written from memory: John Thomas, Betty, Lummox, Dr. Ftaeml and Greenberg. The ship that takes Lummox home, its crews and its cargo are invented for the examples. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's three paragraphs and their points.  The second paragraph now describes the type system instead of the specialized types themselves, since bytes, bit vectors and specialized arrays are covered in Chapters 1.7 and 1.25; a fourth paragraph introduces the chapter's language. -->

Besides the data types we've already seen---strings, integers, floats, complex numbers, vectors, arrays, lists, first-class functions, structs and CLOS classes---Common Lisp has a diverse set of specialized types to serve almost every need, and a language for describing them: *type specifiers*, which can say "an integer from 0 to 100", "a vector of double floats", "a list or a string", or "anything that passes this test".

Many of these types have their own functions for working with them, and you've met the most important in Part One.  In this chapter, I'll be covering the type system itself: how to name a type, test for it, check it, declare it to the compiler, and convert between types, and what the compiler does with what you tell it.

Where the ANSI standard falls short of your needs, it provides a mature and rich type definition system.  You can also, if needs must, mercilessly abuse CLOS to define your more complicated, structured types with classes---which also allows you to use generic functions and methods to provide operator overloading for them.

That's what the chapter's language does.  It's called Variorum, after the kind of edition that prints every known variant of a text, with none left out.  Languages in the ML family, like Haskell, OCaml and Rust, describe their data with *algebraic data types*: a type is a fixed set of variants, each with its own fields, and a `match` on a value of that type must handle every variant, or the compiler refuses it.  You'll build the same thing in Lisp, out of CLOS classes with a metaclass of their own, with a `match` that checks at macroexpansion time that every variant is covered.

This chapter contains:

* [Types and Classes](/book/2-06-01-types-classes/)
* [Compound Type Specifiers](/book/2-06-02-compound/)
* [SATISFIES](/book/2-06-03-satisfies/)
* [DEFTYPE](/book/2-06-04-deftype/)
* [SUBTYPEP](/book/2-06-05-subtypep/)
* [Checking Types](/book/2-06-06-checking/)
* [Declaring Types](/book/2-06-07-declaring/)
* [Specialized Arrays](/book/2-06-08-specialized-arrays/)
* [Sets as Lists](/book/2-06-09-sets-lists/)
* [Sets as Bits](/book/2-06-10-sets-bits/)
* [Function Types](/book/2-06-11-function-types/)
* [Classes as Types](/book/2-06-12-classes-as-types/)
* [Operator Overloading](/book/2-06-13-overloading/)
* [Algebraic Data Types](/book/2-06-14-adts/)
* [Variorum: A Language for Data Types](/book/2-06-15-language/)
* [Defining Data Types with CLOS](/book/2-06-16-define-data/)
* [Matching on Variants](/book/2-06-17-match/)
* [Checking Every Case](/book/2-06-18-checking/)
* [What Types Cost](/book/2-06-19-costs/)
* Extra Credit: [Recursive Data Types](/book/2-06-20-recursive/)
* Extra Credit: [What SBCL Infers](/book/2-06-21-inference/)

<ul class="pager">
  <li class="previous"><a href="/book/2-05-21-method-combinations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-01-types-classes/">Next &raquo;</a><li>
</ul>
