<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Reflective Programming</li>
</ol>

## Chapter 2.23

# Reflective Programming

**Revision Note:** *New chapter (Decision 36, 2026-12-23). The epigraph, introduction, topic list and exercise list are written in Step A, when this chapter is drafted.*

This chapter will cover:

* Introspection and reflection as a paradigm: from a program that examines itself, in Chapters 1.24 and 2.21, to one that changes itself, and how much of both Common Lisp and the Metaobject Protocol provide
* Writing a Lisp interpreter in Lisp, in the continuation-passing style of Exercise 1.10.13
* Reification and reflection: handing a program its own expression, environment and continuation, and taking them back
* The reflective tower of 3-Lisp, in which every interpreter is run by another, and why a conceptually infinite tower can still be implemented
* Collapsing a tower of interpreters
* The limits: questions no level of the tower can decide about programs in general, such as whether they halt or whether two are equivalent

<ul class="pager">
  <li class="previous"><a href="/book/2-22-0-aspect-oriented/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-0-compiler/">Next &raquo;</a><li>
</ul>
