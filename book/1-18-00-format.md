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

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude stopped this quotation after its first sentence.  The passage goes on for two more.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- To be verified by the author (2026-12-12): this epigraph's wording was taken from a quote collection, not checked against the novel; in the novel the passage continues for two more sentences, which you may want to add from your copy. Also unverified are the example names taken from the novel: the twins Tom and Pat (and their surname, Bartlett), the ship Lewis and Clark, and the Long Range Foundation. -->

You got a small taste of `format` in Exercises 1.2.12 and 1.2.13, but that barely scratched the surface of what it can do.  Like the `loop` macro you met in Chapter 1.16, `format` has its detractors among Lispers---but it's so powerful and so concise that it's worth getting to know, however scary a control string might look at first.

A control string is a small program in its own right.  Its directives can pad and align text, print numbers in words, Roman numerals, money and scientific notation, choose between alternatives, loop over lists, skip arguments, call your own functions, and lay text out to fit the width of a page.  The syntax of control strings is a full Domain-Specific Language for producing text---and it's built into Common Lisp, so you get it for free.  You'll learn to write Domain-Specific Languages of your own in Chapter 1.29.

You already know the basics, and you now know enough Lisp---streams from Chapter 1.2, fill pointers from Chapter 1.7, lambda lists from Chapter 1.9, and iteration from Chapters 1.16 and 1.17---to use every directive `format` has.  The ANSI Standard specifies most of them exactly, but it leaves a few details to each implementation; where it does, this chapter says so, and shows you how to write control strings whose output you can count on.

This chapter contains:

* [The FORMAT Function, Revisited](/book/1-18-01-format-revisited/)
* [Destinations](/book/1-18-02-destinations/)
* [Prefix Parameters](/book/1-18-03-prefix-parameters/)
* [The Colon and At-Sign Modifiers](/book/1-18-04-modifiers/)
* [Consuming and Non-Consuming Directives](/book/1-18-05-consuming/)
* [Characters](/book/1-18-06-characters/)
* [Newlines, Fresh Lines, and Tildes](/book/1-18-07-newlines/)
* [Padding the Printer Directives](/book/1-18-08-printer-padding/)
* [Unprintable Objects](/book/1-18-09-unprintable-objects/)
* [Integers](/book/1-18-10-integers/)
* [Numbers in Words and Roman Numerals](/book/1-18-11-words-roman/)
* [Floating-Point Numbers](/book/1-18-12-floating-point/)
* [Money](/book/1-18-13-money/)
* [Plurals](/book/1-18-14-plurals/)
* [Case Conversion](/book/1-18-15-case-conversion/)
* [Tabulation](/book/1-18-16-tabulation/)
* [Justification](/book/1-18-17-justification/)
* [Skipping and Backing Up](/book/1-18-18-skipping/)
* [Conditionals](/book/1-18-19-conditionals/)
* [Iteration](/book/1-18-20-iteration/)
* [Escaping Early](/book/1-18-21-escaping-early/)
* [Recursive Processing](/book/1-18-22-recursive-processing/)
* [Tilde-Newline](/book/1-18-23-tilde-newline/)
* [Function Calls](/book/1-18-24-function-calls/)
* [Pretty-Printing Basics](/book/1-18-25-pretty-printing/)
* [Compiling Control Strings](/book/1-18-26-formatter/)
* [Format Style](/book/1-18-27-format-style/)
* Extra Credit: [Advanced Pretty-Printing](/book/1-18-28-advanced-pretty-printing/)

<ul class="pager">
  <li class="previous"><a href="/book/1-17-24-iter-expansion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-01-format-revisited/">Next &raquo;</a><li>
</ul>
