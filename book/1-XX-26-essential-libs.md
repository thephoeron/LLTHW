<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.26 has been written as one file per exercise, starting at <code>1-26-00-essential-libraries.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Essential Lisp Libraries</li>
</ol>

## Chapter 1.26

# Essential Lisp Libraries

> "He seeks order, not truth. Suppose truth defies order, will he accept it? Will you? I think not."
> <footer>Robert A. Heinlein, <em>Life-Line</em></footer>

The Common Lisp Standard was finished in 1994, and it hasn't changed since.  That's a strength, because programs from that year still run today.  But nobody had heard of JSON in 1994, hardly anybody had heard of Unicode, and the Standard has nothing to say about them, or about folders, time zones or passwords.

The Lisp community has filled in the gaps with libraries.  A few of them are used so widely that Lispers think of them almost as part of the language, and you'll find them in nearly every serious project.  You've met some already: ASDF, Quicklisp and UIOP in Chapter 1.12, FiveAM in Chapter 1.20, and CL-PPCRE in Chapter 1.21.  In this chapter, you'll meet the rest of the ones that you're most likely to need.

There are thousands more, and no book could cover them all.  So we'll begin with how to choose a library, and how to find your way around one that you've never seen before, and we'll finish with how to use one without being at its mercy.  Those skills will last longer than any list that I could give you.

This chapter will contain exercises on:

* Choosing a Library
* Getting to Know a Library
* Alexandria: Small Conveniences
* Alexandria: Lists and Hash Tables
* Alexandria: Writing Macros
* UIOP: Files and Folders
* UIOP: Running Other Programs
* Dates and Times
* More Dates and Times
* Reading JSON
* Writing JSON
* Encodings with Babel
* Streams in Memory
* Bits, Octets and Hexadecimal
* Digests
* Storing Passwords
* Keeping a Library at Arm's Length
* Putting Them Together

Extra Credit exercises on:

* Serapeum
* Talking to the Web
* Better Random Numbers

## Exercise 1.26.1

**Choosing a Library**

Finding libraries, in Quicklisp and in the community's lists, and judging one before you depend on it: its licence, its tests, how recently it was released, how many other libraries it brings along, and what its documentation leaves out.

## Exercise 1.26.2

**Getting to Know a Library**

Loading a library that you've never seen, and exploring it with the introspection of Chapter 1.24: what it exports, what's documented, where its source code is, and what its tests say that its manual doesn't.

## Exercise 1.26.3

**Alexandria: Small Conveniences**

`ensure-list`, `if-let` and `when-let`, `clamp`, `curry` and `compose`, `last-elt` and `starts-with-subseq`.  Alexandria has only been in Extra Credit exercises so far, so this teaches it from the start.

## Exercise 1.26.4

**Alexandria: Lists and Hash Tables**

`plist-hash-table`, `hash-table-alist`, `ensure-gethash`, `flatten`, `shuffle` and `map-product`, each compared with the code that it replaces, from Chapters 1.4, 1.5 and 1.14.

## Exercise 1.26.5

**Alexandria: Writing Macros**

`with-gensyms`, `once-only` and `parse-body`, in place of the `gensym`s that you wrote by hand in Exercise 1.11.18.

## Exercise 1.26.6

**UIOP: Files and Folders**

Listing, testing, copying and walking folders, in the same way on every Lisp and every operating system.  UIOP comes with ASDF, and does what the older library `cl-fad` was for.

## Exercise 1.26.7

**UIOP: Running Other Programs**

`run-program`, its output and its exit code, and environment variables.  Why you pass a list of arguments, and never a string that a stranger helped to write.

## Exercise 1.26.8

**Dates and Times**

Timestamps with `local-time`: now, parsing, formatting, and comparing, and what they have over the universal time of the Standard.

## Exercise 1.26.9

**More Dates and Times**

Adding a month, the length of a day, and time zones.  Counterexamples: the 31st of the month, and an hour that happens twice.

## Exercise 1.26.10

**Reading JSON**

`com.inuoe.jzon`: how objects, arrays, `null`, `false` and `[]` turn into Lisp, and why the last three aren't all `NIL`.  Checking data from somebody else before using it.

## Exercise 1.26.11

**Writing JSON**

Turning hash tables, vectors and lists into JSON, and the round trip.  What can't make it.

## Exercise 1.26.12

**Encodings with Babel**

The UTF-8 functions that you wrote in Exercise 1.25.9, done by the `babel` library, with other encodings, and with a choice of what to do about octets that don't make sense.

## Exercise 1.26.13

**Streams in Memory**

`flexi-streams`: reading and writing octets as if they were a file, without one, and changing the encoding in the middle of a stream.  Testing the file format from Chapter 1.25 without touching the disk.

## Exercise 1.26.14

**Bits, Octets and Hexadecimal**

`bit-smasher`, by the author of this book: going from any of bit-vectors, octets, integers and hexadecimal strings to any other, in place of the conversions that you wrote in Chapter 1.25.

## Exercise 1.26.15

**Digests**

`ironclad`: SHA-256 as a fingerprint for a file, and how it differs from the CRC-32 of Exercise 1.25.12.

## Exercise 1.26.16

**Storing Passwords**

Why you never store a password, or even its plain digest, and what to store instead: a salt, and a function that's slow on purpose.  Never invent your own.

## Exercise 1.26.17

**Keeping a Library at Arm's Length**

Putting a library behind a few functions of your own, so that you can replace it.  Testing what you rely on, and pinning versions, so that you know when it changes.

## Exercise 1.26.18

**Putting Them Together**

A small program that uses most of the chapter: it walks a folder, records a digest and a time for each file in a JSON manifest, and later reports what was changed, added or lost.  Built and tested as an ASDF system.

## Extra Credit Exercise 1.26.19

**Serapeum**

A tour of a much larger collection, beyond the hash-table functions of Extra Credit Exercise 1.14.16, and when a bigger toolbox is a bad bargain.

## Extra Credit Exercise 1.26.20

**Talking to the Web**

`dexador`: asking a web server for a page or for JSON, and handling every way that it can fail, with the conditions of Chapter 1.19.

## Extra Credit Exercise 1.26.21

**Better Random Numbers**

`random-state`, for numbers that you can repeat from a seed, on any Lisp, and `ironclad`, for numbers that nobody can guess.  Why a game and a password need different kinds, and why the Standard's `random` is neither.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-21-disassemble/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-27-logic-and-more-math/">Next &raquo;</a><li>
</ul>
