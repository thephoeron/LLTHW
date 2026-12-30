<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Working in a Live Image</li>
</ol>

## Exercise 1.30.12

# Working in a Live Image

This is the first exercise of Challenge Two, Growing a Live Image.  Until now, you've started a fresh Lisp for each exercise and loaded your system into it.  From here until the end of Exercise 1.30.24, you'll do the opposite: start one Lisp, load your planner into it once, and keep that same Lisp running while you add to the planner, look inside it, break it and fix it.  The running Lisp, with everything you've loaded and made in it, is called your *image*, and growing a program inside a live image is how Lispers have always worked.

So start a fresh Lisp now, and don't quit it until the Challenge Three capstone is done.  If you have to stop part way, that's all right: start a new Lisp, load the system, and re-evaluate the forms in this exercise and Exercise 1.30.14 that set up your image, then carry on.  But try not to.  The capstone of this Challenge checks for it.

### In the REPL

```lisp
(ql:quickload "meal-planner")

(in-package :kitchen)

(defvar *pantry* (make-pantry 'rice 6 'eggs 12 'carrots 4 'tomatoes 2
                              'potatoes 3))

(funcall *pantry* :take 'eggs 4)

(defvar *recipes* '())

(length *recipes*)

(ql:quickload "meal-planner")

(list (length *recipes*) (funcall *pantry* :have 'eggs))

(funcall (make-pantry 'eggs 2) :empty-p 'eggs)

(funcall *pantry* :empty-p 'eggs)
```

Between the second `ql:quickload` and the form before it, change `make-pantry` in `pantry.lisp` so the pantry understands one more message, `:empty-p`, which is true when there's none of an ingredient left.  Add one line to the `ecase`, after `:have`, and mention the new message in the documentation string.  Save the file, then reload the system.

### In the File

```lisp
(defun make-pantry (&rest stock)
  "Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :EMPTY-P, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed."
  (let ((shelves (make-hash-table)))
    (loop for (ingredient amount) on stock by #'cddr
          do (setf (gethash ingredient shelves) amount))
    (lambda (message &optional ingredient (amount 0))
      (ecase message
        (:have (values (gethash ingredient shelves 0)))
        (:empty-p (zerop (gethash ingredient shelves 0)))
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

### What You Should See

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

* (defvar *pantry* (make-pantry 'rice 6 'eggs 12 'carrots 4 'tomatoes 2
                                'potatoes 3))
*PANTRY*

* (funcall *pantry* :take 'eggs 4)
8

* (defvar *recipes* '())
*RECIPES*

* (length *recipes*)
11

* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

("meal-planner")

* (list (length *recipes*) (funcall *pantry* :have 'eggs))
(11 8)

* (funcall (make-pantry 'eggs 2) :empty-p 'eggs)
NIL

* (funcall *pantry* :empty-p 'eggs)
;; Error (TYPE-ERROR): :EMPTY-P fell through ECASE expression. Wanted one of (:HAVE :STOCK :TAKE :CONTENTS).
```

The first `defvar` makes the pantry you'll use for the rest of the chapter, and the eggs you take from it are gone for good: from now on, your pantry has eight.

The second `defvar` is the important one.  `*recipes*` already has a value, the eleven recipes your cookbook added, so `defvar` leaves it alone, as you learned in Exercise 1.8.5.  That's exactly what happens every time `recipes.lisp` is reloaded: its `defvar` sees the cookbook already there and doesn't empty it.  If you'd used `defparameter`, which always assigns, as you saw in Exercise 1.8.6, every reload of `recipes.lisp` would have thrown your cookbook away.  So `defvar` is for state your image keeps, and `defparameter` is for settings you want reset when you reload.

The second `ql:quickload` reloads the system.  ASDF notices that `pantry.lisp` has changed and recompiles it, along with every file after it, since the system is serial.  That includes `cookbook.lisp`, whose recipes replace themselves, thanks to `add-recipe`.  The cookbook still has eleven recipes, and your pantry still has eight eggs: reloading code changes the code, not your data.

A new pantry understands `:empty-p`.  But `*pantry*` doesn't.  It's a closure over the *old* code, made before you changed `make-pantry`, and it will keep running that code for as long as it exists.  Redefining a function changes what happens the next time it's called; it doesn't change anything the old version has already made.  That's the price of a live image, and it's usually a small one.  Here, you'll live with it: `*pantry*` doesn't need the new message, and it holds data you don't want to lose.

How you reload depends on your editor.  With a plain editor and the REPL, as in Exercise 1.1.8, reload the system with `ql:quickload`, as the transcript does.  In VS Code, as in Exercise 1.1.9, you can also evaluate a single changed definition straight from the editor, without reloading anything else.  Either way, your image keeps running.

### Your Own Planner

Start a fresh Lisp, load your planner, and make something at the REPL that matters, like a pantry, a budget or a partly built plan, with `defvar`.  Then change one of your functions, reload, and check that your data is still there.  Find something in your image that still runs the old code, and explain to yourself why.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-11-shopping-list/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-13-looking-inside/">Next &raquo;</a><li>
</ul>
