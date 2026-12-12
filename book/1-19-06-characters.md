<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Characters</li>
</ol>

## Exercise 1.19.6

# Characters

In Exercise 1.2.13 you used `~C` to print a character object.  Each of its modifiers prints the character in a different way.  This exercise prints straight to the REPL with a destination of `t`, so you see exactly what `format` produces, without the escaping the REPL adds when it shows you a string.

### In the REPL

```lisp
(format t "[~C] [~C]" #\T #\Space)

(format t "[~:C] [~:C] [~:C]" #\T #\Space #\Newline)

(format t "[~@C] [~@C]" #\T #\Newline)
```

### What You Should See

```lisp
* (format t "[~C] [~C]" #\T #\Space)
[T] [ ]
NIL

* (format t "[~:C] [~:C] [~:C]" #\T #\Space #\Newline)
[T] [Space] [Newline]
NIL

* (format t "[~@C] [~@C]" #\T #\Newline)
[#\T] [#\Newline]
NIL
```

Plain `~C` prints a simple character as if by `write-char`: the letter `T` as itself, and the space as a space, which you can only see because of the brackets around it.

`~:C` prints a character with a visible glyph the same way, but spells out the name of a character that doesn't show up on the page.  In Exercise 1.2.4 you learned that non-graphic characters, like newline, are written by name; the space is a graphic character with a blank glyph, but `~:C` spells it out too---the Standard uses `#\Space` as its own example.

`~@C` prints the character using the `#\` syntax you've been typing since Exercise 1.2.4.  The Standard says only that it uses that syntax, not exactly how it writes each character, so for characters without a visible glyph, like the newline in the last form, the details can differ from one implementation to the next; for a letter like `T`, you'll always see `#\T`.

The last combination, `~:@C`, prints what `~:C` prints, and then the Standard allows it to add a note about any unusual shift keys needed to type the character on a keyboard.  What, if anything, it adds is up to the implementation, so this exercise doesn't show you one implementation's version of it.  Try it yourself in your own Lisp, with a few characters, and see what you get.

`~C` also has an implementation-defined form for characters that aren't simple---characters with implementation-defined attributes---which you're unlikely to need.  For everyday text, `~C` and `~:C` are the forms you'll use most.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-05-consuming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-07-newlines/">Next &raquo;</a><li>
</ul>
