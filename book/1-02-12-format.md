<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">A Brief Introduction to Format</li>
</ol>

## Exercise 1.2.12

# A Brief Introduction to Format

Pretty much every programming language has some way to insert arbitrary data into a string.  Lisp is no exception.  One difference, perhaps, is that in Lisp, the `format` function is a part of the language standard, and must be fully supported for the implementation to call itself Common Lisp; in many other languages, formatting strings is left to a library.

The `format` function in Lisp is so powerful, however, that this exercise can only introduce you to a little bit of it.  The full treatment of this surprising core ANSI Common Lisp functionality will appear in Chapter 1.18, once you have a better grasp on key features of the language.

The second argument to `format` is a *control string*: a string with its own internal syntax of *directives*.  A directive is made up of the *tilde* (`~`) character and a *directive character*, and may also include *prefix parameters* between the two, which customize what the directive does.

For example, a directive you'll use often is `~A`, the *aesthetic* directive.  It consumes an argument, and inserts that argument into the string, printed the same way that the `princ` function would print it.  `~S`, the *standard* directive, consumes an argument and prints it the way `prin1` would print it.  And `~W`, the *write* directive, consumes an argument and prints it the way that `write` would print it with all its keyword parameters left at their defaults.

What does "consumes an argument" mean, though?  Try these out and see.

### In the REPL

```lisp
(format nil "Hello, my name is ~A." "Kip")

(format nil "My name is ~A ~A." "Clifford" "Russell")

(format t "Hello, ~A!" "Peewee")

(format t "Hello, ~S!" "Peewee")

(format t "Hello, ~W!" "Peewee")

(format nil "My name is ~A ~A." "Clifford")
```

### What You Should See

```lisp
* (format nil "Hello, my name is ~A." "Kip")
"Hello, my name is Kip."

* (format nil "My name is ~A ~A." "Clifford" "Russell")
"My name is Clifford Russell."

* (format t "Hello, ~A!" "Peewee")
Hello, Peewee!
NIL

* (format t "Hello, ~S!" "Peewee")
Hello, "Peewee"!
NIL

* (format t "Hello, ~W!" "Peewee")
Hello, "Peewee"!
NIL

* (format nil "My name is ~A ~A." "Clifford")
;; Error (ERROR): error in FORMAT: No more arguments
```

The first expression calls the `format` function, tells it to *return* the formatted string by passing `nil` as the destination, and gives it a control string with one `~A` directive, which consumes one argument and prints it aesthetically.  Following that is the one argument, the string `"Kip"`.  The second control string has *two* `~A` directives, so it consumes two arguments, and two arguments follow: a first name and a last name, as separate string objects.  The last expression gives the same control string only one argument, and the second `~A` finds nothing left to consume.  Strictly, the Standard leaves the consequences undefined when a directive runs out of arguments.  SBCL signals an error, but the Standard names no type for it, so the error line shows plain `ERROR`.

You should notice right away a few differences between `format` and the standard Lisp printer functions.  When you tell `format` to *return* the formatted string, you only get back one value: the string itself.  But when you give `format` the destination `t`, which for `format` means `*standard-output*`, you see that the formatted string is printed, and you get back a return value of `NIL` instead of another string object.

Now notice that with the standard and write directives, the argument gets printed with its double quotes: the printed string includes the syntax that would tell the Lisp reader that this is a string object.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-11-princ/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-13-more-format/">Next &raquo;</a><li>
</ul>
