<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Imperative Programming</li>
</ol>

## Chapter 2.2

# Imperative Programming

**Revision Note:** *Split from the old Chapter 2.3, Objects and Control Structures (Decision 35, 2026-12-14). Outline pending (Decision 35, 2026-12-14): the introduction, epigraph, topic list and exercise list are written in Step A, when this chapter is drafted.*

Despite the common misconception that Lisp is a functional programming lanugage, Lisp has rich support for the Imperative and Object-Oriented paradigms---and these days, you'll find more fully Object-Oriented Lisp applications and libraries than purely-functional ones. While the tools for Imperative and Procedural programming are included alongside all the other standard features of Common Lisp, Object-oriented programming is encapsulated by CLOS: The Common Lisp Object System. As it turns out, you can also define CLOS classes and use them as types---but, fair warning, the inverse doesn't hold.

First of all, when a function you write causes or relies upon side-effects in the dynamic scope, we will call that function a *procedure*.  Some of these are also called *destructive* or *in-place* operations, if they modify an object in memory instead of returning a new object.

## Exercise 2.2.1

**Tagbodys**

```lisp

```

## Exercise 2.2.2

**GO**

```lisp

```

## Exercise 2.2.3

**More Tagbodys and GO**

```lisp

```

## Exercise 2.2.4

**PROG, PROG\*, PROG1, and PROG2**

```lisp

```

## Exercise 2.2.5

**PROGV**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/2-01-0-programming-paradigms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-0-structured/">Next &raquo;</a><li>
</ul>
