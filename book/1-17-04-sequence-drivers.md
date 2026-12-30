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
(iter (for name in '(oscar star rufo jocko) by #'cddr)
      (collect name))

(iter (for tail on '(oscar star rufo))
      (collect tail))

(iter (for name in-vector #(oscar star rufo))
      (collect name))

(iter (for c in-string "nevia")
      (collect c))

(iter (for i index-of-string "nevia")
      (collect i))

(iter (for x in-sequence '(1 2 3))
      (sum x))

(iter (for x in-sequence #(1 2 3))
      (sum x))

(with-input-from-string (stream "oscar star rufo")
  (iter (for name in-stream stream)
        (collect name)))

(with-input-from-string (stream (format nil "Oscar~%Star~%"))
  (iter (for line in-stream stream using #'read-line)
        (collect line)))

(iter (for symbol in-package :iterate external-only t)
      (counting t))

(defparameter *books-read* (make-hash-table))

(setf (gethash 'oscar *books-read*) 9)

(setf (gethash 'star *books-read*) 4)

(setf (gethash 'rufo *books-read*) 6)

(sort (iter (for (name books) in-hashtable *books-read*)
            (collect (list name books)))
      #'< :key #'second)

(iter (for (nil books) in-hashtable *books-read*)
      (sum books))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star rufo jocko) by #'cddr)
        (collect name))
(OSCAR RUFO)

* (iter (for tail on '(oscar star rufo))
        (collect tail))
((OSCAR STAR RUFO) (STAR RUFO) (RUFO))

* (iter (for name in-vector #(oscar star rufo))
        (collect name))
(OSCAR STAR RUFO)

* (iter (for c in-string "nevia")
        (collect c))
(#\n #\e #\v #\i #\a)

* (iter (for i index-of-string "nevia")
        (collect i))
(0 1 2 3 4)

* (iter (for x in-sequence '(1 2 3))
        (sum x))
6

* (iter (for x in-sequence #(1 2 3))
        (sum x))
6

* (with-input-from-string (stream "oscar star rufo")
    (iter (for name in-stream stream)
          (collect name)))
(OSCAR STAR RUFO)

* (with-input-from-string (stream (format nil "Oscar~%Star~%"))
    (iter (for line in-stream stream using #'read-line)
          (collect line)))
("Oscar" "Star")

* (iter (for symbol in-package :iterate external-only t)
        (counting t))
54

* (defparameter *books-read* (make-hash-table))
*BOOKS-READ*

* (setf (gethash 'oscar *books-read*) 9)
9

* (setf (gethash 'star *books-read*) 4)
4

* (setf (gethash 'rufo *books-read*) 6)
6

* (sort (iter (for (name books) in-hashtable *books-read*)
              (collect (list name books)))
        #'< :key #'second)
((STAR 4) (RUFO 6) (OSCAR 9))

* (iter (for (nil books) in-hashtable *books-read*)
        (sum books))
19
```

`in` and `on` work just as they did in `loop` in Exercise 1.16.18: `in` steps through the elements of a list, and `on` through its tails, the way `maplist` does.  `by` takes a function that gets the next tail from the current one; it's `cdr` by default, and `cddr` skips every second element.

`in-sequence` works on lists, vectors and strings alike, as the two `sum` forms show, because it gets each element with the general sequence functions `elt` and `length`.  That generality has a cost: `elt` on a list has to walk from the front of the list to reach each element, so stepping through a long list with `in-sequence` gets slower and slower.  When you know what kind of sequence you have, use the driver made for it: `in` for a list, and `in-vector` or `in-string` for the others.  The `index-of` drivers give you the positions 0, 1, 2 and so on, which you can then use with `char` or `aref`, as you learned in Chapters 1.2 and 1.7.

`in-stream` reads from a stream, which you met in Chapter 1.2.  By default it reads one Lisp object at a time with `read`, so the names come back as symbols; give it `using #'read-line` and it reads a line of text at a time instead.  Either way it stops at the end of the stream.  Iterate also has an `in-file` driver that opens a file and reads it the same way, and closes it again however the `iter` ends.

`in-package` steps through the symbols of a package, which you learned about in Chapter 1.12; with `external-only t`, it skips everything but the external symbols.  Iterate's manual warns that the same symbol may come up more than once, so don't count on each one appearing only one time.  `counting t` counts how many times it's evaluated, so the result is the number of symbols the `ITERATE` package exports.  You'll see `counting` properly in Exercise 1.17.12.  Your number may be different if your version of Iterate is newer than 1.6.0.

The last driver, `in-hashtable`, steps through the entries of a hash table, from Chapter 1.14.  In Exercise 1.16.22, `loop` made you choose between keys and values, and ask for the other one with `using`.  Iterate gives you both at once, in a list of two variables, and if you don't need one of them, you can write `nil` in its place.  The entries still come out in no particular order, so sort the results when the order matters.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-03-numerical-drivers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-05-generalized-drivers/">Next &raquo;</a><li>
</ul>
