<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Guarded Commands</li>
</ol>

## Extra Credit Exercise 2.3.21

# Guarded Commands


In 1975, Dijkstra proposed two structures of a different kind (*Communications of the ACM* 18(8)).  Each is a set of *guarded commands*: a guard, which is a test, and a command to run when it's true.  His `if` runs the command of one guard that's true, and if more than one is true, it may choose any of them; if none is true, the program aborts.  His `do` keeps running the command of a true guard, chosen the same way, until no guard is true.  Leaving the choice open is the point: a program written this way doesn't depend on the order of its tests, so each branch can be checked on its own.

Both are short macros in Lisp.  The choice uses `random`, so that nothing about the program can depend on the order.

### In the REPL

```lisp
(defun choose-true (guards)
  "Return the position of one true value in GUARDS, chosen at random, or NIL."
  (let ((true (loop for guard in guards
                    for i from 0
                    when guard collect i)))
    (and true (nth (random (length true)) true))))

(defmacro guarded-if (&body clauses)
  "Run the body of one clause in CLAUSES whose guard is true, chosen at
random.  Signal an error if none is."
  `(case (choose-true (list ,@(mapcar #'first clauses)))
     ,@(loop for (nil . body) in clauses
             for i from 0
             collect `(,i ,@body))
     (t (error "No guard is true."))))

(defmacro guarded-do (&body clauses)
  "Run the body of a clause in CLAUSES whose guard is true, chosen at random,
until no guard is true."
  (let ((block (gensym "DO")))
    `(block ,block
       (loop (case (choose-true (list ,@(mapcar #'first clauses)))
               ,@(loop for (nil . body) in clauses
                       for i from 0
                       collect `(,i ,@body))
               (t (return-from ,block)))))))

(defun larger (x y)
  "Return the larger of X and Y."
  (guarded-if
    ((>= x y) x)
    ((>= y x) y)))

(list (larger 3 8) (larger 8 3) (larger 5 5))

(defun euclid (a b)
  "Return the greatest common divisor of the positive integers A and B."
  (guarded-do
    ((> a b) (setf a (- a b)))
    ((> b a) (setf b (- b a))))
  a)

(list (euclid 12 18) (euclid 1071 462) (euclid 7 7))

(guarded-if
  ((< 1 0) :impossible))
```

### What You Should See

```lisp
* (defun choose-true (guards)
    "Return the position of one true value in GUARDS, chosen at random, or NIL."
    (let ((true (loop for guard in guards
                      for i from 0
                      when guard collect i)))
      (and true (nth (random (length true)) true))))
CHOOSE-TRUE

* (defmacro guarded-if (&body clauses)
    "Run the body of one clause in CLAUSES whose guard is true, chosen at
random.  Signal an error if none is."
    `(case (choose-true (list ,@(mapcar #'first clauses)))
       ,@(loop for (nil . body) in clauses
               for i from 0
               collect `(,i ,@body))
       (t (error "No guard is true."))))
GUARDED-IF

* (defmacro guarded-do (&body clauses)
    "Run the body of a clause in CLAUSES whose guard is true, chosen at random,
until no guard is true."
    (let ((block (gensym "DO")))
      `(block ,block
         (loop (case (choose-true (list ,@(mapcar #'first clauses)))
                 ,@(loop for (nil . body) in clauses
                         for i from 0
                         collect `(,i ,@body))
                 (t (return-from ,block)))))))
GUARDED-DO

* (defun larger (x y)
    "Return the larger of X and Y."
    (guarded-if
      ((>= x y) x)
      ((>= y x) y)))
LARGER

* (list (larger 3 8) (larger 8 3) (larger 5 5))
(8 8 5)

* (defun euclid (a b)
    "Return the greatest common divisor of the positive integers A and B."
    (guarded-do
      ((> a b) (setf a (- a b)))
      ((> b a) (setf b (- b a))))
    a)
EUCLID

* (list (euclid 12 18) (euclid 1071 462) (euclid 7 7))
(6 21 7)

* (guarded-if
    ((< 1 0) :impossible))
;; Error (SIMPLE-ERROR): No guard is true.
```

`larger` has two guards that overlap when the numbers are equal, and it doesn't matter which one runs then, because both return the same thing; the program is correct because each branch is correct where its guard is true, not because of the order of the tests.  `euclid` is Euclid's algorithm in its oldest form, with subtraction: while the two numbers differ, take the smaller from the larger.  When they're equal, no guard is true, the loop stops, and both are the greatest common divisor, 6, 21 and 7.  The last form has no true guard, and Dijkstra's rule is that such a program aborts, which here is an error.

Guarded commands push structured programming towards proof: with the order of tests removed, what's left is the invariant and the variant from Exercise 2.3.12, and each guarded command has to keep the one and shrink the other.  They never caught on as a way to write everyday programs, but their idea of a choice that doesn't depend on order turns up again in Part Two, in the logic and concurrent frames, where the order really isn't yours to choose.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-20-finding-loops/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-00-pure-functional/">Next &raquo;</a><li>
</ul>
