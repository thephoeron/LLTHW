<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Capstone: Growing the Planner</li>
</ol>

## Exercise 1.21.14

# Capstone: Growing the Planner

This is the capstone of Challenge Two.  As with the last capstone, there's no code to copy, only a goal and its checks.  This time there's one more rule: do it all in the image you've been growing since Exercise 1.21.9, without restarting it.

The goal is two new rules for `plan-week`, each given as keyword arguments, each with a test function of its own, and each passing when it isn't given, so that every call from the last three exercises still works exactly as before:

* `:most-uses` is a number: no ingredient may appear in more of the plan's recipes than that.  A week of carrots every day is a week too many carrots.
* `:pantry` and `:most-to-buy` go together: cooking the plan mustn't mean buying more than `:most-to-buy` different ingredients that the pantry doesn't already have.  When no pantry is given, it should act like an empty one.  You wrote the function that works this out in Exercise 1.21.8.

`plan-week` should still return the first plan, in the order the generator makes them, that passes every rule, with the number of plans it tried as its second value.  The names of the test functions, and how they work, are up to you.

Add these checks to the end of `checks.lisp`.  Look at the last two: they check your image, not your code.

### In the File

```lisp
(defparameter *planner-checks*
  '(((mapcar #'recipe-name
             (plan-week (suitable-recipes) :days 4 :most-uses 2))
     . (tomato-soup potato-hash bacon-and-eggs cabbage-rolls))
    ((second (multiple-value-list
              (plan-week (suitable-recipes) :days 4 :most-uses 2)))
     . 7)
    ((plan-week (suitable-recipes) :days 5 :most-uses 2)
     . nil)
    ((mapcar #'recipe-name
             (plan-week (suitable-recipes) :days 4
                        :pantry *pantry* :most-to-buy 2))
     . (tomato-soup potato-hash fried-rice cabbage-rolls))
    ((second (multiple-value-list
              (plan-week (suitable-recipes) :days 4
                         :pantry *pantry* :most-to-buy 2)))
     . 3)
    ((mapcar #'recipe-name
             (plan-week (suitable-recipes) :budget 40
                        :at-least '((breakfast 2) (vegetable 4))))
     . (tomato-soup potato-hash fried-rice bacon-and-eggs cabbage-rolls
        lentil-soup bean-stew))
    ((length (suitable-recipes))
     . 8)
    ((funcall *pantry* :have 'eggs)
     . 8)))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(load (merge-pathnames "checks.lisp"
                       (asdf:component-pathname
                        (asdf:find-system "meal-planner"))))


(run-checks *planner-checks*)


(mapcar #'recipe-name
        (plan-week (suitable-recipes) :days 5 :most-uses 3
                                      :pantry *pantry* :most-to-buy 4))


(plan-week (suitable-recipes) :days 5 :most-uses 3
                              :pantry *pantry* :most-to-buy 3)

```

### What You Should See

When your new rules are finished, reload the system in your image, load the checks again, and run them:

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

("meal-planner")

* (load (merge-pathnames "checks.lisp"
                         (asdf:component-pathname
                          (asdf:find-system "meal-planner"))))
T

* (run-checks *planner-checks*)
NIL

* (mapcar #'recipe-name
          (plan-week (suitable-recipes) :days 5 :most-uses 3
                                        :pantry *pantry* :most-to-buy 4))
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS CABBAGE-ROLLS)

* (plan-week (suitable-recipes) :days 5 :most-uses 3
                                :pantry *pantry* :most-to-buy 3)
NIL
56
```

The checks use the pantry you made in Exercise 1.21.9, which has eight eggs, so your results depend on your image as well as your code.  The last two forms put both new rules together, with five days and the same pantry: allowed to buy four ingredients, the planner finds a plan, but allowed only three, it tries all 56 plans and finds none.

If you'd restarted Lisp along the way, and only loaded the system, this is what you'd have seen:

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

* (run-checks *planner-checks*)
;; Error (UNBOUND-VARIABLE): The variable *PANTRY* is unbound.
```

In a fresh image, there are no diet facts, so `suitable-recipes` returns the whole cookbook and the first three checks get the wrong answers; then the fourth check needs `*pantry*`, which a fresh image doesn't have, and the error stops `run-checks` before it can report anything.  A fresh image is missing everything you built at the REPL, which is exactly why you keep your image running.  It's also why, in Exercise 1.21.19, you'll learn to rebuild one from scratch.

### Your Own Planner

Add two new rules to your own planner, in your running image, without restarting it.  Write checks for both, including one that only passes in a planner that's already been given its data at the REPL, and run them until `run-checks` returns `NIL`.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-13-fixing-bugs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-15-recipe-language/">Next &raquo;</a><li>
</ul>
