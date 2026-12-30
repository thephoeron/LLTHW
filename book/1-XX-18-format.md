<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-12):</strong> Chapter 1.18 has been written as one file per exercise, starting at <code>1-18-00-format.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Format Strings</li>
</ol>

## Chapter 1.18

# Format Strings

> "Serendipity means that you dig for worms and strike gold."
> <footer>Robert A. Heinlein, <em>Time for the Stars</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph's wording was taken from a quote collection, not checked against the novel. In the novel the passage continues for two more sentences; add them from your copy if you want the full passage. Example names may come from the novel (Tom and Pat Bartlett), checked against the novel when the chapter is drafted. -->

<!-- Outline revised on 2026-12-12 against the FORMAT directives in CLHS 22.3. Conservative rules for this chapter: claim only what the Standard specifies; wherever the Standard says implementation-dependent, implementation-defined or "free to", say so and build no exercise on the specific result; layout and pretty-printing examples use a destination of NIL and bind *PRINT-PRETTY* and *PRINT-RIGHT-MARGIN* explicitly; floating-point examples give explicit parameters and avoid rounding ties. Printing objects readably (*PRINT-READABLY*, PRINT-NOT-READABLE, #< and READER-ERROR, PRINT-UNREADABLE-OBJECT) is out of scope for this chapter. -->

You got a small taste of `format` in Exercises 1.2.12 and 1.2.13, but that barely scratched the surface of what it can do.  Like the `loop` macro you met in Chapter 1.16, `format` has its detractors among Lispers---but it's so powerful and so concise that it's worth getting to know, however scary a control string might look at first.

A control string is a small program in its own right.  Its directives can pad and align text, print numbers in words, Roman numerals, money and scientific notation, choose between alternatives, loop over lists, skip arguments, call your own functions, and lay text out to fit the width of a page.  The syntax of control strings is a full Domain-Specific Language for producing text---and it's built into Common Lisp, so you get it for free.  You'll learn to write Domain-Specific Languages of your own in Chapter 1.29.

You already know the basics, and you now know enough Lisp---streams from Chapter 1.2, fill pointers from Chapter 1.7, lambda lists from Chapter 1.9, and iteration from Chapters 1.16 and 1.17---to use every directive `format` has.

This chapter will contain exercises on:

* The `FORMAT` Function, Revisited
* Destinations
* Prefix Parameters
* The Colon and At-Sign Modifiers
* Consuming and Non-Consuming Directives
* Characters
* Newlines, Fresh Lines, and Tildes
* Padding the Printer Directives
* Unprintable Objects
* Integers
* Numbers in Words and Roman Numerals
* Floating-Point Numbers
* Money
* Plurals
* Case Conversion
* Tabulation
* Justification
* Skipping and Backing Up
* Conditionals
* Iteration
* Escaping Early
* Recursive Processing
* Tilde-Newline
* Function Calls
* Pretty-Printing Basics
* Compiling Control Strings
* Format Style

Extra Credit exercises on:

* Advanced Pretty-Printing

## Exercise 1.18.1

**The `FORMAT` Function, Revisited**

A review of Exercises 1.2.12 and 1.2.13: the destination, the control string, and the arguments; directives and directive characters; `~A`, `~S` and `~W`, and how they relate to `princ`, `prin1` and `write`; the return value of `format` for each kind of destination.

## Exercise 1.18.2

**Destinations**

A destination of `nil` returns a new string; `t` writes to `*standard-output*`; a stream writes to that stream, pointing back to streams and `with-output-to-string` in Exercise 1.2.15; a string with a fill pointer has the output appended to it, pointing back to fill pointers in Exercise 1.7.5.

## Exercise 1.18.3

**Prefix Parameters**

Directives that take prefix parameters, separated by commas; omitting a parameter to keep its default; character parameters written with a single quote, as in `'*`; the `V` parameter, which takes its value from the next argument; the `#` parameter, which stands for the number of arguments left.

## Exercise 1.18.4

**The Colon and At-Sign Modifiers**

The colon modifier, the at-sign modifier, and both together, and where they go in a directive; how the same modifier means different things to different directives, shown with `~R` and `~D`.

## Exercise 1.18.5

**Consuming and Non-Consuming Directives**

Directives that consume an argument and directives that don't; what the Standard says about too few arguments and leaving arguments unused; the arguments a directive consumes for its `V` and `#` parameters.

## Exercise 1.18.6

**Characters**

`~C` for a character argument; `~:C` for spelling out characters that don't print, such as `#\Space`; `~@C` for printing a character the way the reader would read it, as `#\a`; `~:@C`, whose extra output the Standard leaves to the implementation.

## Exercise 1.18.7

**Newlines, Fresh Lines, and Tildes**

`~n%`, `~n&` and `~n~` with a count, building on Exercise 1.2.13; `~&` with a count prints one fewer newline when it's already at the start of a line.  `~|` for a page separator, described in prose only, because how the page character shows up depends on where you print it.

## Exercise 1.18.8

**Padding the Printer Directives**

The full parameters of `~A` and `~S`: `mincol`, `colinc`, `minpad` and `padchar`; padding on the left with the at-sign modifier; `~:A` and `~:S` printing `nil` as `()`; `~W` with the colon and at-sign modifiers binding the printer variables that control pretty and unabbreviated printing.

## Exercise 1.18.9

**Unprintable Objects**

What `~A`, `~S` and `~W` do with objects that have no standard printed syntax, such as hash tables, readtables, packages, streams, and functions; padding them like any other argument.  The printed form of these objects depends on the implementation, so the exercise shows the output from one implementation and says yours will look different.

## Exercise 1.18.10

**Integers**

`~D`, `~B`, `~O` and `~X` with `mincol` and `padchar`; `~:D` for grouping digits with a comma, and the `commachar` and `comma-interval` parameters; `~@D` for always printing the sign; what these directives do with an argument that isn't an integer.

## Exercise 1.18.11

**Numbers in Words and Roman Numerals**

`~R` with a radix and padding, building on Exercise 1.2.13; `~R` for cardinal numbers and `~:R` for ordinal numbers; `~@R` for Roman numerals and `~:@R` for old Roman numerals; examples use only values whose output the Standard determines.

## Exercise 1.18.12

**Floating-Point Numbers**

`~F` for fixed-format, `~E` for exponential, and `~G` for general floating-point output, always with explicit width and digit parameters; the overflow and pad characters; the at-sign modifier for the sign; why examples avoid values halfway between two printed results, which the Standard lets an implementation round either way.

## Exercise 1.18.13

**Money**

`~$` for monetary amounts: the digits after the decimal point, the minimum digits before it, the minimum width and padding; the colon and at-sign modifiers for the sign.

## Exercise 1.18.14

**Plurals**

`~P` for adding an *s*; `~:P` for reusing the previous argument; `~@P` and `~:@P` for *y* and *ies*.

## Exercise 1.18.15

**Case Conversion**

`~(` and `~)` for lowercase; the colon modifier for capitalizing every word, the at-sign modifier for capitalizing only the first word, and both together for uppercase; combining case conversion with `~R`.

## Exercise 1.18.16

**Tabulation**

`~T` for moving to a column, and `~@T` for moving relative to the current position; why examples use a destination of `nil`, where the column is always known; laying out a small table.

## Exercise 1.18.17

**Justification**

`~<` and `~>` for justifying text within a field; `~;` for separating segments; spreading segments out, and the colon and at-sign modifiers for padding before and after them; `~:;` for text that goes on a new line when it won't fit, as in a list of words wrapped to a width.

## Exercise 1.18.18

**Skipping and Backing Up**

`~*` for skipping arguments; `~:*` for backing up to reuse an argument; `~@*` for jumping to an argument by its position.

## Exercise 1.18.19

**Conditionals**

`~[`, `~;` and `~]` for choosing a clause by number, with `~:;` for a default clause; `~:[` for choosing between a false clause and a true one; `~@[` for printing a clause only when the argument is true; `~#[` for choosing by the number of arguments left.  Pointing back to conditionals in Chapter 1.13.

## Exercise 1.18.20

**Iteration**

`~{` and `~}` for iterating over a list; `~:{` for iterating over a list of sublists; `~@{` for iterating over the remaining arguments; `~:@{` for iterating over the remaining arguments as sublists; the prefix parameter that limits the number of iterations, and `~:}` for running the body at least once.  Pointing back to iteration with `loop` and Iterate in Chapters 1.16 and 1.17.

## Exercise 1.18.21

**Escaping Early**

`~^` for stopping when there are no arguments left, as in a comma-separated list; `~^` inside iteration, conditionals and justification; `~:^` for stopping a `~:{` iteration at its last sublist.

## Exercise 1.18.22

**Recursive Processing**

`~?` for processing a control string and its own list of arguments, taken from the arguments; `~@?` for a control string that uses the remaining arguments directly.

## Exercise 1.18.23

**Tilde-Newline**

A tilde at the end of a line, for splitting a long control string across lines; `~:Newline` for keeping the whitespace that follows; `~@Newline` for keeping the newline itself.

## Exercise 1.18.24

**Function Calls**

`~/` for calling a function of your own from a control string; the arguments that function receives---the stream, the argument, whether the colon and at-sign modifiers were given, and any prefix parameters---and how to write its lambda list, pointing back to Chapter 1.9; naming the function with its package, and the `common-lisp-user` default when no package is given.

## Exercise 1.18.25

**Pretty-Printing Basics**

`~<` and `~:>` for a logical block; `~_` for a conditional newline, which breaks the line only when the block won't fit; `~I` for setting the indentation; binding `*print-pretty*` and `*print-right-margin*` so the output doesn't depend on your implementation's defaults.

## Exercise 1.18.26

**Compiling Control Strings**

`formatter` for turning a control string into a function, pointing back to funcallable objects in Chapter 1.9; passing that function to `format` in place of a control string, and calling it directly on a stream and arguments.

## Exercise 1.18.27

**Format Style**

When to use `format`, and when `princ`, `write-string` or `write-line` are simpler; writing directive characters in a consistent case; breaking a long control string with Tilde-Newline; reusing a control string through a named function made with `formatter`; moving logic out of deeply nested `~[` and `~{` directives and into Lisp code.

## Extra Credit Exercise 1.18.28

**Advanced Pretty-Printing**

Building on Exercises 1.18.24 and 1.18.25: the fill and miser conditional newlines, `~:_` and `~@_`, and the mandatory newline `~:@_`; `~:I` for indenting relative to the current position; `~:T` for tabulation within a logical block; closing a logical block with `~:@>` to insert a fill-style newline after each group of blanks; calling `pprint-linear`, `pprint-fill` and `pprint-tabular` from a control string with `~/`.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-24-iter-expansion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-29-dsl/">Next &raquo;</a><li>
</ul>
