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

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: the old introduction said the term "Foreign Function Interface" was introduced for Common Lisp, a claim Wikipedia makes and its own talk page disputes, since the ANSI standard defines no FFI; and it said Chapter 2.13's database libraries were foreign, though Postmodern is pure Lisp.  Replaced: cl-collider (it talks to SuperCollider over the network, by OSC, not through an FFI, and needs a SuperCollider server this book can't run in its transcripts), GSLL (unmaintained since 2018, and it fails to load against GSL 2.7 here), and burgled-batteries (unmaintained since 2016) as main subjects; SQLite through the sqlite system, libyaml through cl-yaml, and Python through py4cl2 take their places, and the replaced libraries appear in Extra Credit.  Exercises 2.27.1 to 2.27.16 are regular; 2.27.17 and 2.27.18 are Extra Credit, and build only on this chapter. -->

Like many other languages these days, Lisp allows you to call foreign code libraries, compiled from C or from any language that can present a C interface, as if they were native code.  Lisp implementations were among the first to offer this, and by the early 1990s nearly every Common Lisp implementation had what it called a "foreign function interface", the name most languages now use for it, though each implementation's was its own, since the ANSI standard says nothing about calling foreign code at all.  Today CFFI, the Common Foreign Function Interface, gives you one portable interface on top of all of them.

The database libraries of Chapter 2.13 were written entirely in Lisp, speaking PostgreSQL's network protocol themselves; many other libraries in Quicklisp aren't, and bind code written in C, with all the care about foreign memory, floating-point traps and threads that working through C takes.  In this chapter we will be exploring how such bindings work, from CFFI's own functions up, and a variety of libraries available in Quicklisp that bind foreign code, so that you can get a feel for working with Lisp in a diverse ecosystem of code from many different sources---SQLite, the embedded database a great deal of the software you use already has inside it; libyaml, through cl-yaml; and even Python libraries, through a bridge to a Python process of their own.  The chapter's language is called Bonafides, from the Latin for "in good faith", and the word for whatever a stranger can show you to prove who they are.  It has a `foreign-requirements` form that declares the foreign libraries an application needs, on each platform, and checks the declaration at macroexpansion time, so that a missing library is found when the program starts, with a clear message, rather than the first time it's called.

This chapter contains:

* [Foreign Code in Lisp](/book/2-27-01-foreign-code/)
* [Loading Libraries](/book/2-27-02-loading/)
* [Types and Conversions](/book/2-27-03-types/)
* [Foreign Memory](/book/2-27-04-memory/)
* [Callbacks](/book/2-27-05-callbacks/)
* [Errors from C](/book/2-27-06-errors/)
* [SQLite: Opening a Database](/book/2-27-07-sqlite-open/)
* [SQLite: Statements](/book/2-27-08-sqlite-statements/)
* [SQLite: Foreign Resources](/book/2-27-09-sqlite-resources/)
* [YAML through libyaml](/book/2-27-10-yaml/)
* [Threads, Traps and Foreign Code](/book/2-27-11-traps/)
* [A Python Bridge](/book/2-27-12-python/)
* [Python Libraries from Lisp](/book/2-27-13-python-libraries/)
* [Bonafides: A Language for Foreign Dependencies](/book/2-27-14-language/)
* [Checking at Macroexpansion Time](/book/2-27-15-checking/)
* [Shipping Foreign Libraries](/book/2-27-16-shipping/)
* Extra Credit: [Embedding Python](/book/2-27-17-embedding/)
* Extra Credit: [Bindings Elsewhere](/book/2-27-18-elsewhere/)

<ul class="pager">
  <li class="previous"><a href="/book/2-26-14-commercial/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-01-foreign-code/">Next &raquo;</a><li>
</ul>
