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

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged.  Also to be checked (2026-12-25): the names of the New Frontiers, Captain King, Lazarus, Mary, Zaccur and Eleanor in Exercise 2.26.15, taken from memory. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: the old introduction gave sizes (over 80 MB for an SBCL executable, under 1 MB for a commercial one) that couldn't be checked here; SBCL 2.6.11's own core is about 35 MB, and the commercial figure is left out.  The tree-shaker works on the libraries an application loads, not on SBCL itself, whose internals aren't safe to prune from outside.  This chapter is Extra Credit, and builds on Chapter 1.23, which is also Extra Credit.  Exercises 2.26.1 to 2.26.12 are regular within it; 2.26.13 to 2.26.16 are Extra Credit, and build only on this chapter; the last two were added on 2026-12-25, and 2.26.16 uses internals of SBCL 2.6.11. -->

You've probably noticed in Chapter 1.23, when you built executables of your Lisp programs to distribute or share, that their size on your file system was somewhat larger than you expected---tens of megabytes even for a simple command-line application, and more with every library it loaded.  If you were to deliver this same Lisp application with a commercial implementation of ANSI Common Lisp, however, such as LispWorks with its `deliver` function, you would usually get a much smaller application.  What gives, right?  That's a pretty big discrepancy!

As it turns out, whenever you save a Common Lisp environment to an executable, you're saving *everything*.  The entire Lisp language, the compiler, the REPL, the debugger, all the packages you've loaded in as dependencies, and your application itself.  The commercial Lisps do this too---only they don't stop there, like the open-source implementations of Common Lisp---they then "shake the tree" of your Lisp application, to prune the functions, symbols, classes and packages it never uses from the final executable.  Your final executable then only contains the subset of Lisp needed to run your program, and leaves out everything else.

There are pros and cons to both approaches.  Many Lispers consider shipping the full Common Lisp environment with each instance of the application to be a feature---after all, you can embed a Swank or Slynk server into every app, and work with the live instance on the target platform, debugging and testing as it continues working, as Chapter 2.11 did.  You can also provide a Lisp REPL to your users and let them customize everything in your program to their liking.

Commercial Lisps take a more traditional approach, and provide a clear separation between developers and users.  So their binaries are stripped of everything that a user, in their view, should not have access to.

Whether or not you care about providing your users the full power of Common Lisp as a part of the application run-time, writing a tree-shaker is an interesting exercise, and may give you a deeper understanding of Lisp's implementation and execution on the machine level, and of what the garbage collector actually does.  In principle, a tree-shaker is simple: decide what the application can reach, cut every link to everything else, and let the garbage collector take it away.  In practice, the hard part is the first step, since a Lisp program can reach code in ways no walk over its compiled code can see.  The best-known tree-shaker for SBCL was written by [Juho Snellman](http://jsnell.iki.fi/blog/archive/2005-07-06.html) in 2005, and Burton Samograd later published [a more recent one](https://gist.github.com/burtonsamograd/f08f561264ff94391300); SBCL has changed considerably since both, so this chapter writes its own, for the libraries an application loads rather than for SBCL itself, and measures what it gains.  The chapter's language is called Windfall, for whatever comes down when you shake the tree.  It has a `shake` form that states the roots of an application and what to keep, checked at macroexpansion time.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 1.23, <em>Command-Line Utilities</em>, which is also Extra Credit, and on saving images, from Exercise 1.23.11.  Everything it does to an image, it does in a separate SBCL process, so the image you're working in is never damaged.</p>
</div>

This chapter contains:

* [Shaking Trees vs. Stripping Binaries](/book/2-26-01-stripping/)
* [Measuring Images](/book/2-26-02-measuring/)
* [Roots and Reachability](/book/2-26-03-roots/)
* [Code-Walking](/book/2-26-04-walking/)
* [More Code-Walking](/book/2-26-05-more-walking/)
* [Pruning Trees](/book/2-26-06-pruning/)
* [Unnecessary Run-Time Packages](/book/2-26-07-packages/)
* [Full Garbage Collection](/book/2-26-08-gc/)
* [Disabling the Debugger](/book/2-26-09-debugger/)
* [NUKE-LISP-AND-DIE](/book/2-26-10-nuke/)
* [Windfall: A Language for Shaking](/book/2-26-11-language/)
* [Packaging the Tree-Shaker](/book/2-26-12-packaging/)
* Extra Credit: [Shaking a Bigger Program](/book/2-26-13-engine/)
* Extra Credit: [What Commercial Lisps Do](/book/2-26-14-commercial/)
* Extra Credit: [Letting the Collector Decide](/book/2-26-15-collector/)
* Extra Credit: [What SBCL Remembers](/book/2-26-16-remembers/)

<ul class="pager">
  <li class="previous"><a href="/book/2-25-20-screenshots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-01-stripping/">Next &raquo;</a><li>
</ul>
