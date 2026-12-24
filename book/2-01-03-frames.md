<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">A Paradigm Is a Frame</li>
</ol>

## Exercise 2.1.3

# A Paradigm Is a Frame


This book takes the middle ground between Van Roy and Krishnamurthi.  Krishnamurthi is right that a language is a collection of features, and that the old labels don't classify languages.  Van Roy is right that some sets of features belong together, because they make a certain kind of reasoning possible.  So here a paradigm is a *frame*: a choice of a subset of the features and design patterns you have, made so that a problem becomes easier to state and easier to reason about.  The frame is something you choose, not something the language is.

What a frame gives you is as much what it leaves out as what it puts in.  A functional frame leaves out assignment, so you can read a function without asking what else might have changed the values it uses.  An imperative frame puts assignment back, so you can say "and now the total is this much more", which is sometimes the most natural way to say it.

Here's one small problem, totalling the cost of a list of orders, written in three frames.  The orders are lists of an item, a quantity and a price, as in Chapter 1.5.

### In the REPL

```lisp
(defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))

(defun total-imperative (orders)
  "Total ORDERS by changing a running total, one order at a time."
  (let ((total 0))
    (dolist (order orders total)
      (incf total (* (second order) (third order))))))

(defun total-functional (orders)
  "Total ORDERS as the cost of the first plus the total of the rest."
  (if (null orders)
      0
      (+ (* (second (first orders)) (third (first orders)))
         (total-functional (rest orders)))))

(defun total-declarative (orders)
  "Total ORDERS by saying what the total is: the sum of each cost."
  (loop for (nil quantity price) in orders
        sum (* quantity price)))

(list (total-imperative *orders*)
      (total-functional *orders*)
      (total-declarative *orders*))
```

### What You Should See

```lisp
* (defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))
*ORDERS*

* (defun total-imperative (orders)
    "Total ORDERS by changing a running total, one order at a time."
    (let ((total 0))
      (dolist (order orders total)
        (incf total (* (second order) (third order))))))
TOTAL-IMPERATIVE

* (defun total-functional (orders)
    "Total ORDERS as the cost of the first plus the total of the rest."
    (if (null orders)
        0
        (+ (* (second (first orders)) (third (first orders)))
           (total-functional (rest orders)))))
TOTAL-FUNCTIONAL

* (defun total-declarative (orders)
    "Total ORDERS by saying what the total is: the sum of each cost."
    (loop for (nil quantity price) in orders
          sum (* quantity price)))
TOTAL-DECLARATIVE

* (list (total-imperative *orders*)
        (total-functional *orders*)
        (total-declarative *orders*))
(14 14 14)
```

All three give the same answer, and each reads differently.  `total-imperative` is a sequence of steps, and to know what `total` is at any moment, you have to know how many steps have run.  `total-functional` has no steps and no changing values: it's a definition by cases, and you can check it by checking each case on its own, the empty list and a list with a first element.  `total-declarative` says only what the total *is*, the sum of the costs, and leaves how to compute it to `loop`.

None of the three is the right one in general.  For three orders, they're all clear.  But each frame makes some changes easy and others hard.  Adding a discount that depends on the total so far is natural in the imperative version, and awkward in the other two.  Proving that the total of two lists joined together is the sum of their totals is natural in the functional version, and awkward in the imperative one.  Choosing a frame means choosing which of those you'll want, and the rest of Part Two is about the frames that are worth knowing, one chapter at a time.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-02-features/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-04-interference/">Next &raquo;</a><li>
</ul>
