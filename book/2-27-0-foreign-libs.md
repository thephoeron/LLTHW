<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.27 has been written as one file per exercise, starting at <code>2-27-00-foreign-libs.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Foreign Libraries in Lisp</li>
</ol>

## Chapter 2.27

# Foreign Libraries in Lisp

> "I was indeed a total stranger in an utterly strange and confusing land... but I do not think, in retrospect, that I would have made my condition worse had I simply blurted out my predicament. I would not have been believed."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged, and the names the chapter's examples take from the book (Alec, Margrethe). -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: the old introduction said the term "Foreign Function Interface" was introduced for Common Lisp, a claim Wikipedia makes and its own talk page disputes, since the ANSI standard defines no FFI; and it said Chapter 2.12's database libraries were foreign, though Postmodern is pure Lisp.  Replaced: cl-collider (it talks to SuperCollider over the network, by OSC, not through an FFI, and needs a SuperCollider server this book can't run in its transcripts), GSLL (unmaintained since 2018, and it fails to load against GSL 2.7 here), and burgled-batteries (unmaintained since 2016) as main subjects; SQLite through the sqlite system, libyaml through cl-yaml, and Python through py4cl2 take their places, and the replaced libraries appear in Extra Credit.  Exercises 2.27.1 to 2.27.16 are regular; 2.27.17 and 2.27.18 are Extra Credit, and build only on this chapter. -->

Like many other languages these days, Lisp allows you to call foreign code libraries, compiled from C or from any language that can present a C interface, as if they were native code.  Lisp implementations were among the first to offer this, and by the early 1990s nearly every Common Lisp implementation had what it called a "foreign function interface", the name most languages now use for it, though each implementation's was its own, since the ANSI standard says nothing about calling foreign code at all.  Today CFFI, the Common Foreign Function Interface, gives you one portable interface on top of all of them.

We have already seen some foreign libraries in action---cl-sdl2 in Chapter 2.25, binding SDL2, SDL2_ttf and SDL2_mixer, with all the care about foreign memory, floating-point traps and threads that working through C took; the database libraries of Chapter 2.12, by contrast, were written entirely in Lisp, speaking PostgreSQL's network protocol themselves.  In this chapter we will be exploring how such bindings work, from CFFI's own functions up, and a variety of libraries available in Quicklisp that bind foreign code, so that you can get a feel for working with Lisp in a diverse ecosystem of code from many different sources---SQLite, the embedded database a great deal of the software you use already has inside it; libyaml, through cl-yaml; and even Python libraries, through a bridge to a Python process of their own.  The chapter's language is a `foreign-requirements` form that declares the foreign libraries an application needs, on each platform, and checks the declaration at macroexpansion time, so that a missing library is found when the program starts, with a clear message, rather than the first time it's called.

This chapter will cover:

* Foreign functions, foreign libraries, and CFFI as the portable layer over each implementation's FFI
* Loading shared libraries, on each platform
* Foreign types, conversions, and foreign memory: who allocates, who frees
* Callbacks: C calling Lisp
* Errors from C: return codes and `errno`
* SQLite, through the `sqlite` system: databases, prepared statements and foreign resources
* YAML, through `cl-yaml` and libyaml
* Threads, floating-point traps and foreign code
* Python libraries, through `py4cl2`, a bridge to a separate Python process
* A small DSL for declaring an application's foreign libraries, with checks at macroexpansion time
* Shipping an application that depends on foreign libraries

## Exercise 2.27.1

**Foreign Code in Lisp**

Calling C's own functions with CFFI, and what happens underneath.

## Exercise 2.27.2

**Loading Libraries**

Shared libraries, their names on each platform, and where CFFI looks for them.

## Exercise 2.27.3

**Types and Conversions**

Integers, floats, strings and pointers, between Lisp and C.

## Exercise 2.27.4

**Foreign Memory**

Allocating, reading, writing and freeing memory C can use.

## Exercise 2.27.5

**Callbacks**

C's `qsort`, sorting with a comparison written in Lisp.

## Exercise 2.27.6

**Errors from C**

Return codes, `errno`, and turning them into Lisp conditions.

## Exercise 2.27.7

**SQLite: Opening a Database**

A database in a file, or in memory, through the `sqlite` system.

## Exercise 2.27.8

**SQLite: Statements**

Prepared statements, parameters, and rows.

## Exercise 2.27.9

**SQLite: Foreign Resources**

Statements and connections as foreign objects, and making sure they're closed.

## Exercise 2.27.10

**YAML through libyaml**

Reading YAML with `cl-yaml`, whose parser is written in C.

## Exercise 2.27.11

**Threads, Traps and Foreign Code**

What C expects of the process it runs in, and what Lisp has to give it.

## Exercise 2.27.12

**A Python Bridge**

`py4cl2`: Python in a process of its own, and Lisp talking to it.

## Exercise 2.27.13

**Python Libraries from Lisp**

Calling Python's standard library, and passing data both ways.

## Exercise 2.27.14

**A Language for Foreign Dependencies**

`foreign-requirements`: the libraries an application needs, on each platform.

## Exercise 2.27.15

**Checking at Macroexpansion Time**

Unknown platforms, missing names and duplicates, caught before anything loads.

## Exercise 2.27.16

**Shipping Foreign Libraries**

What an application needs on a computer that isn't yours.

## Extra Credit Exercise 2.27.17

**Embedding Python**

Calling libpython directly, as burgled-batteries did, and why bridges won.

## Extra Credit Exercise 2.27.18

**Bindings Elsewhere**

cl-collider, GSLL, cl+ssl and others: how they reach their foreign code.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-14-commercial/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-0-ffi/">Next &raquo;</a><li>
</ul>
