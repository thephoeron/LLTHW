<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Capstone: The Shopping List</li>
</ol>

## Exercise 1.30.11

# Capstone: The Shopping List

This is the capstone of Challenge One.  From here to the end of the Challenge, there's no code to copy: only a goal, and the checks your code has to pass.

The goal is a function called `shopping-list`, in the `menus` package, in a new file called `shopping.lisp` that comes right after `pantry` in `meal-planner.asd`.  It takes three arguments, in this order: a *plan*, which is a list of recipes; the number of servings to make each recipe for; and a pantry.  It returns what you need to buy to cook every recipe in the plan, as an association list of ingredients and amounts:

* each ingredient appears once, with its amounts added up across every recipe that uses it, after each recipe is scaled to the servings;
* what's already in the pantry is taken off, and anything the pantry has enough of is left out;
* the amounts stay exact;
* the ingredients are listed in the order each one first appears in the plan, recipe by recipe;
* and the pantry is left exactly as it was, because making a shopping list doesn't cook anything.

`shopping-list` is already in the `menus` export list from Exercise 1.30.3, so you don't need to change `packages.lisp`.  Everything else is up to you.  You have all the tools you need: the recipe readers and `scale-recipe` from this Challenge, the pantry's `:have` message, association lists from Chapter 1.5, and `loop` from Chapter 1.16.  Keeping the first-appearance order is up to you too; remember that `push` adds to the front of a list.

The checks go in a file called `checks.lisp`, in your `meal-planner` folder.  It isn't one of the system's components, because it isn't part of the planner; you load it yourself when you want to run the checks.  It starts with this chapter's `run-checks`, which is the one from Exercise 1.29.20, comparing with `equal` instead of `eql`.

### In the File

```lisp
;;;; checks.lisp -- the checks for the Term Project's capstones

(in-package :kitchen)

(defun run-checks (checks)
  "Evaluate each check's form and compare its value with the answer
expected, using EQUAL.  Return the checks that failed, or NIL."
  (loop for (form . expected) in checks
        for actual = (eval form)
        unless (equal actual expected)
          collect (list form :expected expected :got actual)))

(defparameter *shopping-checks*
  '(((shopping-list (list (find-recipe 'lentil-soup)) 4 (make-pantry))
     . ((lentils . 2) (carrots . 1) (tomatoes . 1)))
    ((shopping-list (list (find-recipe 'lentil-soup)) 6 (make-pantry))
     . ((lentils . 3) (carrots . 3/2) (tomatoes . 3/2)))
    ((shopping-list (list (find-recipe 'bacon-and-eggs)) 4 (make-pantry))
     . ((bacon . 1) (eggs . 8)))
    ((shopping-list (list (find-recipe 'lentil-soup) (find-recipe 'tomato-soup))
                    4 (make-pantry))
     . ((lentils . 2) (carrots . 2) (tomatoes . 4) (rice . 1/2)))
    ((shopping-list (list (find-recipe 'lentil-soup) (find-recipe 'tomato-soup))
                    4 (make-pantry 'carrots 1 'tomatoes 10))
     . ((lentils . 2) (carrots . 1) (rice . 1/2)))
    ((shopping-list (list (find-recipe 'porridge)) 4
                    (make-pantry 'oats 5 'milk 5))
     . nil)
    ((let ((pantry (make-pantry 'rice 5)))
       (shopping-list (list (find-recipe 'fried-rice)) 4 pantry)
       (funcall pantry :have 'rice))
     . 5)))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")

(in-package :kitchen)

(load (merge-pathnames "checks.lisp"
                       (asdf:component-pathname
                        (asdf:find-system "meal-planner"))))

(run-checks *shopping-checks*)

(shopping-list (list (find-recipe 'fried-rice) (find-recipe 'potato-hash))
               4 (make-pantry 'rice 2 'eggs 6))
```

### What You Should See

Before you've written `shopping-list`, in a fresh Lisp session, the checks stop at the first one:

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

* (load (merge-pathnames "checks.lisp"
                         (asdf:component-pathname
                          (asdf:find-system "meal-planner"))))
T

* (run-checks *shopping-checks*)
; in: SHOPPING-LIST (LIST (FIND-RECIPE 'LENTIL-SOUP))
;     (MENUS:SHOPPING-LIST (LIST (RECIPES:FIND-RECIPE 'KITCHEN::LENTIL-SOUP)) 4
;      (RECIPES:MAKE-PANTRY))
; 
; caught STYLE-WARNING:
;   undefined function: MENUS:SHOPPING-LIST
; 
; compilation unit finished
;   Undefined function:
;     SHOPPING-LIST
;   caught 1 STYLE-WARNING condition
;; Error (UNDEFINED-FUNCTION): The function MENUS:SHOPPING-LIST is undefined.
```

The `load` form finds `checks.lisp` next to `meal-planner.asd`, wherever your system is, with `asdf:component-pathname` from Exercise 1.12.15.  `merge-pathnames`, which you saw in Quicklisp's setup code in Exercise 1.1.8, fills in the parts of `"checks.lisp"` that it doesn't say, the folder, from the system's pathname.  Then `run-checks` tries the first check, and the function it calls doesn't exist yet.

When your `shopping-list` is finished, in a fresh Lisp session, you should see this:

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

* (load (merge-pathnames "checks.lisp"
                         (asdf:component-pathname
                          (asdf:find-system "meal-planner"))))
T

* (run-checks *shopping-checks*)
NIL

* (shopping-list (list (find-recipe 'fried-rice) (find-recipe 'potato-hash))
                 4 (make-pantry 'rice 2 'eggs 6))
((RICE . 1) (CARROTS . 2) (CABBAGE . 1) (POTATOES . 3))
```

`NIL` means every check passed, and the last form is a shopping list for two recipes and a small pantry.  If yours doesn't match, read each failing check's `:expected` and `:got` carefully.  The usual mistakes are forgetting to scale, adding a pantry's amounts instead of taking them off, leaving in ingredients the pantry already covers, and taking from the pantry instead of asking it what it has; the last check catches that one.

If `run-checks` returns `NIL` the first time, try breaking your function on purpose, one rule at a time, and watch which check catches each mistake.  Then put it back.

### Your Own Planner

Write a capstone of your own for your planner's first real job, whatever it is: describe the goal in a sentence or two, write at least five checks for it, including at least one that would catch a mistake you think you're likely to make, and then write the function until `run-checks` returns `NIL`.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-10-documenting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-12-live-image/">Next &raquo;</a><li>
</ul>
