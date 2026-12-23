<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">The Colon and At-Sign Modifiers</li>
</ol>

## Exercise 1.18.4

# The Colon and At-Sign Modifiers

Besides its prefix parameters, a directive can take two *modifiers*: a colon, an at-sign, or both.  They come after the prefix parameters and just before the directive character, as in `~6:D`.  What a modifier does depends entirely on the directive it's attached to, so you have to learn them one directive at a time.  Here are two directives you've already seen, with every combination of modifiers.

### In the REPL

```lisp
(format nil "~R | ~:R | ~@R | ~:@R" 4 4 4 4)

(format nil "~D | ~:D | ~@D | ~:@D" 1956 1956 1956 1956)

(format nil "~10:D|" 1956)
```

### What You Should See

```lisp
* (format nil "~R | ~:R | ~@R | ~:@R" 4 4 4 4)
"four | fourth | IV | IIII"

* (format nil "~D | ~:D | ~@D | ~:@D" 1956 1956 1956 1956)
"1956 | 1,956 | +1956 | +1,956"

* (format nil "~10:D|" 1956)
"     1,956|"
```

With no modifiers, `~R` prints a number as a cardinal English number; the colon makes it an ordinal; the at-sign makes it a Roman numeral; and both together make it an old-style Roman numeral, which writes four as IIII rather than IV.  You'll see all of these again in Exercise 1.18.11.

On `~D`, the same two modifiers mean something else entirely.  The colon puts a comma between each group of three digits, and the at-sign prints the sign of the number even when it's positive; both together do both.

The last form puts a prefix parameter and a modifier together: a minimum width of 10, with commas.  The order matters.  Prefix parameters always come first, then the modifiers, then the directive character.  If you write `~:10D`, with the colon before the parameter, the control string is malformed, and the Standard doesn't promise you anything about what happens next.  In SBCL, you get an error telling you that parameters were found after a modifier.

Some directives use their modifiers for small adjustments, and some, like `~R`, use them to choose between quite different jobs.  As you work through this chapter, notice which kind each directive is.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-03-prefix-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-05-consuming/">Next &raquo;</a><li>
</ul>
