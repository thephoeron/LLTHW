<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Packaging Lisp Libraries</li>
</ol>

## Chapter 2.29

# Packaging Lisp Libraries

> "A 'critic' is a man who creates nothing and thereby feels qualified to judge the work of creative men. There is logic in this; he is unbiased---he hates all creative people equally."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

Now that you've got a solid grounding in writing, optimizing, debugging and testing your Lisp software, it's time to learn all about packaging your code for the wild---namely with ASDF, to be distributed in the Quicklisp package manager.  You've been using ASDF system files and Quicklisp to manage your projects since Part One, but now it's time to take a closer look at the structure of these ASDF files, and all the awesome power they can hold.

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: Quicklisp calls itself a library manager, not a package manager, and a Lisp "package" is something else, which the chapter has to keep apart.  Replaced: Prove, as a test framework of its own exercise, since its author has deprecated it in favour of Rove; Parachute, which is actively maintained, takes its place, and Prove and Rove are mentioned there.  Added: package-inferred systems, Ultralisp and ocicl, in Extra Credit, and a release-checks language.  Exercises 2.29.1 to 2.29.16 are regular; 2.29.17 and 2.29.18 are Extra Credit, and build only on this chapter. -->

Now that you've got a solid grounding in writing, optimizing, debugging and testing your Lisp software, it's time to learn all about packaging your code for the wild---namely with ASDF, to be distributed through Quicklisp, Lisp's library manager.  You've been using ASDF system files and Quicklisp to manage your projects since Part One, but now it's time to take a closer look at the structure of these ASDF files, and all the awesome power they can hold.

But, as the famous saying goes, with great power comes great responsibility---there's a right way of packaging your libraries, and there are certain limitations as to what sort of project qualifies for inclusion in Quicklisp.  We'll be covering all this and more, by packaging a small library of our own from its first line to its submission: `durations`, which reads and writes lengths of time the way configuration files and command lines write them, like `1h30m`, with its metadata, its dependencies, its components, its tests, run by a build that fails when they do and measured for coverage, its documentation, and a language for checking that a release is ready, checked at macroexpansion time.

This chapter will cover:

* What makes a library worth publishing, and finding out whether it exists already
* Where ASDF finds systems, and `~/common-lisp/`
* System metadata: description, author, license, version, homepage and more
* ASDF's operations, plans and output files
* Dependencies, with versions and features
* Components: files, modules and static files, and how they depend on each other
* Secondary systems, and test systems
* Tests with FiveAM and Parachute, and a build that fails when a test does
* Continuous integration with GitHub Actions
* Code coverage with `sb-cover`
* Documentation, and semantic versioning
* A small DSL for checking that a release is ready, with checks at macroexpansion time
* Submitting a library to Quicklisp

## Exercise 2.29.1

**What Makes a Library Useful**

A library's scope, and the libraries that might already do its job.

## Exercise 2.29.2

**Writing the Library**

`durations`, in a package of its own, where ASDF can find it.

## Exercise 2.29.3

**System Metadata**

What a system says about itself, and what Quicklisp needs it to say.

## Exercise 2.29.4

**ASDF in More Detail**

Operations, plans, and where compiled files go.

## Exercise 2.29.5

**System Dependencies**

Depending on other systems, by version and by feature.

## Exercise 2.29.6

**Components and Modules**

Files, modules, directories and static files.

## Exercise 2.29.7

**Component Interdependency**

`:serial`, `:depends-on`, and what ASDF recompiles when a file changes.

## Exercise 2.29.8

**Secondary Systems and Tests**

A test system, FiveAM, and `test-op`.

## Exercise 2.29.9

**Tests That Fail a Build**

A script whose exit status says whether the tests passed.

## Exercise 2.29.10

**Parachute**

The same tests in another framework, and why Prove isn't it.

## Exercise 2.29.11

**Continuous Integration**

Running the tests on every push, with GitHub Actions.

## Exercise 2.29.12

**Code Coverage**

Which code the tests run, with SBCL's `sb-cover`.

## Exercise 2.29.13

**Documentation and Versions**

A README the system reads, documented exports, and semantic versioning.

## Exercise 2.29.14

**A Language for Release Checks**

Declaring what a release needs, and checking it.

## Exercise 2.29.15

**Checking at Macroexpansion Time**

Mistakes in a release's checks, found before they run.

## Exercise 2.29.16

**Submitting to Quicklisp**

What Quicklisp asks of a library, and how to ask it to include yours.

## Extra Credit Exercise 2.29.17

**Package-Inferred Systems**

One package per file, and ASDF working out the rest.

## Extra Credit Exercise 2.29.18

**Other Distributions**

Ultralisp and ocicl.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-18-generating/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-0-review/">Next &raquo;</a><li>
</ul>
