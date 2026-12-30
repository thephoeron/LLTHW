<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Sorting in Parallel</li>
</ol>

## Exercise 2.20.17

# Sorting in Parallel


The Beanstalk lifts loads of cargo into orbit, and Friday schedules them, heaviest first or lightest first, depending on the orbit.  Sorting on a data-parallel machine needs an algorithm whose every step is the same operation in every processor, and the simplest is *odd-even transposition sort*.  It goes in rounds.  In an even round, processors 0 and 1 compare their values and swap them if they're out of order, and so do 2 and 3, 4 and 5, and so on, all at once; in an odd round, the pairs are 1 and 2, 3 and 4, and so on.  After as many rounds as there are processors, the values are sorted.

Each round is two `news!!` steps, to bring in each processor's left and right neighbours' values, and one `parallel` expression, in which every processor decides whether it's the left or the right of a pair this round, and keeps the smaller or the larger value accordingly.  The round number is a constant in every processor, passed as a pvar made with `!!`, since `parallel` accepts only named pvars and constants.  The first and last processors have no partner on one side, so they take part only when they're the inner member of a pair, and the wrap-around of `news!!` never matters.

Create `sort.lisp`:

```lisp
;;;; sort.lisp --- odd-even transposition sort, on the simulated machine

(defun sort!! (loads)
  "Return a pvar of LOADS, a pvar of numbers, sorted into ascending order across the processors, by
odd-even transposition: as many rounds as there are processors, each comparing neighbouring pairs at once."
  (let ((last-processor (!! (1- *processors*))))
    (dotimes (round *processors* loads)
      (let ((right (news!! loads 1))
            (left (news!! loads -1))
            (round-number (!! round)))
        (setf loads
              (parallel (loads right left round-number last-processor)
                (if (evenp (+ address round-number))
                    (if (< address last-processor) (min loads right) loads)
                    (if (> address 0) (max loads left) loads))))))))
```

### In the REPL

```lisp
(load "para.lisp")

(load "parallel.lisp")

(load "sort.lisp")

(boot 12)

(defparameter *loads* (parallel () (+ 100 (mod (* address 37) 23))))

(ppp *loads*)

(let ((before *steps*))
  (ppp (sort!! *loads*))
  (- *steps* before))

(boot 64)

(let ((loads (parallel () (mod (* address 7919) 101))))
  (let ((before *steps*)
        (sorted (sort!! loads)))
    (list (- *steps* before)
          (equalp (pvar-values sorted) (sort (copy-seq (pvar-values loads)) #'<)))))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (load "parallel.lisp")
T

* (load "sort.lisp")
T

* (boot 12)
12

* (defparameter *loads* (parallel () (+ 100 (mod (* address 37) 23))))
*LOADS*

* (ppp *loads*)
100 114 105 119 110 101 115 106 120 111 102 116

* (let ((before *steps*))
    (ppp (sort!! *loads*))
    (- *steps* before))
100 101 102 105 106 110 111 114 115 116 119 120
36

* (boot 64)
64

* (let ((loads (parallel () (mod (* address 7919) 101))))
    (let ((before *steps*)
          (sorted (sort!! loads)))
      (list (- *steps* before)
            (equalp (pvar-values sorted) (sort (copy-seq (pvar-values loads)) #'<)))))
(192 T)
```

Twelve loads sorted in 36 steps: twelve rounds of three steps each.  Sixty-four loads took 192 steps, and came out in the same order as Common Lisp's `sort` put them, which is the check that matters.  A sequential sort of n values needs on the order of n log n comparisons; the parallel sort needs only about 3n steps, each doing n comparisons at once, so it does more work in all, n² comparisons, but finishes sooner, given enough processors.

That trade, more total work for fewer steps, is typical of data-parallel algorithms, and the next exercise measures it.  Faster parallel sorts exist, such as *bitonic sort*, which needs only about (log n)² steps, using router communication instead of neighbours; the Connection Machine's *Lisp provided sorting and ranking as built-in operations, built on such algorithms.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-16-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-18-costs/">Next &raquo;</a><li>
</ul>
