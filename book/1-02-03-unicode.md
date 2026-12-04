<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Unicode and Strings</li>
</ol>

## Exercise 1.2.3

# Unicode and Strings

A Lisp string is a sequence of characters, and in most current Common Lisp implementations, those characters can be any of the characters in Unicode.  The ANSI Standard doesn't require that: it leaves the set of characters an implementation supports up to the implementation.

You can do a quick check to see if your implementation of Lisp supports Unicode or not.

### In the REPL

```lisp
char-code-limit
```

### What You Should See

```lisp
* char-code-limit
1114112
```

`char-code-limit` is a *constant variable*: one more than the largest character code your implementation supports.  If it returns `1114112`, which is one more than `#x10FFFF`, the largest code point in Unicode, then you're in luck!  Your implementation has room for every Unicode character.  If it's less than that, you may be more limited in what you can do with strings.

In SBCL, you can also test specifically for Unicode support using Lisp's read-time conditionals, which include code only when a named *feature* is present.  This feature test is specific to SBCL, so it is not portable.

### In the REPL

```lisp
#+sb-unicode (format nil "~C" #\cuneiform_sign_an_plus_naga_opposing_an_plus_naga)
```

### What You Should See

```lisp
* #+sb-unicode (format nil "~C" #\cuneiform_sign_an_plus_naga_opposing_an_plus_naga)
"𒀰"
```

This code will only return a string of the cuneiform sign if you are using SBCL and you have Unicode support enabled.  If you also want to *see* the cuneiform sign, and not a numbered box in its place, you need a font that includes it; the Wikipedia article for the <a href="https://en.wikipedia.org/wiki/Cuneiform_(Unicode_block)" target="_blank">Cuneiform (Unicode block)</a> lists fonts for Sumerian, Akkadian, Old Babylonian, and Neo-Assyrian.

Notice what this exercise did *not* say: that strings are "encoded as UTF-8".  Inside your Lisp image, a string is simply a sequence of character objects, and how the implementation stores them in memory is its own business.  An *encoding*, such as UTF-8, only comes into play when characters leave or enter your Lisp image---when you write a string to a file or a terminal, or read one back.  In Common Lisp, the encoding belongs to the stream doing the reading or writing, as its *external format*, and you'll meet streams later in this chapter.  The default external format is implementation-dependent; most implementations, SBCL included, use UTF-8 on systems set up for it.

<div class="alert alert-info" role="alert">
  <strong>Note:</strong> Unless you plan on working with a lot of different character sets, you'll probably never notice the full Unicode support, when present.
</div>

<ul class="pager">
  <li class="previous"><a href="/book/1-02-02-more-strings/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-04-chars/">Next &raquo;</a><li>
</ul>
