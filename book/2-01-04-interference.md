<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Interference</li>
</ol>

## Exercise 2.1.4

# Interference


Van Roy's chapter on paradigms has a sharp remark about Common Lisp.  A truly multiparadigm language, he says, is *factored*: you can program in one paradigm without interference from the others.  He contrasts that with languages that merely contain many concepts, and names Common Lisp as one of them.  It's a fair criticism, and the best way to understand it is to watch it happen.

Here are two functions that look functional.  `price-list` returns the prices from a list of orders, and `without-cheapest` returns the prices without the lowest one.  Neither uses `setf`, and neither has a loop that changes anything.  But `without-cheapest` calls `delete`, which is allowed to take apart the list it's given, in the same way as `sort`, which you met in Exercise 1.14.9, and it passes `delete` the caller's list.

### In the REPL

```lisp
(defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))

(defun price-list (orders)
  "Return a new list of the prices in ORDERS."
  (mapcar #'third orders))

(defun without-cheapest (prices)
  "Return PRICES without the lowest of them."
  (delete (reduce #'min prices) prices))

(defparameter *prices* (price-list *orders*))

*prices*

(without-cheapest *prices*)

*prices*

(defun without-cheapest (prices)
  "Return PRICES without the lowest of them, leaving PRICES as it was."
  (remove (reduce #'min prices) prices))

(setf *prices* (price-list *orders*))

(list (without-cheapest *prices*) *prices*)
```

### What You Should See

```lisp
* (defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))
*ORDERS*

* (defun price-list (orders)
    "Return a new list of the prices in ORDERS."
    (mapcar #'third orders))
PRICE-LIST

* (defun without-cheapest (prices)
    "Return PRICES without the lowest of them."
    (delete (reduce #'min prices) prices))
WITHOUT-CHEAPEST

* (defparameter *prices* (price-list *orders*))
*PRICES*

* *prices*
(3 1/2 2)

* (without-cheapest *prices*)
(3 2)

* *prices*
(3 2)

* (defun without-cheapest (prices)
    "Return PRICES without the lowest of them, leaving PRICES as it was."
    (remove (reduce #'min prices) prices))
WITHOUT-CHEAPEST

* (setf *prices* (price-list *orders*))
(3 1/2 2)

* (list (without-cheapest *prices*) *prices*)
((3 2) (3 1/2 2))
```

The first `without-cheapest` gives the right answer, and leaves `*prices*` damaged.  `delete` took the cons holding 1/2 out of the list by changing the `cdr` of the cons before it, which is the very list that `*prices*` holds, so the caller's prices have lost one without anyone asking.  Nothing in `without-cheapest` looks imperative, but one of the functions it calls is, and the caller is the one who pays for it.  What `delete` does to the original list is left to each implementation, so another Lisp may damage it differently, or not at all, which is worse: the bug would come and go with the implementation.

That's interference: a feature from one frame, destructive modification, leaking into code written in another, where nobody expected it.  In a language that's factored, a functional program couldn't call `delete` on its argument at all.  Common Lisp gives you both kinds of function side by side, `delete` next to `remove` and `sort` next to `mapcar`, and leaves it to you to know which is which.  The second `without-cheapest` uses `remove`, which never changes its argument, and both the answer and `*prices*` come out right.

So Van Roy is right that Common Lisp doesn't keep paradigms apart for you.  What he doesn't say is that it gives you the tools to keep them apart yourself, and to make the separation part of your program, checked by the compiler rather than by your memory.  The next three exercises show you three of those tools.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-03-frames/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-05-package-frame/">Next &raquo;</a><li>
</ul>
