<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Interactive Programming</li>
</ol>

## Chapter 2.10

# Interactive Programming

**Revision Note:** *New chapter (Decision 36, 2026-12-23). The epigraph, introduction, topic list and exercise list are written in Step A, when this chapter is drafted.*

This chapter will cover:

* Interactive programming as a paradigm: growing a program while it runs, picking up from the live image of Chapter 1.30
* Connecting to a running Lisp from your editor
* Redefining functions, classes and conditions in a running program, and updating existing instances with `update-instance-for-redefined-class`
* Using restarts (Chapter 1.19) to fix a problem and carry on
* *Live hacking*: fixing a bug in a running, multithreaded program (Chapter 2.9), without crashing or restarting it.  The term has nothing to do with software exploitation
* Where live fixes go wrong: inlined functions, macros that have already been expanded, redefined structures, and threads still running the old code
* Keeping the source files in step with the running image

The running example can't be the web application of Chapter 1.22, which is Extra Credit.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-0-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-0-reactive/">Next &raquo;</a><li>
</ul>
