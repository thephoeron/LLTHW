<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Strings</li>
</ol>

## Exercise 1.2.1

# Strings

Strings are pretty important in programming; no matter what your program does, eventually you're going to need a string to send some information to the user of your program.

Some programming languages have a lot of different types of strings, but the ANSI Standard names only four: the general `string` type, and the more specialized `simple-string`, `base-string`, and `simple-base-string` types.  The usage of these other string types is fairly specialized, so normally you will be using the `string` type itself.

The simplest way to create an object of type `string` in Lisp is to simply type it at the REPL or in a `*.lisp` file, using the double-quote syntax.

### In the REPL

```lisp
"this is a string"

"this is another string"

(stringp "this is a string")

(stringp #\a)
```

### What You Should See

```lisp
* "this is a string"
"this is a string"

* "this is another string"
"this is another string"

* (stringp "this is a string")
T

* (stringp #\a)
NIL
```

When you type a string at the REPL and hit <kbd>Enter</kbd> to evaluate it, Lisp treats the entire string as a single atom, even though underneath it is really a *specialized vector* of `character` objects.  If you remember, an atom is anything that is not a cons.  Strings are also self-evaluating objects, so you get back exactly the string you typed.

The predicate `stringp` tests whether an object is a string.  The string `"this is a string"` is, but the character `#\a` is not---a character is an object in its own right, as you'll see in Exercise 1.2.4, and a string containing one character is still a different kind of object from the character itself.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-00-input-output/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-02-more-strings/">Next &raquo;</a><li>
</ul>
