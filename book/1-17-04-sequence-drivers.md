<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Sequence Drivers</li>
</ol>

## Exercise 1.17.4

# Sequence Drivers

`loop` has `in` and `on` for lists, and `across` for vectors and strings.  Iterate has `in` and `on` too, but instead of a single `across` it has a driver for each kind of sequence: `in-vector`, `in-string` and `in-sequence`, which works on any sequence.  Each of them has a partner, `index-of-vector`, `index-of-string` and `index-of-sequence`, that steps through the *positions* of the elements instead of the elements themselves.  And there are drivers for things that aren't sequences at all.

### In the REPL

```lisp
(iter (for name in '(mike jill ben jubal) by #'cddr)
      (collect name))

(iter (for tail on '(mike jill ben))
      (collect tail))

(iter (for name in-vector #(mike jill ben))
      (collect name))

(iter (for c in-string "grok")
      (collect c))

(iter (for i index-of-string "grok")
      (collect i))

(iter (for x in-sequence '(1 2 3))
      (sum x))

(iter (for x in-sequence #(1 2 3))
      (sum x))

(with-input-from-string (stream "mike jill ben")
  (iter (for name in-stream stream)
        (collect name)))

(with-input-from-string (stream (format nil "Mike~%Jill~%"))
  (iter (for line in-stream stream using #'read-line)
        (collect line)))

(iter (for symbol in-package :iterate external-only t)
      (counting t))
```

### What You Should See

```lisp
* (iter (for name in '(mike jill ben jubal) by #'cddr)
        (collect name))
(MIKE BEN)

* (iter (for tail on '(mike jill ben))
        (collect tail))
((MIKE JILL BEN) (JILL BEN) (BEN))

* (iter (for name in-vector #(mike jill ben))
        (collect name))
(MIKE JILL BEN)

* (iter (for c in-string "grok")
        (collect c))
(#\g #\r #\o #\k)

* (iter (for i index-of-string "grok")
        (collect i))
(0 1 2 3)

* (iter (for x in-sequence '(1 2 3))
        (sum x))
6

* (iter (for x in-sequence #(1 2 3))
        (sum x))
6

* (with-input-from-string (stream "mike jill ben")
    (iter (for name in-stream stream)
          (collect name)))
(MIKE JILL BEN)

* (with-input-from-string (stream (format nil "Mike~%Jill~%"))
    (iter (for line in-stream stream using #'read-line)
          (collect line)))
("Mike" "Jill")

* (iter (for symbol in-package :iterate external-only t)
        (counting t))
54
```

`in` and `on` work just as they did in `loop` in Exercise 1.16.18: `in` steps through the elements of a list, and `on` through its tails, the way `maplist` does.  `by` takes a function that gets the next tail from the current one; it's `cdr` by default, and `cddr` skips every second element.

`in-sequence` works on lists, vectors and strings alike, as the two `sum` forms show, because it gets each element with the general sequence functions `elt` and `length`.  That generality has a cost: `elt` on a list has to walk from the front of the list to reach each element, so stepping through a long list with `in-sequence` gets slower and slower.  When you know what kind of sequence you have, use the driver made for it: `in` for a list, and `in-vector` or `in-string` for the others.  The `index-of` drivers give you the positions 0, 1, 2 and so on, which you can then use with `char` or `aref`, as you learned in Chapters 1.2 and 1.7.

`in-stream` reads from a stream, which you met in Chapter 1.2.  By default it reads one Lisp object at a time with `read`, so the names come back as symbols; give it `using #'read-line` and it reads a line of text at a time instead.  Either way it stops at the end of the stream.  Iterate also has an `in-file` driver that opens a file and reads it the same way, and closes it again however the `iter` ends.

The last driver steps through the symbols of a package, which you learned about in Chapter 1.12; with `external-only t`, it skips everything but the external symbols.  Iterate's manual warns that the same symbol may come up more than once, so don't count on each one appearing only one time.  `counting t` counts how many times it's evaluated, so the result is the number of symbols the `ITERATE` package exports.  You'll see `counting` properly in Exercise 1.17.12.  Your number may be different if your version of Iterate is newer than 1.6.0.

Iterate has a driver for the hash tables of Chapter 1.14, too: `in-hashtable`.

<!-- To do (Decision 36, 2026-12-23): hash tables now come before this chapter, so add an example of `in-hashtable` with a verified transcript, here or in an exercise of its own. -->

<ul class="pager">
  <li class="previous"><a href="/book/1-17-03-numerical-drivers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-05-generalized-drivers/">Next &raquo;</a><li>
</ul>
