<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.26 has been written as one file per exercise, starting at <code>2-26-00-tree-shaker.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Extra Credit: Write a Tree-Shaker</li>
</ol>

## Chapter 2.26 --- Extra Credit

# Write a Tree-Shaker

> "Whatever the answers are, here's one monkey that's going to keep on climbing, and looking around him to see what he can see, as long as the tree holds out."
> <footer>Robert A. Heinlein, <em>Methuselah's Children</em></footer>

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: the old introduction gave sizes (over 80 MB for an SBCL executable, under 1 MB for a commercial one) that couldn't be checked here; SBCL 2.6.11's own core is about 35 MB, and the commercial figure is left out.  The tree-shaker works on the libraries an application loads, not on SBCL itself, whose internals aren't safe to prune from outside.  This chapter is Extra Credit, and builds on Chapter 1.23, which is also Extra Credit.  Exercises 2.26.1 to 2.26.12 are regular within it; 2.26.13 and 2.26.14 are Extra Credit, and build only on this chapter. -->

You've probably noticed in Chapter 1.23, when you built executables of your Lisp programs to distribute or share, that their size on your file system was somewhat larger than you expected---tens of megabytes even for a simple command-line application, and more with every library it loaded.  If you were to deliver this same Lisp application with a commercial implementation of ANSI Common Lisp, however, such as LispWorks with its `deliver` function, you would usually get a much smaller application.  What gives, right?  That's a pretty big discrepancy!

As it turns out, whenever you save a Common Lisp environment to an executable, you're saving *everything*.  The entire Lisp language, the compiler, the REPL, the debugger, all the packages you've loaded in as dependencies, and your application itself.  The commercial Lisps do this too---only they don't stop there, like the open-source implementations of Common Lisp---they then "shake the tree" of your Lisp application, to prune the functions, symbols, classes and packages it never uses from the final executable.  Your final executable then only contains the subset of Lisp needed to run your program, and leaves out everything else.

There are pros and cons to both approaches.  Many Lispers consider shipping the full Common Lisp environment with each instance of the application to be a feature---after all, you can embed a Swank or Slynk server into every app, and work with the live instance on the target platform, debugging and testing as it continues working, as Chapter 2.11 did.  You can also provide a Lisp REPL to your users and let them customize everything in your program to their liking.

Commercial Lisps take a more traditional approach, and provide a clear separation between developers and users.  So their binaries are stripped of everything that a user, in their view, should not have access to.

Whether or not you care about providing your users the full power of Common Lisp as a part of the application run-time, writing a tree-shaker is an interesting exercise, and may give you a deeper understanding of Lisp's implementation and execution on the machine level, and of what the garbage collector actually does.  In principle, a tree-shaker is simple: decide what the application can reach, cut every link to everything else, and let the garbage collector take it away.  In practice, the hard part is the first step, since a Lisp program can reach code in ways no walk over its compiled code can see.  The best-known tree-shaker for SBCL was written by [Juho Snellman](http://jsnell.iki.fi/blog/archive/2005-07-06.html) in 2005, and Burton Samograd later published [a more recent one](https://gist.github.com/burtonsamograd/f08f561264ff94391300); SBCL has changed considerably since both, so this chapter writes its own, for the libraries an application loads rather than for SBCL itself, and measures what it gains.  The chapter's language is a `shake` form that states the roots of an application and what to keep, checked at macroexpansion time.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 1.23, <em>Command-Line Utilities</em>, which is also Extra Credit, and on saving images, from Exercise 1.23.11.  Everything it does to an image, it does in a separate SBCL process, so the image you're working in is never damaged.</p>
</div>

This chapter will cover:

* What's in a saved image, and why stripping an executable doesn't make it smaller
* Running a separate SBCL from Lisp, to build and measure images
* Roots, reachability and the garbage collector, with weak pointers
* Walking compiled code to find the functions an application can reach, and what such a walk misses
* Pruning functions, classes, methods and whole packages, and the hooks libraries leave behind
* A full garbage collection before saving, and finding out what keeps an object alive
* Errors and the debugger in a shaken image
* A small DSL for tree-shaking, with checks at macroexpansion time
* `nuke-lisp-and-die`, and packaging the tree-shaker as an ASDF system

## Exercise 2.26.1

**Shaking Trees vs. Stripping Binaries**

What's in an image, counted, and why `strip` can't help.

## Exercise 2.26.2

**Measuring Images**

Building images in a separate SBCL, and comparing their sizes.

## Exercise 2.26.3

**Roots and Reachability**

What the garbage collector keeps, shown with weak pointers.

## Exercise 2.26.4

**Code-Walking**

Every function an application's compiled code can reach.

## Exercise 2.26.5

**More Code-Walking**

What a walk over compiled code can't see.

## Exercise 2.26.6

**Pruning Trees**

Removing the functions nothing reaches.

## Exercise 2.26.7

**Unnecessary Run-Time Packages**

Classes, methods, packages and hooks.

## Exercise 2.26.8

**Full Garbage Collection**

Collecting before saving, and finding out what's still alive, and why.

## Exercise 2.26.9

**Disabling the Debugger**

Errors in a shaken image, and a top level that handles them.

## Exercise 2.26.10

**NUKE-LISP-AND-DIE**

Shaking and saving, in one function.

## Exercise 2.26.11

**A Language for Shaking**

`shake`: an application's roots, what to keep, and where to save it, checked at macroexpansion time.

## Exercise 2.26.12

**Packaging the Tree-Shaker**

An ASDF system, and an executable built with it.

## Extra Credit Exercise 2.26.13

**Shaking a Bigger Program**

The text adventure engine of Chapter 2.16, shaken, and what breaks.

## Extra Credit Exercise 2.26.14

**What Commercial Lisps Do**

LispWorks' `deliver` and its levels, next to this chapter's shaker.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-20-screenshots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-27-foreign-libs/">Next &raquo;</a><li>
</ul>
