<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">A Seating Plan</li>
</ol>

## Exercise 2.17.17

# A Seating Plan


The problem from the chapter's introduction: nine guests at a banquet, around one round table with nine seats, numbered 1 to 9, where seat 9 is next to seat 1.  Iunio has seat 1, as head of the table; Kip and Peewee sit together; the Mother Thing sits next to Ace, and Tim next to Wormface; Oscar sits next to Iunio; and Mr. Charton and Oscar aren't seated together.  The preferences are this exercise's invention, not the book's.

That's the whole of the program, once Slipstick is there: a function saying which seats are next to each other, and a `solve` form that's little more than the paragraph above.

Create `banquet.lisp`:

```lisp
;;;; banquet.lisp --- seating the guests at a banquet, stated in Slipstick, from solve.lisp

(defparameter *seats* 9
  "How many seats there are around the table.")

(defun next-to-p (a b)
  "Return true if seats A and B are next to each other around the table."
  (let ((difference (abs (- a b))))
    (or (= difference 1) (= difference (1- *seats*)))))

(defun seating-plans ()
  "Return every seating plan for the banquet, as alists of guests and seats."
  (solve-all ((iunio 1 1)
              (kip 1 9) (peewee 1 9) (mother-thing 1 9) (ace 1 9)
              (tim 1 9) (wormface 1 9) (charton 1 9) (oscar 1 9))
    (distinct iunio kip peewee mother-thing ace tim wormface charton oscar)
    (next-to-p kip peewee)
    (next-to-p mother-thing ace)
    (next-to-p tim wormface)
    (next-to-p oscar iunio)
    (not (next-to-p charton oscar))))

(defun print-plan (plan)
  "Print PLAN, an alist of guests and seats, around the table from seat 1."
  (format t "~{~A~^, ~}~%"
          (mapcar (lambda (pair) (string-capitalize (car pair)))
                  (sort (copy-list plan) #'< :key #'cdr))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "solve.lisp")

(load "banquet.lisp")

(defparameter *plans* (seating-plans))

(length *plans*)

*tries*

(print-plan (first *plans*))

(print-plan (first (last *plans*)))

(count-if (lambda (plan) (= (cdr (assoc 'oscar plan)) 2)) *plans*)
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "solve.lisp")
T

* (load "banquet.lisp")
T

* (defparameter *plans* (seating-plans))
*PLANS*

* (length *plans*)
288

* *tries*
1247

* (print-plan (first *plans*))
Iunio, Oscar, Kip, Peewee, Charton, Mother-Thing, Ace, Tim, Wormface
NIL

* (print-plan (first (last *plans*)))
Iunio, Wormface, Tim, Ace, Mother-Thing, Charton, Peewee, Kip, Oscar
NIL

* (count-if (lambda (plan) (= (cdr (assoc 'oscar plan)) 2)) *plans*)
144
```

The program finds every plan, and there are 288 of them, because the constraints leave much free: Oscar can sit on either side of Iunio, and each pair can sit either way round, and the pairs can go in any order around the table.  Half the plans put Oscar in seat 2, and the other half are their mirror images, with Oscar in seat 9.  A host who wanted one plan would add preferences until one was left, and a host who wanted the plan most guests liked would give each preference a cost and use branch and bound, from Exercise 2.17.10.

`seating-plans` is a function whose body is a `solve-all` form, so the problem is checked, and compiled, when the file is loaded, and the work done at run time is only the search.  Nothing in the problem says how to search, and none of the code that does would change if the table had twelve seats and twelve guests, which is the point of the paradigm.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-16-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-18-costs/">Next &raquo;</a><li>
</ul>
