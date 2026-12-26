<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Loop Invariants</li>
</ol>

## Exercise 2.3.12

# Loop Invariants


Structure is what makes it possible to reason about a program, and the place where reasoning pays most is a loop.  The tool is the *loop invariant*: a statement about the loop's variables that's true before the first pass, and that each pass keeps true.  If it is, then it's still true when the loop stops, and together with the test that stopped the loop, it tells you what the loop has done.  To know that the loop stops at all, you need a *variant*: a whole number that's never negative, and that every pass makes smaller.

Here's a binary search with both written into it as `assert` forms, from Exercise 1.19.3.  The invariant is that every element before `low` is less than the target, and every element from `high` on is at least the target; the variant is `(- high low)`.

### In the REPL

```lisp
(defun search-sorted (vector target)
  "Return the index of TARGET in VECTOR, which is sorted, or NIL.  Check
the loop's invariant and variant on every pass."
  (let ((low 0) (high (length vector)))
    (loop while (< low high)
          do (let ((middle (floor (+ low high) 2))
                   (size (- high low)))
               (if (< (aref vector middle) target)
                   (setf low (1+ middle))
                   (setf high middle))
               (assert (and (every (lambda (x) (< x target)) (subseq vector 0 low))
                            (every (lambda (x) (>= x target)) (subseq vector high)))
                       () "The invariant failed at ~D..~D." low high)
               (assert (< (- high low) size)
                       () "The search stopped shrinking at ~D..~D." low high)))
    (if (and (< low (length vector)) (= (aref vector low) target))
        low
        nil)))

(defparameter *depths* #(3 8 15 22 30 41 57))

(mapcar (lambda (target) (search-sorted *depths* target)) '(3 22 57 10 99))

(defun search-sorted-wrong (vector target)
  "A binary search with a bug, and the same checks as SEARCH-SORTED."
  (let ((low 0) (high (length vector)))
    (loop while (< low high)
          do (let ((middle (floor (+ low high) 2))
                   (size (- high low)))
               (if (< (aref vector middle) target)
                   (setf low middle)
                   (setf high middle))
               (assert (< (- high low) size)
                       () "The search stopped shrinking at ~D..~D." low high)))
    (if (and (< low (length vector)) (= (aref vector low) target))
        low
        nil)))

(search-sorted-wrong *depths* 3)

(search-sorted-wrong *depths* 22)
```

### What You Should See

```lisp
* (defun search-sorted (vector target)
    "Return the index of TARGET in VECTOR, which is sorted, or NIL.  Check
the loop's invariant and variant on every pass."
    (let ((low 0) (high (length vector)))
      (loop while (< low high)
            do (let ((middle (floor (+ low high) 2))
                     (size (- high low)))
                 (if (< (aref vector middle) target)
                     (setf low (1+ middle))
                     (setf high middle))
                 (assert (and (every (lambda (x) (< x target)) (subseq vector 0 low))
                              (every (lambda (x) (>= x target)) (subseq vector high)))
                         () "The invariant failed at ~D..~D." low high)
                 (assert (< (- high low) size)
                         () "The search stopped shrinking at ~D..~D." low high)))
      (if (and (< low (length vector)) (= (aref vector low) target))
          low
          nil)))
SEARCH-SORTED

* (defparameter *depths* #(3 8 15 22 30 41 57))
*DEPTHS*

* (mapcar (lambda (target) (search-sorted *depths* target)) '(3 22 57 10 99))
(0 3 6 NIL NIL)

* (defun search-sorted-wrong (vector target)
    "A binary search with a bug, and the same checks as SEARCH-SORTED."
    (let ((low 0) (high (length vector)))
      (loop while (< low high)
            do (let ((middle (floor (+ low high) 2))
                     (size (- high low)))
                 (if (< (aref vector middle) target)
                     (setf low middle)
                     (setf high middle))
                 (assert (< (- high low) size)
                         () "The search stopped shrinking at ~D..~D." low high)))
      (if (and (< low (length vector)) (= (aref vector low) target))
          low
          nil)))
SEARCH-SORTED-WRONG

* (search-sorted-wrong *depths* 3)
0

* (search-sorted-wrong *depths* 22)
;; Error (SIMPLE-ERROR): The search stopped shrinking at 2..3.
```

When the loop in `search-sorted` stops, `low` equals `high`, so the invariant says that everything before `low` is too small and everything from `low` on is big enough.  If the target is anywhere, it's at `low`, and the last test only has to look there.  That's an argument about the whole loop that you can make without tracing a single run, and it's only possible because the loop has one way in and one way out.

`search-sorted-wrong` sets `low` to `middle` instead of one past it.  It works for some targets, which is why bugs like this survive testing, but when the range is down to two elements and the target is in the upper one, `middle` equals `low`, and the range stops shrinking.  Without the variant check, the loop would run forever; with it, the `assert` stops it, and names the range where it got stuck.

The invariant check costs a pass over the vector each time, so you'd take it out of a search that has to be fast, and keep it in a comment instead.  The habit of finding the invariant is the part to keep.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-11-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-13-refinement/">Next &raquo;</a><li>
</ul>
