<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Unprintable Objects</li>
</ol>

## Exercise 1.19.9

# Unprintable Objects

Numbers, characters, strings, symbols and lists all have a printed representation that the Standard spells out, so you've been able to predict what `~A` and `~S` will print for them.  But many objects have no standard printed syntax at all: hash tables, readtables, packages, streams, functions, and more.  The printer still prints them, but how it prints them is up to the implementation.

### In the REPL

```lisp
(format t "~A" (make-hash-table))

(format t "~A" (find-package "COMMON-LISP"))

(format t "~A" (make-string-output-stream))

(format t "~A" #'car)

(format t "~S" #'car)

(format t "~40A|" #'car)
```

### What You Should See

```lisp
* (format t "~A" (make-hash-table))
#<HASH-TABLE :TEST EQL :COUNT 0 {12013D3923}>
NIL

* (format t "~A" (find-package "COMMON-LISP"))
#<PACKAGE "COMMON-LISP">
NIL

* (format t "~A" (make-string-output-stream))
#<STRING-OUTPUT-STREAM {12013D4513}>
NIL

* (format t "~A" #'car)
#<FUNCTION CAR>
NIL

* (format t "~S" #'car)
#<FUNCTION CAR>
NIL

* (format t "~40A|" #'car)
#<FUNCTION CAR>                         |
NIL
```

This transcript comes from SBCL, and yours will look different: in other implementations, the text inside the brackets says other things, and the hexadecimal numbers that some of these objects print, which tell you where in memory the object is, change from one session to the next.  What you can count on is that `format` prints *something* for every object you give it.  By common convention, many implementations print objects like these between `#<` and `>`, with the type of the object and a few details that help you tell one from another, but the Standard doesn't require that.

Look at the fourth and fifth forms: for these objects, `~A` and `~S` often print the same thing, since there's no string or symbol inside to quote or escape.  And the last form shows that padding works on them exactly as it does on any other argument: the printed text is padded to forty columns, whatever that text turns out to be.  That's worth knowing when you print a table of mixed objects, because the width of each one is something your code can't know ahead of time.

When you debug a program, printing objects like these with `~A` or `~S` is a quick way to see what you're dealing with, and to tell apart two objects of the same type.  When you're writing output for people to read, though, print the parts of the object you want them to see---the count of a hash table with `hash-table-count`, say, or the name of a package with `package-name`---rather than the object itself.

### In the REPL

```lisp
(format t "~A entries in ~A"
        (hash-table-count (make-hash-table))
        (package-name (find-package "COMMON-LISP")))
```

### What You Should See

```lisp
* (format t "~A entries in ~A"
          (hash-table-count (make-hash-table))
          (package-name (find-package "COMMON-LISP")))
0 entries in COMMON-LISP
NIL
```

That output is the same in every implementation.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-08-printer-padding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-10-integers/">Next &raquo;</a><li>
</ul>
