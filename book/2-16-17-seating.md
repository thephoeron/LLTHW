<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-constraint/">Constraint Programming</a></li>
  <li class="active">A Seating Plan</li>
</ol>

## Exercise 2.16.17

# A Seating Plan


The problem from the chapter's introduction: Lazarus Long's family at a banquet, around one round table with nine seats, numbered 1 to 9, where seat 9 is next to seat 1.  Lazarus has seat 1, as head of the table; the twins, Lapis Lazuli and Lorelei Lee, sit together; Ira sits next to his daughter Hamadryad, and Ishtar next to Galahad; Minerva sits next to Lazarus; and Tamara and Minerva aren't seated together.  The preferences are this exercise's invention, not the book's.

That's the whole of the program, once the language is there: a function saying which seats are next to each other, and a `solve` form that's little more than the paragraph above.

Create `banquet.lisp`:

```lisp
;;;; banquet.lisp --- seating Lazarus Long's family, stated with the language in solve.lisp

(defparameter *seats* 9
  "How many seats there are around the table.")

(defun next-to-p (a b)
  "Return true if seats A and B are next to each other around the table."
  (let ((difference (abs (- a b))))
    (or (= difference 1) (= difference (1- *seats*)))))

(defun seating-plans ()
  "Return every seating plan for the banquet, as alists of guests and seats."
  (solve-all ((lazarus 1 1)
              (lapis 1 9) (lorelei 1 9) (ira 1 9) (hamadryad 1 9)
              (ishtar 1 9) (galahad 1 9) (tamara 1 9) (minerva 1 9))
    (distinct lazarus lapis lorelei ira hamadryad ishtar galahad tamara minerva)
    (next-to-p lapis lorelei)
    (next-to-p ira hamadryad)
    (next-to-p ishtar galahad)
    (next-to-p minerva lazarus)
    (not (next-to-p tamara minerva))))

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

(count-if (lambda (plan) (= (cdr (assoc 'minerva plan)) 2)) *plans*)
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
Lazarus, Minerva, Lapis, Lorelei, Tamara, Ira, Hamadryad, Ishtar, Galahad
NIL

* (print-plan (first (last *plans*)))
Lazarus, Galahad, Ishtar, Hamadryad, Ira, Tamara, Lorelei, Lapis, Minerva
NIL

* (count-if (lambda (plan) (= (cdr (assoc 'minerva plan)) 2)) *plans*)
144
```

The program finds every plan, and there are 288 of them, because the constraints leave much free: Minerva can sit on either side of Lazarus, and each pair can sit either way round, and the pairs can go in any order around the table.  Half the plans put Minerva in seat 2, and the other half are their mirror images, with Minerva in seat 9.  A host who wanted one plan would add preferences until one was left, and a host who wanted the plan most guests liked would give each preference a cost and use branch and bound, from Exercise 2.16.10.

`seating-plans` is a function whose body is a `solve-all` form, so the problem is checked, and compiled, when the file is loaded, and the work done at run time is only the search.  Nothing in the problem says how to search, and none of the code that does would change if the table had twelve seats and twelve guests, which is the point of the paradigm.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-16-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-18-costs/">Next &raquo;</a><li>
</ul>
