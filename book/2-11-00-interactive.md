<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Interactive Programming</li>
</ol>

## Chapter 2.11

# Interactive Programming

> "When Mike was installed in Luna, he was pure thinkum, a flexible logic."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude quoted this from memory, and cut it off in the middle of a sentence without marking the cut.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, quoted from memory and cut at the end of a clause, and the names taken from the book (Mannie, Mike, Wyoh, Prof, and Luna's catapult), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Exercises 2.11.1 to 2.11.19 are regular; 2.11.20 and 2.11.21 are Extra Credit, and build only on this chapter. -->

Most programs are written, compiled, run, stopped, changed and run again.  A Lisp program doesn't have to be stopped at all.  You met the live image in Chapter 1.30, where you grew a recipe program at the REPL one definition at a time; this chapter makes that way of working a paradigm of its own.  *Interactive programming* treats a running program as something you talk to: you ask it questions, redefine its functions, change its classes and the objects already made from them, and fix its errors with restarts, all while it keeps running.

The running example is a program that never stops: the schedule of Luna's catapult, which a thread of its own keeps working through, load after load, while you change it from the REPL, as Mannie keeps Mike running while he works on him.  The threads come from Chapter 2.9.  *Live hacking*, fixing a bug in a running program without crashing or restarting it, is the chapter's goal; the term has nothing to do with breaking into other people's software.

Not every change takes effect in a running program, and the chapter is as much about why as how: inlined functions, macros already expanded, redefined structures, closures holding old functions, and threads still running old code.  The chapter's language is called Retcon, which is short for *retroactive continuity*: what a writer does when they change the established facts of a story that's still being told, and expect everyone to carry on as if it had always been that way.  Its `live-patch` form groups the changes of one fix, and checks at macroexpansion time for the kinds of change that a running image would quietly ignore, or as a reader of comic books might put it, for plot holes.

This chapter contains:

* [Interactive Programming](/book/2-11-01-interactive/)
* [A Program That Keeps Running](/book/2-11-02-running/)
* [Connecting from Your Editor](/book/2-11-03-swank/)
* [Redefining a Running Function](/book/2-11-04-redefining/)
* [Old Code That Keeps Running](/book/2-11-05-old-code/)
* [Redefining a Class](/book/2-11-06-redefining-classes/)
* [Updating Old Instances](/book/2-11-07-updating-instances/)
* [Changing an Object's Class](/book/2-11-08-change-class/)
* [Redefining Conditions and Methods](/book/2-11-09-conditions/)
* [Restarts That Fix and Carry On](/book/2-11-10-restarts/)
* [Live Hacking](/book/2-11-11-live-hacking/)
* [Looking Inside a Running Program](/book/2-11-12-looking-inside/)
* [Inlined Functions](/book/2-11-13-inline/)
* [Macros Already Expanded](/book/2-11-14-macros/)
* [Redefined Structures](/book/2-11-15-structures/)
* [Retcon: A Language of Patches](/book/2-11-16-patch-language/)
* [Checking Patches](/book/2-11-17-checking-patches/)
* [Keeping Source and Image in Step](/book/2-11-18-source-and-image/)
* [What Interactive Programming Costs](/book/2-11-19-costs/)
* Extra Credit: [Reloading Files When They Change](/book/2-11-20-reloading/)
* Extra Credit: [Rolling Back a Patch](/book/2-11-21-rolling-back/)

<ul class="pager">
  <li class="previous"><a href="/book/2-10-23-cl-cont/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-01-interactive/">Next &raquo;</a><li>
</ul>
