<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Character Codes</li>
</ol>

## Exercise 1.2.6

# Character Codes

Character objects all have numeric values, called *codes*.  The ANSI Standard leaves the codes up to the implementation, but in SBCL and most other current implementations, a character's code is its code point in the Unicode table.  Lisp comes with a lot of useful tools for working with characters and strings as numbers and vectors, and where the Standard falls short, there are several popular libraries you can rely on.

You can get the code for a character object with the function `char-code`, and the character object for a code with `code-char`.

### In the REPL

```lisp
(code-char #x61)

(char-code #\a)

(char-code #\greek_small_letter_lamda)
```

### What You Should See

```lisp
* (code-char #x61)
#\a

* (char-code #\a)
97

* (char-code #\greek_small_letter_lamda)
955
```

<div class="alert alert-info">
  <p>See the number <code>#x61</code> in the example above?  That's the hexadecimal number <code>0x61</code>, which is <code>97</code> in decimal.  Sometimes it's more convenient to write integers using a different notation than decimal.  The Unicode tables are listed in hexadecimal (base 16), for instance---so you can just type the hexadecimal number using the Sharpsign-X syntax.  There will be more discussion on numbers and notation in Chapter 1.6.</p>
</div>

The code of the lower-case letter *a* is 97, both in Unicode and in ASCII, which Unicode includes as its first 128 code points.  The Greek letter lambda, from the previous exercise, is code point 955.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-05-more-chars/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-07-strings-from-chars/">Next &raquo;</a><li>
</ul>
