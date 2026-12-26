<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Shelves in a Hash Table</li>
</ol>

## Exercise 1.30.9

# Shelves in a Hash Table

The pantry keeps its shelves in an association list, and `assoc` looks along that list one shelf at a time.  For the Lerners' dozen ingredients, that's quick enough, but a pantry that holds hundreds would be slower with every ingredient you add.  A hash table finds an entry in about the same time however many it holds, as you learned in Chapter 1.14, so it's the better choice for the shelves.

Changing how the pantry stores its shelves would be a big job if other code reached into them.  None does.  The shelves are a variable inside a closure, so the only way to reach them is through the messages the pantry answers, and as long as the messages answer the same way, nothing outside `pantry.lisp` can tell the difference.  That's what you designed the interface for.

Replace `make-pantry` in `pantry.lisp` with this version.

### In the File

```lisp
(defun make-pantry (&rest stock)
  "Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed."
  (let ((shelves (make-hash-table)))
    (loop for (ingredient amount) on stock by #'cddr
          do (setf (gethash ingredient shelves) amount))
    (lambda (message &optional ingredient (amount 0))
      (ecase message
        (:have (values (gethash ingredient shelves 0)))
        (:stock (incf (gethash ingredient shelves 0) amount))
        (:take (multiple-value-bind (have found) (gethash ingredient shelves)
                 (cond ((not found)
                        (error "There's no ~(~A~) in the pantry." ingredient))
                       ((< have amount)
                        (error "The pantry has only ~A ~(~A~), not ~A."
                               have ingredient amount))
                       (t (decf (gethash ingredient shelves) amount)))))
        (:contents (loop for ingredient being the hash-keys of shelves
                           using (hash-value amount)
                         collect (cons ingredient amount)))))))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")

(in-package :kitchen)

(defparameter *pantry* (make-pantry 'rice 2 'eggs 6))

(funcall *pantry* :have 'eggs)

(funcall *pantry* :take 'eggs 4)

(funcall *pantry* :take 'eggs 4)

(funcall *pantry* :have 'flour)

(funcall *pantry* :stock 'flour 3)

(funcall *pantry* :contents)

(funcall *pantry* :take 'sugar 1)

(funcall *pantry* :take 'eggs 2)

(funcall *pantry* :take 'eggs 0)
```

### What You Should See

In a fresh Lisp session:

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (defparameter *pantry* (make-pantry 'rice 2 'eggs 6))
*PANTRY*

* (funcall *pantry* :have 'eggs)
6

* (funcall *pantry* :take 'eggs 4)
2

* (funcall *pantry* :take 'eggs 4)
;; Error (SIMPLE-ERROR): The pantry has only 2 eggs, not 4.

* (funcall *pantry* :have 'flour)
0

* (funcall *pantry* :stock 'flour 3)
3

* (funcall *pantry* :contents)
((RICE . 2) (EGGS . 2) (FLOUR . 3))

* (funcall *pantry* :take 'sugar 1)
;; Error (SIMPLE-ERROR): There's no sugar in the pantry.

* (funcall *pantry* :take 'eggs 2)
0

* (funcall *pantry* :take 'eggs 0)
0
```

These are the same messages you sent the pantry in Exercise 1.30.8, and they give the same answers.  `:have` uses the third argument of `gethash`, its default, so an ingredient that was never stocked has none, without a separate test.  `gethash` also returns a second value, which says whether the key was found, and `values` passes on only the first, so `:have` still returns one number, as it always did.  `:stock` uses the same default inside `incf`, so a new ingredient gets a shelf of its own the first time you stock it, as you saw in Exercise 1.14.3.

`:take` is the one message that has to tell "none left" from "never had any", and that's what the second value of `gethash` is for, as you learned in Exercise 1.14.2.  Taking the last two eggs leaves a shelf with 0 eggs on it, and the pantry still knows about eggs, so taking none of them works.  Taking sugar, which was never stocked, is an error.

The one difference is in `:contents`.  A hash table keeps its entries in no particular order, so the shelves may come back in a different order from the association list's, and in a different order on your Lisp from mine.  The documentation string of the old `make-pantry` never promised an order, and nothing in the planner depends on one, so this is a change the interface allows.  When an order does matter, it has to be part of the interface, written down in the documentation string, as the shopping list's will be in the next capstone.

### Your Own Planner

Look for a list in your planner that's searched by a key every time it's used, and decide whether it should be a hash table.  If the list is hidden behind an interface, as the pantry's shelves are, change it, and check that everything outside the interface still works without a single change.  If it isn't hidden, ask yourself whether it should be.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-08-pantry/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-10-documenting/">Next &raquo;</a><li>
</ul>
