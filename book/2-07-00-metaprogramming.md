<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Metaprogramming</li>
</ol>

## Chapter 2.7

# Metaprogramming

> "One man's 'magic' is another man's engineering.  'Supernatural' is a null word."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Lazarus Long, and Minerva, the computer), have not been checked against it. -->

*Metaprogramming* is writing programs that write programs.  In most languages it's a specialist's tool, with its own syntax, its own templates, and its own rules about what can and can't be generated.  In Lisp, it's ordinary programming, because Lisp code is Lisp data: a program is a list, and a function that builds lists can build programs.  You've been doing it since Chapter 1.11, with `defmacro`, and every chapter of Part Two so far has built a language out of macros that write the code for it.

This chapter looks at metaprogramming as a frame of its own, and at the rest of the machinery: when macros run and in what environment, how to keep them hygienic by hand, macros that write macros, local macros and symbol macros, compiler macros that rewrite calls for speed, `eval-when` for code the compiler needs, reader macros that change the syntax itself, kept safe in named readtables, and code walking, which is where metaprogramming gets hard.  What looks like magic from the outside is engineering once you can see the expansion, and `macroexpand` is always there to show it.

The chapter's language is called Grimoire, after a magician's book of spells, since one man's magic is another man's engineering.  Its spells are *rewrite rules*: patterns that describe a piece of code, and templates that say what to put in its place.  A `with-rewrites` form applies the rules to the code inside it before it's compiled, simplifying arithmetic for Minerva's calculations, and refuses rules that could never work or would never stop.  It's a small optimizing compiler, written as data, and the same idea, on a larger scale, is how compilers, term-rewriting systems and computer algebra work.

This chapter contains:

* [Programs That Write Programs](/book/2-07-01-programs/)
* [Macroexpansion Time](/book/2-07-02-expansion-time/)
* [Hygiene by Hand](/book/2-07-03-hygiene/)
* [Macro Lambda Lists](/book/2-07-04-lambda-lists/)
* [Macros That Write Macros](/book/2-07-05-macros-writing-macros/)
* [MACROLET](/book/2-07-06-macrolet/)
* [SYMBOL-MACROLET](/book/2-07-07-symbol-macrolet/)
* [EVAL-WHEN](/book/2-07-08-eval-when/)
* [Compiler Macros](/book/2-07-09-compiler-macros/)
* [Functions, Macros, Inline Functions and Compiler Macros](/book/2-07-10-choosing/)
* [Reader Macros](/book/2-07-11-reader-macros/)
* [Named Readtables](/book/2-07-12-named-readtables/)
* [Environments](/book/2-07-13-environments/)
* [Code Walking](/book/2-07-14-code-walking/)
* [Grimoire: A Language of Rewrite Rules](/book/2-07-15-rewrite-language/)
* [Matching Patterns](/book/2-07-16-matching/)
* [Rewriting Code](/book/2-07-17-rewriting/)
* [Checking Rules](/book/2-07-18-checking/)
* [What Metaprogramming Costs](/book/2-07-19-costs/)
* Extra Credit: [Backquote, Implemented](/book/2-07-20-backquote/)
* Extra Credit: [Computing at Compile Time](/book/2-07-21-compile-time/)

<ul class="pager">
  <li class="previous"><a href="/book/2-06-21-inference/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-01-programs/">Next &raquo;</a><li>
</ul>
