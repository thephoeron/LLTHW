<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">The FORMAT Function, Revisited</li>
</ol>

## Exercise 1.19.1

# The FORMAT Function, Revisited

In Exercises 1.2.12 and 1.2.13 you met the three parts of a call to `format`: the *destination*, which says where the output goes; the *control string*, which holds ordinary text and *directives*; and the *arguments*, which the directives use.  A directive starts with a tilde and ends with a *directive character*, and the case of the directive character doesn't matter: `~a` and `~A` are the same directive.

Before going any further, warm up with the three printer directives you already know.

### In the REPL

```lisp
(format nil "Tom and ~A" "Pat")

(format nil "Tom and ~S" "Pat")

(format nil "Tom and ~W" "Pat")

(format nil "~A, ~S, ~a, ~s" 'lewis 'lewis "Clark" "Clark")

(format t "Tom and ~A" "Pat")

(format nil "Hello, world.")
```

### What You Should See

```lisp
* (format nil "Tom and ~A" "Pat")
"Tom and Pat"

* (format nil "Tom and ~S" "Pat")
"Tom and \"Pat\""

* (format nil "Tom and ~W" "Pat")
"Tom and \"Pat\""

* (format nil "~A, ~S, ~a, ~s" 'lewis 'lewis "Clark" "Clark")
"LEWIS, LEWIS, Clark, \"Clark\""

* (format t "Tom and ~A" "Pat")
Tom and Pat
NIL

* (format nil "Hello, world.")
"Hello, world."
```

`~A` prints its argument the way `princ` would, without escape characters, so the string `"Pat"` comes out as plain text.  `~S` prints it the way `prin1` would, with the quotation marks that make it look like a string---and since the result is itself a string, the REPL shows those quotation marks escaped with backslashes.  `~W` prints it the way `write` would, obeying all the printer variables as they currently stand; with the printer variables at their usual values, it prints a string just like `~S` does.

The lower-case `~a` and `~s` in the fourth form work exactly like their upper-case twins.  This book writes directive characters in upper case, so they stand out from the text around them; you'll see why picking one case and sticking to it matters in Exercise 1.19.27.

Look at the return values.  With a destination of `nil`, `format` returns a new string holding its output; with a destination of `t`, it writes to the REPL and returns `NIL`.  And the last form shows that a control string with no directives in it is just text: `format` copies it through unchanged.  You'll see the rest of the destinations in the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-00-format/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-02-destinations/">Next &raquo;</a><li>
</ul>
