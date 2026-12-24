<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Pure Functional Programming</li>
</ol>

## Exercise 2.1.11

# Pure Functional Programming


In a *pure functional* frame, a function's result depends on nothing but its arguments, and calling it changes nothing.  There's no assignment, and no data structure is ever changed after it's made: to "change" the stock, you make a new stock that differs from the old one, and the old one is still there, exactly as it was.  You've written plenty of functions like this already; the frame is the decision to write *only* functions like this, in some part of a program.

Here is the stockroom again, with the stock kept as a list that's never changed.  `take` returns a new stock, and `remove-if` and `cons` build it without touching the one you gave them.

### In the REPL

```lisp
(defparameter *stock* '((flour . 10) (eggs . 12) (milk . 2)))

(defun take (stock item amount)
  "Return a new stock like STOCK, with AMOUNT less of ITEM."
  (cons (cons item (- (cdr (assoc item stock)) amount))
        (remove item stock :key #'car)))

(defparameter *monday* (take *stock* 'eggs 6))

(defparameter *tuesday* (take *monday* 'eggs 6))

(list (cdr (assoc 'eggs *stock*))
      (cdr (assoc 'eggs *monday*))
      (cdr (assoc 'eggs *tuesday*)))

(defun days-of (stock item per-day)
  "Return how many whole days ITEM in STOCK lasts at PER-DAY a day."
  (if (< (cdr (assoc item stock)) per-day)
      0
      (1+ (days-of (take stock item per-day) item per-day))))

(days-of *stock* 'eggs 5)

(equal (take *stock* 'eggs 6) (take *stock* 'eggs 6))
```

### What You Should See

```lisp
* (defparameter *stock* '((flour . 10) (eggs . 12) (milk . 2)))
*STOCK*

* (defun take (stock item amount)
    "Return a new stock like STOCK, with AMOUNT less of ITEM."
    (cons (cons item (- (cdr (assoc item stock)) amount))
          (remove item stock :key #'car)))
TAKE

* (defparameter *monday* (take *stock* 'eggs 6))
*MONDAY*

* (defparameter *tuesday* (take *monday* 'eggs 6))
*TUESDAY*

* (list (cdr (assoc 'eggs *stock*))
        (cdr (assoc 'eggs *monday*))
        (cdr (assoc 'eggs *tuesday*)))
(12 6 0)

* (defun days-of (stock item per-day)
    "Return how many whole days ITEM in STOCK lasts at PER-DAY a day."
    (if (< (cdr (assoc item stock)) per-day)
        0
        (1+ (days-of (take stock item per-day) item per-day))))
DAYS-OF

* (days-of *stock* 'eggs 5)
2

* (equal (take *stock* 'eggs 6) (take *stock* 'eggs 6))
T
```

`*stock*` still has its twelve eggs after both days, and each day's stock is a value of its own, so you can compare Monday with Tuesday, or go back to Monday, without having saved anything.  `days-of` has no loop and no counter: it's a recursive definition, which says that the number of days is zero if there isn't enough for one day, and otherwise one more than the days left after taking a day's worth.

The last form is the property that makes the frame worth having.  Calling `take` twice with the same arguments gives results that are `equal`, every time, so you can test it once, in isolation, and know what it does everywhere.  That's what you used in Chapter 1.30's tests, when `scale-recipe` went both ways.  Chapter 2.4 covers pure functional programming in full: immutable data, recursion and folds, functions as values, and how to keep a pure core inside a program that still has to do things.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-10-structured/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-12-clos/">Next &raquo;</a><li>
</ul>
