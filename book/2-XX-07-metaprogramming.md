<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.7 has been written as one file per exercise, starting at <code>2-07-00-metaprogramming.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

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

The chapter's language is a language of *rewrite rules*: patterns that describe a piece of code, and templates that say what to put in its place.  A `with-rewrites` form applies the rules to the code inside it before it's compiled, simplifying arithmetic for Minerva's calculations, and refuses rules that could never work or would never stop.  It's a small optimizing compiler, written as data, and the same idea, on a larger scale, is how compilers, term-rewriting systems and computer algebra work.

This chapter will contain exercises on:

* Programs That Write Programs
* Macroexpansion Time
* Hygiene by Hand
* Macro Lambda Lists
* Macros That Write Macros
* MACROLET
* SYMBOL-MACROLET
* EVAL-WHEN
* Compiler Macros
* Functions, Macros, Inline Functions and Compiler Macros
* Reader Macros
* Named Readtables
* Environments
* Code Walking
* A Language of Rewrite Rules
* Matching Patterns
* Rewriting Code
* Checking Rules
* What Metaprogramming Costs

Extra Credit exercises on:

* Backquote, Implemented
* Computing at Compile Time

## Exercise 2.7.1

**Programs That Write Programs**

Code as data: building a function's definition as a list, then `eval` to run it and `compile` to compile it.  Why `eval` is rarely the right tool, and why macros, which run while the program is compiled, usually are.

## Exercise 2.7.2

**Macroexpansion Time**

When a macro's expander runs: once per use, at compile time or when the REPL evaluates a form, before the program it writes runs.  `macroexpand-1` and `macroexpand`, and why an expander that counts its calls or prints shows that it can run more often, or less often, than you expect.

## Exercise 2.7.3

**Hygiene by Hand**

The two ways a macro can capture names, from Exercise 1.11.18, and the tools against them: `gensym`, and Alexandria's `with-gensyms` and `once-only`.  A `with-timing` macro written three times, until it's safe.

## Exercise 2.7.4

**Macro Lambda Lists**

What a macro's lambda list can do that a function's can't: destructuring nested lists, `&body` for code, `&whole` for the whole form, and `&environment` for the lexical environment the macro is expanded in.  A `do-pairs` loop macro that destructures its arguments.

## Exercise 2.7.5

**Macros That Write Macros**

A macro whose expansion defines more macros, and nested backquote, with its `,',name` idiom for a value that has to survive two expansions.  Writing a family of similar macros with one macro, and why the style guide in Exercise 1.1.7 only allows it when the family is worth it.

## Exercise 2.7.6

**MACROLET**

Local macros, visible only inside one form: removing repetition inside a single function, and the rule that a local macro's expander can't see the local variables around it.

## Exercise 2.7.7

**SYMBOL-MACROLET**

Symbols that expand into forms: aliases for places that `setf` and `incf` work through, from Exercise 1.11.19, used locally with `symbol-macrolet`, and how `with-slots` is built on them.

## Exercise 2.7.8

**EVAL-WHEN**

Code that the compiler needs while it compiles: helper functions for macros, and constants their expansions use.  The three situations of `eval-when`, `:compile-toplevel`, `:load-toplevel` and `:execute`, and the errors you get when a macro's helper isn't defined at compile time.

## Exercise 2.7.9

**Compiler Macros**

`define-compiler-macro`, which rewrites calls to a function at compile time when it can do better, and declines by returning the call unchanged.  A `power` function whose calls with a constant exponent are unrolled into multiplications, and why a compiler macro must never change what a call means.

## Exercise 2.7.10

**Functions, Macros, Inline Functions and Compiler Macros**

Four ways to make a call fast or flexible, compared: an ordinary function, an inline function, a macro and a compiler macro, with what each gives up.  Choosing between them for Minerva's unit conversions.

## Exercise 2.7.11

**Reader Macros**

Changing what the reader does with a character: `set-macro-character` and `set-dispatch-macro-character`, a `#[...]` syntax for ranges, and why changing the standard readtable is undefined.

## Exercise 2.7.12

**Named Readtables**

Keeping new syntax in a readtable of its own with the named-readtables library: `defreadtable`, `in-readtable`, and merging the standard syntax with yours, so that a file can choose its syntax and every other file is unaffected.

## Exercise 2.7.13

**Environments**

The lexical environment a macro is expanded in, through `&environment`: `macroexpand` with it, to expand local macros correctly, and `constantp` with it, to tell whether an argument is a constant.  A macro that does more work at compile time when it's given a constant.

## Exercise 2.7.14

**Code Walking**

Walking the code inside a macro: why a simple tree walk gets quoted data, local functions and special forms wrong, and how expanding every macro first, with the trivial-macroexpand-all library, leaves only the special operators to understand.  Finding every variable a body assigns to.

## Exercise 2.7.15

**A Language of Rewrite Rules**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: a rule is a pattern and a template, written as Lisp forms, with pattern variables marked by a `?`, like `((+ ?x 0) ?x)`.  The arithmetic simplifications Minerva needs, written as rules.

## Exercise 2.7.16

**Matching Patterns**

A function that matches a pattern against a form and returns the bindings of its pattern variables, and one that fills a template from the bindings.  Both written as ordinary recursive functions on lists, which is all a pattern matcher needs to be.

## Exercise 2.7.17

**Rewriting Code**

A `with-rewrites` macro that applies a set of rules to its body, from the leaves up, again and again until nothing changes, and compiles the result.  `macroexpand-1` on it, to see Minerva's formulas simplified before the compiler ever sees them, and why it leaves quoted data alone.

## Exercise 2.7.18

**Checking Rules**

Paradigm-Oriented Programming for metaprogramming: the macro refuses a rule whose template uses a variable its pattern doesn't bind, and a rule whose result its own pattern would match again, which could rewrite forever, with an error at macroexpansion time that names the rule.

## Exercise 2.7.19

**What Metaprogramming Costs**

The price of code that writes code: errors that point at expansions instead of what you wrote, debuggers and profilers that show generated code, and more for the next reader to learn.  When a function is enough, when a macro is worth it, and how the languages of Part Two drew that line.

## Extra Credit Exercise 2.7.20

**Backquote, Implemented**

Backquote as a macro of your own: a `quasi` macro that turns a template with `unquote` and `unquote-splicing` forms into the `list`, `cons` and `append` calls that build it.  Why the reader's backquote syntax is implementation-specific, and nesting left out.

## Extra Credit Exercise 2.7.21

**Computing at Compile Time**

Moving work from run time to compile time: a lookup table built by a macro, `load-time-value` for a value computed once when the code is loaded, and `#.` to evaluate at read time.  Which of the three to use, and the dangers of `#.` in files that others read.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-21-inference/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-08-series/">Next &raquo;</a><li>
</ul>
