<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Choosing a Paradigm</li>
</ol>

## Exercise 2.1.26

# Choosing a Paradigm


The last exercise of the tour is a method for choosing a frame, and it's the one Van Roy gave you in Exercise 2.1.1: the creative extension principle.  Start with the simplest frame that states the problem.  Write the program.  When it gets complicated for reasons that have nothing to do with the problem, you're missing a concept, and that's the place to change frames, and no sooner.

Here is a small program that outgrows its first frame.  `check-orders` reads a list of orders and returns the total, in a pure functional frame.  Then it needs to report problems, a negative quantity or an unknown item, without stopping.  The pure version has to pass a list of warnings in and out of every function.  With the condition system from Chapter 1.19, a different frame, the warnings go out through `warn`, and the caller decides what to do with them.

### In the REPL

```lisp
(defparameter *prices* '((flour . 3) (eggs . 1/2) (milk . 2)))

(defun order-cost (order warnings)
  "Return the cost of ORDER and the WARNINGS so far, with any new one added."
  (destructuring-bind (item quantity) order
    (let ((price (cdr (assoc item *prices*))))
      (cond ((null price)
             (values 0 (cons (format nil "Unknown item ~(~A~)." item) warnings)))
            ((minusp quantity)
             (values 0 (cons (format nil "Negative quantity of ~(~A~)." item)
                             warnings)))
            (t (values (* quantity price) warnings))))))

(defun check-orders (orders &optional (warnings '()) (total 0))
  "Return the total of ORDERS and every warning, threading both through."
  (if (null orders)
      (values total (reverse warnings))
      (multiple-value-bind (cost warnings) (order-cost (first orders) warnings)
        (check-orders (rest orders) warnings (+ total cost)))))

(check-orders '((flour 2) (sugar 1) (eggs -6) (milk 1)))

(defun order-cost* (order)
  "Return the cost of ORDER, warning about anything wrong with it."
  (destructuring-bind (item quantity) order
    (let ((price (cdr (assoc item *prices*))))
      (cond ((null price) (warn "Unknown item ~(~A~)." item) 0)
            ((minusp quantity) (warn "Negative quantity of ~(~A~)." item) 0)
            (t (* quantity price))))))

(defun check-orders* (orders)
  "Return the total of ORDERS."
  (reduce #'+ orders :key #'order-cost*))

(let ((warnings '()))
  (handler-bind ((warning (lambda (condition)
                            (push (princ-to-string condition) warnings)
                            (muffle-warning condition))))
    (values (check-orders* '((flour 2) (sugar 1) (eggs -6) (milk 1)))
            (reverse warnings))))
```

### What You Should See

```lisp
* (defparameter *prices* '((flour . 3) (eggs . 1/2) (milk . 2)))
*PRICES*

* (defun order-cost (order warnings)
    "Return the cost of ORDER and the WARNINGS so far, with any new one added."
    (destructuring-bind (item quantity) order
      (let ((price (cdr (assoc item *prices*))))
        (cond ((null price)
               (values 0 (cons (format nil "Unknown item ~(~A~)." item) warnings)))
              ((minusp quantity)
               (values 0 (cons (format nil "Negative quantity of ~(~A~)." item)
                               warnings)))
              (t (values (* quantity price) warnings))))))
ORDER-COST

* (defun check-orders (orders &optional (warnings '()) (total 0))
    "Return the total of ORDERS and every warning, threading both through."
    (if (null orders)
        (values total (reverse warnings))
        (multiple-value-bind (cost warnings) (order-cost (first orders) warnings)
          (check-orders (rest orders) warnings (+ total cost)))))
CHECK-ORDERS

* (check-orders '((flour 2) (sugar 1) (eggs -6) (milk 1)))
8
("Unknown item sugar." "Negative quantity of eggs.")

* (defun order-cost* (order)
    "Return the cost of ORDER, warning about anything wrong with it."
    (destructuring-bind (item quantity) order
      (let ((price (cdr (assoc item *prices*))))
        (cond ((null price) (warn "Unknown item ~(~A~)." item) 0)
              ((minusp quantity) (warn "Negative quantity of ~(~A~)." item) 0)
              (t (* quantity price))))))
ORDER-COST*

* (defun check-orders* (orders)
    "Return the total of ORDERS."
    (reduce #'+ orders :key #'order-cost*))
CHECK-ORDERS*

* (let ((warnings '()))
    (handler-bind ((warning (lambda (condition)
                              (push (princ-to-string condition) warnings)
                              (muffle-warning condition))))
      (values (check-orders* '((flour 2) (sugar 1) (eggs -6) (milk 1)))
              (reverse warnings))))
8
("Unknown item sugar." "Negative quantity of eggs.")
```

Both versions give the same total and the same two warnings.  But look at what the warnings cost the first version.  `order-cost` takes the warnings in and hands them back, and `check-orders` threads them through every call, with a second value and an extra parameter, and none of that has anything to do with adding up orders.  It's the complication the creative extension principle warns you about, the same one that threading a count through Fibonacci showed you in Exercise 2.1.1, and here the missing concept is a way to report something without returning it.

The second version adds that concept, and the complication disappears.  `check-orders*` is a single `reduce` again, and the warnings travel out of band, through the condition system, to whoever has a handler for them.  The caller collects them here, but another caller could print them, or ignore them, or turn them into errors, without a change to the code that signals them.  Notice that the change was made in one place, where the problem was, and the rest of the program stayed in its frame.  That's how you'll choose paradigms in the rest of Part Two: one frame at a time, where the problem asks for it.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-25-combining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-27-paradigms-as-data/">Next &raquo;</a><li>
</ul>
