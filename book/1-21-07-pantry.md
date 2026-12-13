<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">A Pantry Made of Closures</li>
</ol>

## Exercise 1.21.7

# A Pantry Made of Closures

The pantry is the last piece of Challenge One's data.  It needs to remember what's on its shelves, answer questions about them, and change as you stock it and cook from it.  You could keep it in a global variable, as you keep the cookbook, but then there could be only one pantry, and any code anywhere could change it.  Instead, `make-pantry` returns a closure over its own shelves, as you learned in Chapter 1.10.  Save this in a file called `pantry.lisp`.

### In the File

```lisp
;;;; pantry.lisp -- a pantry made of closures

(in-package :recipes)

(defun make-pantry (&rest stock)
  "Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed."
  (let ((shelves (loop for (ingredient amount) on stock by #'cddr
                       collect (cons ingredient amount))))
    (lambda (message &optional ingredient (amount 0))
      (let ((shelf (assoc ingredient shelves)))
        (ecase message
          (:have (if shelf (cdr shelf) 0))
          (:stock (if shelf
                      (incf (cdr shelf) amount)
                      (progn (push (cons ingredient amount) shelves)
                             amount)))
          (:take (cond ((null shelf)
                        (error "There's no ~(~A~) in the pantry." ingredient))
                       ((< (cdr shelf) amount)
                        (error "The pantry has only ~A ~(~A~), not ~A."
                               (cdr shelf) ingredient amount))
                       (t (decf (cdr shelf) amount))))
          (:contents (copy-alist shelves)))))))
```

Add `pantry` to the components in `meal-planner.asd`, after `recipes`.

### In the File

```lisp
(asdf:defsystem "meal-planner"
  :description "A recipe and meal planner: the Term Project of Part One."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("iterate")
  :serial t
  :components ((:file "datalog")
               (:file "packages")
               (:file "ingredients")
               (:file "recipes")
               (:file "pantry")
               (:file "larder")
               (:file "cookbook")))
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


(funcall *pantry* :open)


(defparameter *cupboard* (make-pantry 'eggs 12))


(list (funcall *pantry* :have 'eggs) (funcall *cupboard* :have 'eggs))

```

### What You Should See

In a fresh Lisp session:

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package iterate-conditions]......................
[package iterate].................................
[package datalog].................................
[package recipes].................................
[package menus]...................................
[package kitchen].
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
((FLOUR . 3) (RICE . 2) (EGGS . 2))

* (funcall *pantry* :take 'sugar 1)
;; Error (SIMPLE-ERROR): There's no sugar in the pantry.

* (funcall *pantry* :open)
;; Error (CASE-FAILURE): :OPEN fell through ECASE expression. Wanted one of (:HAVE :STOCK :TAKE :CONTENTS).

* (defparameter *cupboard* (make-pantry 'eggs 12))
*CUPBOARD*

* (list (funcall *pantry* :have 'eggs) (funcall *cupboard* :have 'eggs))
(2 12)
```

`make-pantry` takes its starting stock as a `&rest` list, ingredients and amounts in turn, the way `list` takes its arguments, and `loop` walks the list two at a time with `on` and `by #'cddr` to build an association list of shelves.  Then it returns a `lambda` that closes over `shelves`.  That function is the pantry.  You talk to it with `funcall`, passing a *message* saying what you want and, where the message needs them, an ingredient and an amount, both `&optional`.

`ecase` picks the message, as you learned in Chapter 1.15.  `:have` answers how much of something there is, and `0` for anything that isn't there.  `:stock` adds to a shelf, or makes a new one.  `:take` takes from a shelf, and refuses to take what isn't there, or more than there is.  `:contents` returns a copy of the shelves, so nobody outside can change them by accident.  Any other message falls through the `ecase`, and the error names the messages the pantry understands.

The last two forms make a second pantry.  Each call to `make-pantry` makes a new `shelves` variable, so each closure has shelves of its own: taking eggs from `*pantry*` doesn't touch `*cupboard*`.  And there's no way to reach either pantry's shelves except by calling it.  That's encapsulation, with nothing but a closure and a lambda list.  You'll meet another way to get it in Part Two, with classes.

### Your Own Planner

If your planner keeps track of something that changes, like a pantry, a budget that's being spent, or a list of what's already been chosen, make it a closure with messages of its own.  Make it refuse anything that would leave it in a state that doesn't make sense, and check that two of them stay separate.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-06-scaling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-08-shopping-list/">Next &raquo;</a><li>
</ul>
