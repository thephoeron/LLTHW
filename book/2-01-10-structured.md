<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Structured Programming</li>
</ol>

## Exercise 2.1.10

# Structured Programming


In 1968, Edsger Dijkstra argued that the unrestricted `GOTO` made programs too hard to reason about, because a label could be reached from anywhere, and to understand the code after it, you had to know every way it might have been reached.  *Structured programming* is imperative programming with its control flow tamed: a program is built from blocks with one way in, and the only jumps are the ones the structure allows, such as leaving a loop early.

Common Lisp's `tagbody` is as unstructured as `GOTO`, but you rarely see it, because `loop`, `dolist` and `do` are built on it for you.  What you use instead are structured exits: `block` names a piece of code, and `return-from` leaves it, carrying a value out, and nothing else can jump in.  Here is the stockroom from the last exercise, checked by a function that stops at the first item that's running low.

### In the REPL

```lisp
(defparameter *stock* (list (cons 'flour 10) (cons 'eggs 12) (cons 'milk 2)))

(defun first-low-item (stock limit)
  "Return the first item in STOCK with less than LIMIT left, or NIL."
  (dolist (entry stock nil)
    (when (< (cdr entry) limit)
      (return-from first-low-item (car entry)))))

(first-low-item *stock* 5)

(first-low-item *stock* 1)

(defun days-of-milk (stock per-day)
  "Return how many days the milk in STOCK lasts at PER-DAY a day."
  (block counting
    (let ((milk (cdr (assoc 'milk stock))))
      (when (zerop per-day)
        (return-from counting :forever))
      (floor milk per-day))))

(days-of-milk *stock* 1)

(days-of-milk *stock* 0)
```

### What You Should See

```lisp
* (defparameter *stock* (list (cons 'flour 10) (cons 'eggs 12) (cons 'milk 2)))
*STOCK*

* (defun first-low-item (stock limit)
    "Return the first item in STOCK with less than LIMIT left, or NIL."
    (dolist (entry stock nil)
      (when (< (cdr entry) limit)
        (return-from first-low-item (car entry)))))
FIRST-LOW-ITEM

* (first-low-item *stock* 5)
MILK

* (first-low-item *stock* 1)
NIL

* (defun days-of-milk (stock per-day)
    "Return how many days the milk in STOCK lasts at PER-DAY a day."
    (block counting
      (let ((milk (cdr (assoc 'milk stock))))
        (when (zerop per-day)
          (return-from counting :forever))
        (floor milk per-day))))
DAYS-OF-MILK

* (days-of-milk *stock* 1)
2
0

* (days-of-milk *stock* 0)
:FOREVER
```

`first-low-item` leaves its loop, and its function, as soon as it finds the milk, and `return-from` carries the answer out.  Every `defun` has an implicit block named after the function, so `return-from first-low-item` is a structured exit from the whole function, and there's only one place it can go: back to whoever called it.  `days-of-milk` names its own block, `counting`, and leaves it early when there's nothing to divide by.  `floor` returns two values, the days and the milk left over, and the block passes both of them on.

Compare that with the `tagbody` loop in the last exercise.  There, `go next-day` could have been anywhere inside the `tagbody`, and the label could have had any number of jumps to it.  Here, you can see every exit from each block, and you know that each one goes to the end of its block and nowhere else.  Chapter 2.3 covers structured programming in full, from Dijkstra's argument to the structured exits and non-local exits of Common Lisp, and how `loop` and the condition system fit into it.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-09-imperative/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-11-pure-functional/">Next &raquo;</a><li>
</ul>
