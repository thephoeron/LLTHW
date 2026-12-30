<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Hygiene by Hand</li>
</ol>

## Exercise 2.7.3

# Hygiene by Hand


Exercise 1.11.18 showed the two ways a macro can go wrong with names.  It can *capture* a variable: introduce a name in its expansion that hides one the user wrote.  And it can *evaluate an argument more than once*, so that an argument with a side effect happens twice.  Some languages make their macros *hygienic* automatically; Common Lisp leaves it to you, and gives you the tools.  `gensym` makes a fresh, uninterned symbol that no user's code can mention; Alexandria's `with-gensyms` makes several at once; and `once-only` makes sure each argument is evaluated exactly once, in order.

Here's a `with-timing` macro, which runs a body and reports how long it took, written three times.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defmacro with-timing-1 ((label) &body body)
  "Run BODY, and print LABEL and how long it took.  Captures START."
  `(let ((start (get-internal-real-time)))
     (multiple-value-prog1 (progn ,@body)
       (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) start)))))

(let ((start "the beginning"))
  (with-timing-1 ("Reading")
    start))

(defmacro with-timing-2 ((label) &body body)
  "Run BODY, and print LABEL and how long it took.  Evaluates LABEL late."
  (alexandria:with-gensyms (start)
    `(let ((,start (get-internal-real-time)))
       (multiple-value-prog1 (progn ,@body)
         (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) ,start))))))

(let ((start "the beginning"))
  (with-timing-2 ("Reading")
    start))

(let ((n 0))
  (with-timing-2 ((format nil "Step ~D" (incf n)))
    (incf n)))

(defmacro with-timing ((label) &body body)
  "Run BODY, and print LABEL and how long it took.  LABEL is evaluated first, once."
  (alexandria:with-gensyms (start)
    (alexandria:once-only (label)
      `(let ((,start (get-internal-real-time)))
         (multiple-value-prog1 (progn ,@body)
           (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) ,start)))))))

(let ((n 0))
  (with-timing ((format nil "Step ~D" (incf n)))
    (incf n)))
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defmacro with-timing-1 ((label) &body body)
    "Run BODY, and print LABEL and how long it took.  Captures START."
    `(let ((start (get-internal-real-time)))
       (multiple-value-prog1 (progn ,@body)
         (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) start)))))
WITH-TIMING-1

* (let ((start "the beginning"))
    (with-timing-1 ("Reading")
      start))
Reading took 0 units.
588001

* (defmacro with-timing-2 ((label) &body body)
    "Run BODY, and print LABEL and how long it took.  Evaluates LABEL late."
    (alexandria:with-gensyms (start)
      `(let ((,start (get-internal-real-time)))
         (multiple-value-prog1 (progn ,@body)
           (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) ,start))))))
WITH-TIMING-2

* (let ((start "the beginning"))
    (with-timing-2 ("Reading")
      start))
Reading took 0 units.
"the beginning"

* (let ((n 0))
    (with-timing-2 ((format nil "Step ~D" (incf n)))
      (incf n)))
Step 2 took 0 units.
1

* (defmacro with-timing ((label) &body body)
    "Run BODY, and print LABEL and how long it took.  LABEL is evaluated first, once."
    (alexandria:with-gensyms (start)
      (alexandria:once-only (label)
        `(let ((,start (get-internal-real-time)))
           (multiple-value-prog1 (progn ,@body)
             (format t "~&~A took ~D units.~%" ,label (- (get-internal-real-time) ,start)))))))
WITH-TIMING

* (let ((n 0))
    (with-timing ((format nil "Step ~D" (incf n)))
      (incf n)))
Step 1 took 0 units.
2
```

The first version binds a variable called `start` around the body, so the user's `start` inside it is hidden, and the body returns a number of time units instead of "the beginning".  That's capture.  The second version uses a gensym, which can't clash with anything, so the user's `start` comes through.

But the second version evaluates `label` after the body, because that's where it appears in the expansion.  The label's `(incf n)` runs second, so it says "Step 2" for the first step.  `once-only` in the third version binds the label's value to a gensym before anything else runs, so the label is evaluated first, and once: "Step 1".  The times will be 0 or close to it on your computer, since the bodies do almost nothing.

These are the two rules of hygiene by hand: every name a macro introduces is a gensym, unless capturing it is the macro's documented purpose, and every argument that might have side effects is evaluated once, in the order it was written.  `with-gensyms` and `once-only` make both rules a line each.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-02-expansion-time/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-04-lambda-lists/">Next &raquo;</a><li>
</ul>
