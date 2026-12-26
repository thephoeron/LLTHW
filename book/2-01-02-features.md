<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Features, Not Taxonomies</li>
</ol>

## Exercise 2.1.2

# Features, Not Taxonomies


Not everyone thinks paradigms are worth having.  In 2008, Shriram Krishnamurthi, one of the authors of Racket, wrote that programming language "paradigms" are a moribund and tedious legacy of a bygone age.  His argument is that modern languages borrow features from each other as they please, so the old labels no longer describe them, and that what's worth studying is the features themselves, and how they interact when you put them together.  A language, on his view, is an aggregation of features, not a member of a species.

Common Lisp is a good test of that view, because it has more features than almost any other language, and a good program in it uses whichever ones fit.  Here are three short programs of the kind you wrote in Part One.  Run each one, then take it apart into the features it uses.

### In the REPL

```lisp
(defstruct order
  "One line of an order: an item, how many, and the price of each."
  item (quantity 1) price)

(defparameter *orders*
  (list (make-order :item 'flour :quantity 2 :price 3)
        (make-order :item 'eggs :quantity 12 :price 1/2)
        (make-order :item 'milk :price 2)))

(loop for order in *orders*
      sum (* (order-quantity order) (order-price order)))

(let ((by-item (make-hash-table)))
  (dolist (order *orders*)
    (incf (gethash (order-item order) by-item 0) (order-quantity order)))
  (sort (loop for item being the hash-keys of by-item
                using (hash-value quantity)
              collect (list item quantity))
        #'> :key #'second))

(defmacro with-total ((name orders) &body body)
  "Bind NAME to the total cost of ORDERS while BODY runs."
  `(let ((,name (reduce #'+ ,orders
                        :key (lambda (order)
                               (* (order-quantity order) (order-price order))))))
     ,@body))

(with-total (total *orders*)
  (format nil "~D items cost ~$." (length *orders*) total))
```

### What You Should See

```lisp
* (defstruct order
    "One line of an order: an item, how many, and the price of each."
    item (quantity 1) price)
ORDER

* (defparameter *orders*
    (list (make-order :item 'flour :quantity 2 :price 3)
          (make-order :item 'eggs :quantity 12 :price 1/2)
          (make-order :item 'milk :price 2)))
*ORDERS*

* (loop for order in *orders*
        sum (* (order-quantity order) (order-price order)))
14

* (let ((by-item (make-hash-table)))
    (dolist (order *orders*)
      (incf (gethash (order-item order) by-item 0) (order-quantity order)))
    (sort (loop for item being the hash-keys of by-item
                  using (hash-value quantity)
                collect (list item quantity))
          #'> :key #'second))
((EGGS 12) (FLOUR 2) (MILK 1))

* (defmacro with-total ((name orders) &body body)
    "Bind NAME to the total cost of ORDERS while BODY runs."
    `(let ((,name (reduce #'+ ,orders
                          :key (lambda (order)
                                 (* (order-quantity order) (order-price order))))))
       ,@body))
WITH-TOTAL

* (with-total (total *orders*)
    (format nil "~D items cost ~$." (length *orders*) total))
"3 items cost 14.00."
```

Try to name the paradigm of each program, and you'll find you can't, not with one word.  The first uses a record type from `defstruct`, a `loop` that accumulates, and exact rational arithmetic, so that twelve eggs at 1/2 each cost exactly 6.  The second changes a hash table in place, with `incf` on a place, which is imperative, and then sorts a list it has just built, passing `#'second` as a key, which is functional.  The third defines a macro that binds a name around a body, which is metaprogramming, and the code it expands into is `reduce` with a closure as its key, which is functional again.  Every one of them is a mixture, and none of them is worse for it.

That's Krishnamurthi's point, and it's a good one.  But notice what you did when you read them: you didn't just list features, you noticed which ones belonged together, and where the program changed from one way of working to another.  The imperative part of the second program is the part that has to be read in order; the functional part can be read in any order.  That difference is real, and you need a name for it, even if the names aren't species.  The next exercise gives you one.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-01-concepts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-03-frames/">Next &raquo;</a><li>
</ul>
