<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">APROPOS: Finding Things by Name</li>
</ol>

## Exercise 1.24.4

# APROPOS: Finding Things by Name

Documentation is only useful if you can find it, and often, you don't know the name of the thing that you're looking for.  You do know what it *might* be called.  `apropos` searches the names of all the symbols in your Lisp for a piece of text.

Start Lisp in your `diary` folder.

### In the REPL

```lisp
(load "diary.lisp")

(apropos "ENTRY" :diary)

(apropos-list "ENTRY" :diary)

(apropos-list "INVISIBLE" :diary)

(apropos-list "CHAR-" :cl)

(> (length (apropos-list "ENTRY")) (length (apropos-list "ENTRY" :diary)))

(apropos-list "SECRET-NOTE" :diary)
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (apropos "ENTRY" :diary)
DIARY:+LONGEST-ENTRY+ = 200
DIARY:ENTRY-TOO-LONG
DIARY:ENTRY-TOO-LONG-SIZE (fbound)
DIARY:WRITE-ENTRY (fbound)

* (apropos-list "ENTRY" :diary)
(DIARY:+LONGEST-ENTRY+ DIARY:ENTRY-TOO-LONG DIARY:ENTRY-TOO-LONG-SIZE
 DIARY:WRITE-ENTRY)

* (apropos-list "INVISIBLE" :diary)
(DIARY:WITH-INVISIBLE-INK)

* (apropos-list "CHAR-" :cl)
(ALPHA-CHAR-P CHAR-CODE CHAR-CODE-LIMIT CHAR-DOWNCASE CHAR-EQUAL CHAR-GREATERP
              CHAR-INT CHAR-LESSP CHAR-NAME CHAR-NOT-EQUAL CHAR-NOT-GREATERP
              CHAR-NOT-LESSP CHAR-UPCASE DIGIT-CHAR-P GRAPHIC-CHAR-P
              READ-CHAR-NO-HANG STANDARD-CHAR-P)

* (> (length (apropos-list "ENTRY")) (length (apropos-list "ENTRY" :diary)))
T

* (apropos-list "SECRET-NOTE" :diary)
NIL
```

`apropos` prints what it finds, along with a word or two about what each symbol names.  How much it says is up to your implementation.  `apropos-list` prints nothing, and returns a list of the symbols, so you can use it in a program.

The second argument is a package to search.  Without it, you're searching everything that's been loaded, which is a lot: hundreds of symbols that you've never heard of will turn up, most of them internal to your Lisp.  Name the package whenever you can.

You'll see some symbols that `diary` doesn't export, such as the variable `*INK*` when you search for "INK".  A search looks at every symbol that's accessible in the package, exported or not.

Write the text in capitals, because that's how the names of most symbols are stored.  In SBCL, small letters would do as well, but the Standard leaves it to each implementation whether the search cares about case.

An empty list, as in the last form, means that no symbol has a name like that.  It doesn't mean that the library can't do it.  When you're exploring a new one, try a few guesses, and stick to short pieces of words: `"INVIS"` will find everything that `"INVISIBLE-INK"` does, and it might find the function that you're really after.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-03-everything-else/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-05-describe/">Next &raquo;</a><li>
</ul>
