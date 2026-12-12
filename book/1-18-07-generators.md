<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Generators</li>
</ol>

## Exercise 1.18.7

# Generators

A driver steps its variable every time the iteration reaches it.  Sometimes you want a variable that steps only when you ask it to: a counter that only counts the items you keep, say.  For that, Iterate has *generators*.  Any driver can be made into a generator by writing `generate` in place of `for`.  A generator's variable doesn't change until you call `next` on it, and `next` returns the new value.

### In the REPL

```lisp
(iter (for name in '(mike jill duke ben anne))
      (when (> (length (string name)) 3)
        (for n from 1)
        (collect (list n name))))

(iter (for name in '(mike jill duke ben anne))
      (generate n from 1)
      (when (> (length (string name)) 3)
        (collect (list (next n) name))))

(iter (for name in '(mike jill duke ben anne))
      (for n from 1)
      (when (> (length (string name)) 3)
        (collect (list n name))))

(iter (for name in '(mike jill ben))
      (generate brother in '(jubal duke))
      (collect (list name (next brother))))
```

### What You Should See

```lisp
* (iter (for name in '(mike jill duke ben anne))
        (when (> (length (string name)) 3)
          (for n from 1)
          (collect (list n name))))
;; Error (SIMPLE-ERROR): Iterate, in (FOR N FROM 1): Clause can occur only at top-level

* (iter (for name in '(mike jill duke ben anne))
        (generate n from 1)
        (when (> (length (string name)) 3)
          (collect (list (next n) name))))
((1 MIKE) (2 JILL) (3 DUKE) (4 ANNE))

* (iter (for name in '(mike jill duke ben anne))
        (for n from 1)
        (when (> (length (string name)) 3)
          (collect (list n name))))
((1 MIKE) (2 JILL) (3 DUKE) (5 ANNE))

* (iter (for name in '(mike jill ben))
        (generate brother in '(jubal duke))
        (collect (list name (next brother))))
((MIKE JUBAL) (JILL DUKE))
```

The first form tries to do the job with an ordinary driver inside a `when`, so that it would only count the long names.  Iterate won't allow it, as you saw at the end of the last exercise: its manual requires every driver to appear at the *top level* of the `iter` form, not nested inside another form, and the error message says so.  (A `progn` is the one exception; forms inside a `progn` still count as top level, as they do in Common Lisp itself.)

The second form does the same job with a generator.  `generate n from 1` sets up a counter, but it doesn't step it; `(next n)` steps it and returns its new value, and that only happens inside the `when`, for the names longer than three letters.  So the long names are numbered 1, 2, 3 and 4, with no gaps.  Compare that with the third form, where `n` is an ordinary driver and counts every name, so the numbers skip 4 where `BEN` was left out.

A generator can still run out, just like a driver, and when you call `next` on one that has nothing left, the `iter` ends, as if a driver had run out at that point.  In the last form, each name gets the next of two brothers from a second list.  There are three names but only two brothers, so the third call to `next` ends the iteration, and `BEN` is never collected.

Every driver you've seen so far, and every driver you'll write yourself in Exercise 1.18.22, can be used as a generator.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-06-driver-placement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-08-previous/">Next &raquo;</a><li>
</ul>
