<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-06):</strong> Chapter 1.9 has been written as one file per exercise, starting at <code>1-09-00-lambda-lists.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Lambda Lists</li>
</ol>

## Chapter 1.9

# Lambda Lists

> "We are all free---to walk our appointed paths.  Just as a stone is free to fall when you toss it into the air."
> <footer>Robert A. Heinlein, <em>Farnham's Freehold</em></footer>

In the last chapter, you learned that a function's parameters are variables, bound afresh on every call.  Now it's time to look at the other half of that bargain: the *lambda list*, the list of parameters that says exactly what a function will accept---how many arguments, in what order, which ones are optional, which ones are named---and what it will do with them.

To see a lambda list on its own, without a name getting in the way, we'll start with *anonymous functions*.  The `lambda` form is as old as Lisp itself; John McCarthy borrowed the notation from Alonzo Church's lambda calculus: a function with no name, just a lambda list and a body.  From there, you'll learn what it means to be callable in Common Lisp---what `funcall` and `apply` will accept, and why `#'car` and `'car` aren't quite the same thing---and then every keyword a lambda list can hold, and the rules for combining them.

Lambda lists turn up everywhere in Common Lisp: in `defun` and `defmacro`, in the methods of the Common Lisp Object System, and in `destructuring-bind`.  Learn them well here, and you'll recognize them every time you meet them.

This chapter will contain exercises on:

* LAMBDA: Anonymous Functions
* Lambda Expressions in the Operator Position
* FUNCTION and #'
* Function Designators
* FUNCALL
* APPLY
* Required Parameters
* Optional Parameters: &OPTIONAL
* Default Values and Supplied-P Parameters
* Rest Parameters: &REST
* Keyword Parameters: &KEY
* More Keywords: Names and Other Keys
* Auxiliary Variables: &AUX
* Combining Lambda-List Keywords
* Lambda Lists Everywhere
* Extra Credit: Funcallable Objects

## Exercise 1.9.1

**LAMBDA: Anonymous Functions**

```lisp

```

## Exercise 1.9.2

**Lambda Expressions in the Operator Position**

```lisp

```

## Exercise 1.9.3

**FUNCTION and #'**

```lisp

```

## Exercise 1.9.4

**Function Designators**

```lisp

```

## Exercise 1.9.5

**FUNCALL**

```lisp

```

## Exercise 1.9.6

**APPLY**

```lisp

```

## Exercise 1.9.7

**Required Parameters**

```lisp

```

## Exercise 1.9.8

**Optional Parameters: &OPTIONAL**

```lisp

```

## Exercise 1.9.9

**Default Values and Supplied-P Parameters**

```lisp

```

## Exercise 1.9.10

**Rest Parameters: &REST**

```lisp

```

## Exercise 1.9.11

**Keyword Parameters: &KEY**

```lisp

```

## Exercise 1.9.12

**More Keywords: Names and Other Keys**

```lisp

```

## Exercise 1.9.13

**Auxiliary Variables: &AUX**

```lisp

```

## Exercise 1.9.14

**Combining Lambda-List Keywords**

```lisp

```

## Exercise 1.9.15

**Lambda Lists Everywhere**

```lisp

```

## Extra Credit Exercise 1.9.16

**Funcallable Objects**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-08-17-parallel-assignment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-10-closures/">Next &raquo;</a><li>
</ul>
