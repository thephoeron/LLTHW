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

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Corrected: Quicklisp calls itself a library manager, not a package manager, and a Lisp "package" is something else, which the chapter has to keep apart.  Replaced: Prove, as a test framework of its own exercise, since its author has since written Rove as its successor; Parachute, which is actively maintained, takes its place, and Prove and Rove are mentioned there.  Added: package-inferred systems, Ultralisp and ocicl, in Extra Credit, and a release-checks language.  Exercises 2.29.1 to 2.29.16 are regular; 2.29.17 and 2.29.18 are Extra Credit, and build only on this chapter. -->

Now that you've got a solid grounding in writing, optimizing, debugging and testing your Lisp software, it's time to learn all about packaging your code for the wild---namely with ASDF, to be distributed through Quicklisp, Lisp's library manager.  You've been using ASDF system files and Quicklisp to manage your projects since Part One, but now it's time to take a closer look at the structure of these ASDF files, and all the awesome power they can hold.

But, as the famous saying goes, with great power comes great responsibility---there's a right way of packaging your libraries, and there are certain limitations as to what sort of project qualifies for inclusion in Quicklisp.  We'll be covering all this and more, by packaging a small library of our own from its first line to its submission: `durations`, which reads and writes lengths of time the way configuration files and command lines write them, like `1h30m`, with its metadata, its dependencies, its components, its tests, run by a build that fails when they do and measured for coverage, its documentation, and a language for checking that a release is ready, checked at macroexpansion time.  The language is called Preflight, after the list that a pilot goes through before every takeoff, however many times they've flown.

This chapter contains:

* [What Makes a Library Useful](/book/2-29-01-useful/)
* [Writing the Library](/book/2-29-02-writing/)
* [System Metadata](/book/2-29-03-metadata/)
* [ASDF in More Detail](/book/2-29-04-asdf/)
* [System Dependencies](/book/2-29-05-dependencies/)
* [Components and Modules](/book/2-29-06-modules/)
* [Component Interdependency](/book/2-29-07-interdependency/)
* [Secondary Systems and Tests](/book/2-29-08-tests/)
* [Tests That Fail a Build](/book/2-29-09-failing-build/)
* [Parachute](/book/2-29-10-parachute/)
* [Continuous Integration](/book/2-29-11-ci/)
* [Code Coverage](/book/2-29-12-coverage/)
* [Documentation and Versions](/book/2-29-13-docs/)
* [Preflight: A Language for Release Checks](/book/2-29-14-language/)
* [Checking at Macroexpansion Time](/book/2-29-15-checking/)
* [Submitting to Quicklisp](/book/2-29-16-submitting/)
* Extra Credit: [Package-Inferred Systems](/book/2-29-17-inferred/)
* Extra Credit: [Other Distributions](/book/2-29-18-distributions/)

<ul class="pager">
  <li class="previous"><a href="/book/2-28-18-generating/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-01-useful/">Next &raquo;</a><li>
</ul>
