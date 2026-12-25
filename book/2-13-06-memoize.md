<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Memoizing Any Function</li>
</ol>

## Exercise 2.13.6

# Memoizing Any Function


Writing the table into each function by hand is repetitive, and mixes caching into code that's about something else.  Since functions are values, from Chapter 1.10, a function can do it for any other function: `memoize` takes a function's name, wraps its current definition in a closure that consults a table, and installs the wrapper in its place with `(setf fdefinition)`.  The original definition is untouched, and the wrapper calls it only for arguments it hasn't seen.

It works for recursive functions too, but only because their recursive calls go through the name, as an ordinary call does: the inner calls find the wrapper, not the original.  Exercise 2.11.5 showed the same thing about redefining a function in a running program.

### In the REPL

```lisp
(defparameter *calls* 0
  "How many times WAYS has been called.")

(defun ways (amount notes)
  "Return how many ways there are to make AMOUNT from NOTES, a list of note values, largest first."
  (incf *calls*)
  (cond ((zerop amount) 1)
        ((or (minusp amount) (null notes)) 0)
        (t (+ (ways (- amount (first notes)) notes)
              (ways amount (rest notes))))))

(defun memoize (name)
  "Replace the global function NAME with one that remembers its results by EQUAL argument lists, and return NAME."
  (let ((original (fdefinition name))
        (table (make-hash-table :test 'equal)))
    (setf (fdefinition name)
          (lambda (&rest arguments)
            (multiple-value-bind (value found) (gethash arguments table)
              (if found
                  value
                  (setf (gethash arguments table) (apply original arguments))))))
    name))

(memoize 'ways)

(setf *calls* 0)

(ways 300 '(20 10 5 2 1))

*calls*

(setf *calls* 0)

(ways 300 '(20 10 5 2 1))

*calls*
```

### What You Should See

```lisp
* (defparameter *calls* 0
    "How many times WAYS has been called.")
*CALLS*

* (defun ways (amount notes)
    "Return how many ways there are to make AMOUNT from NOTES, a list of note values, largest first."
    (incf *calls*)
    (cond ((zerop amount) 1)
          ((or (minusp amount) (null notes)) 0)
          (t (+ (ways (- amount (first notes)) notes)
                (ways amount (rest notes))))))
WAYS

* (defun memoize (name)
    "Replace the global function NAME with one that remembers its results by EQUAL argument lists, and return NAME."
    (let ((original (fdefinition name))
          (table (make-hash-table :test 'equal)))
      (setf (fdefinition name)
            (lambda (&rest arguments)
              (multiple-value-bind (value found) (gethash arguments table)
                (if found
                    value
                    (setf (gethash arguments table) (apply original arguments))))))
      name))
MEMOIZE

* (memoize 'ways)
WAYS

* (setf *calls* 0)
0

* (ways 300 '(20 10 5 2 1))
215256

* *calls*
1009

* (setf *calls* 0)
0

* (ways 300 '(20 10 5 2 1))
215256

* *calls*
0
```

The memoized `ways` gave the same answer with 1009 calls of the original, one for each different question, which is the number of entries the hand-written version's table held in the last exercise.  Asking again cost no calls of the original at all, because the whole question was already in the table.  `*calls*` counts calls of the original definition only, since the wrapper doesn't touch it.

`memoize` returns the name, and leaves no way back to the original, which is fine at the REPL and awkward in a program: a fuller version would keep the original, and offer to put it back and to clear the table, as the `function-cache` library does, with options for how big the table may grow and how long its answers stay valid.  The approach also has the limit of Exercise 2.11.13: a function that's been inlined into its callers can't be memoized for them, because they no longer call it by name.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-05-memoization/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-07-memo-limits/">Next &raquo;</a><li>
</ul>
