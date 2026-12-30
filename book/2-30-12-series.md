<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Watches Without End</li>
</ol>

## Exercise 2.30.12

# Watches Without End


A ship's watches don't end with the day: the first watch of day two follows the dog watch of day one, and so on, for as long as the ship sails.  Chapter 2.8's Series library represents a sequence like that directly, as an *unbounded series*, which is only ever computed as far as something asks.  `scan-range` with only a `:from` counts up forever; `map-fn` turns each count into a day and a watch; and `subseries` takes as many as are wanted, from where they're wanted, which `collect` gathers into a list.  Series fuses the pipeline into one loop when it can, so the unbounded part is never more than an idea.

`watches-from` returns the watches from a given watch of a given day onwards, which is what a watch bill for several days, or a question like "when is my next watch?", needs.

Create `days.lisp`:

```lisp
(in-package :watch-bill)

(defun watches-from (day watch count)
  "Return the COUNT watches from WATCH on DAY onwards, as (day watch) lists, from an unbounded series of every watch of every day."
  (let ((start (+ (* (length *watches*) (1- day)) (position watch *watches*))))
    (series:collect
      (series:subseries
       (series:map-fn t
                      (lambda (index)
                        (list (1+ (floor index (length *watches*)))
                              (nth (mod index (length *watches*)) *watches*)))
                      (series:scan-range :from start))
       0 count))))
```

Add the component `days` to `watch-bill.asd`, after `repairs`.

Add to the exports in `package.lisp`:

```lisp
#:watches-from
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(watches-from 1 'first 3)

(watches-from 1 'afternoon 4)

(watches-from 100 'dog 2)

(length (watches-from 1 'first 600))

(last (watches-from 1 'first 600))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (watches-from 1 'first 3)
((1 FIRST) (1 MIDDLE) (1 MORNING))

* (watches-from 1 'afternoon 4)
((1 AFTERNOON) (1 DOG) (2 FIRST) (2 MIDDLE))

* (watches-from 100 'dog 2)
((100 DOG) (101 FIRST))

* (length (watches-from 1 'first 600))
600

* (last (watches-from 1 'first 600))
((100 DOG))
```

The first three watches of day one, then the afternoon and dog watches of day one running on into day two, then the dog watch of day one hundred and the first watch of day one hundred and one.  Six hundred watches is exactly a hundred days, ending with the dog watch of day one hundred; the series was unbounded, and it computed six hundred elements because six hundred were asked for.

### Your Own Schedule

Find the unbounded sequence in your schedule, shifts, weeks, rounds of a tournament, and write it as an unbounded series, with a function that takes as much of it as a question needs.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-11-repairs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-13-day/">Next &raquo;</a><li>
</ul>
