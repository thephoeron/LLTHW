<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Generate and Test</li>
</ol>

## Exercise 1.21.12

# Generate and Test

Now the planner itself.  The simplest way to plan is to *generate and test*: produce candidate plans one at a time, test each one against every rule, and stop at the first that passes.  It's not clever, but it's easy to get right, and when it's too slow, you know exactly what a cleverer planner has to improve on.  Save this in a file called `planner.lisp`.

### In the File

```lisp
;;;; planner.lisp -- planning a week by generate and test

(in-package :menus)

(defun make-combinations (items size)
  "Return a generator for the combinations of SIZE different ITEMS.  Each
call returns the next combination, keeping the order of ITEMS, and NIL
when there are none left."
  (let ((indices (loop for i below size collect i))
        (last (length items))
        (done (> size (length items))))
    (lambda ()
      (unless done
        (prog1 (mapcar (lambda (i) (nth i items)) indices)
          ;; Find the rightmost index that can still move right,
          ;; move it, and line up every index after it behind it.
          (let ((i (1- size)))
            (loop while (and (>= i 0)
                             (= (nth i indices) (+ i (- last size))))
                  do (decf i))
            (if (< i 0)
                (setf done t)
                (progn
                  (incf (nth i indices))
                  (loop for j from (1+ i) below size
                        do (setf (nth j indices)
                                 (1+ (nth (1- j) indices))))))))))))

(defun plan-points (plan servings)
  "The ration points every recipe in PLAN costs for SERVINGS people."
  (loop for recipe in plan
        sum (recipe-points recipe servings)))

(defun within-budget-p (plan servings budget)
  "True if PLAN costs no more than BUDGET points, or there's no BUDGET."
  (or (null budget)
      (<= (plan-points plan servings) budget)))

(defun enough-tagged-p (plan at-least)
  "True if PLAN has, for each (tag count) in AT-LEAST, at least count
recipes with that tag."
  (loop for (tag count) in at-least
        always (>= (count-if (lambda (recipe)
                               (member tag (recipe-tags recipe)))
                             plan)
                   count)))

(defun plan-week (recipes &key (days 7) (servings 4) budget at-least)
  "Plan DAYS meals from different RECIPES for SERVINGS people, within a
BUDGET of ration points and with AT-LEAST the given number of recipes
for each tag.  Return the first plan that passes, or NIL, and the
number of plans tried."
  (let ((next (make-combinations recipes days))
        (tried 0))
    (loop for plan = (funcall next)
          while plan
          do (incf tried)
          when (and (within-budget-p plan servings budget)
                    (enough-tagged-p plan at-least))
            return (values plan tried)
          finally (return (values nil tried)))))
```

Add `planner` to the components in `meal-planner.asd`, after `rules`.  Then reload the system in your image and try it.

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
               (:file "shopping")
               (:file "rules")
               (:file "planner")
               (:file "larder")
               (:file "cookbook")))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(defparameter *next* (menus::make-combinations '(a b c d) 2))


(list (funcall *next*) (funcall *next*) (funcall *next*)
      (funcall *next*) (funcall *next*) (funcall *next*)
      (funcall *next*))


(length (suitable-recipes))


(plan-week (suitable-recipes) :budget 40
                              :at-least '((breakfast 2) (vegetable 4)))


(mapcar #'recipe-name *)


(plan-week (suitable-recipes) :budget 35
                              :at-least '((breakfast 2) (vegetable 4)))

```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package datalog].................................
[package recipes].................................
[package menus]...................................
[package kitchen].
("meal-planner")

* (defparameter *next* (menus::make-combinations '(a b c d) 2))
*NEXT*

* (list (funcall *next*) (funcall *next*) (funcall *next*)
        (funcall *next*) (funcall *next*) (funcall *next*)
        (funcall *next*))
((A B) (A C) (A D) (B C) (B D) (C D) NIL)

* (length (suitable-recipes))
8

* (plan-week (suitable-recipes) :budget 40
                                :at-least '((breakfast 2) (vegetable 4)))
((:NAME TOMATO-SOUP :SERVES 4 :INGREDIENTS
  ((TOMATOES 3) (CARROTS 1) (RICE 1/2)) :TAGS (VEGETABLE))
 (:NAME POTATO-HASH :SERVES 4 :INGREDIENTS ((POTATOES 3) (CARROTS 1) (EGGS 4))
  :TAGS (BREAKFAST VEGETABLE))
 (:NAME FRIED-RICE :SERVES 4 :INGREDIENTS
  ((RICE 3) (EGGS 2) (CARROTS 1) (CABBAGE 1)) :TAGS (VEGETABLE))
 (:NAME BACON-AND-EGGS :SERVES 2 :INGREDIENTS ((BACON 1/2) (EGGS 4)) :TAGS
  (BREAKFAST MEAT))
 (:NAME CABBAGE-ROLLS :SERVES 4 :INGREDIENTS
  ((CABBAGE 2) (RICE 1) (TOMATOES 1)) :TAGS (VEGETABLE))
 (:NAME LENTIL-SOUP :SERVES 4 :INGREDIENTS
  ((LENTILS 2) (CARROTS 1) (TOMATOES 1)) :TAGS (VEGETABLE))
 (:NAME BEAN-STEW :SERVES 6 :INGREDIENTS
  ((BEANS 3) (CARROTS 2) (TOMATOES 2) (POTATOES 2)) :TAGS (VEGETABLE)))
4

* (mapcar #'recipe-name *)
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS CABBAGE-ROLLS LENTIL-SOUP
 BEAN-STEW)

* (plan-week (suitable-recipes) :budget 35
                                :at-least '((breakfast 2) (vegetable 4)))
NIL
8
```

A plan for a week is seven different recipes, so the candidates are the *combinations* of seven recipes from the suitable ones.  `make-combinations` is a *generator*: a closure, like the pantry, that returns the next combination each time you call it, and `NIL` when there are none left.  It keeps a list of positions into `items`, and moves them along the way an odometer's digits turn over: the rightmost position that can still move moves one place, and every position after it lines up right behind it.  The transcript calls it on four letters, two at a time, and you can watch the odometer turn.  It isn't exported, so you need the `menus::` prefix to call it from the kitchen.  That's deliberate: it's a helper, not part of the planner's interface, and the prefix reminds you that you're reaching inside.

A generator makes each plan only when it's asked for one, so `plan-week` never builds a list of every possible plan.  With eight suitable recipes there are only eight plans of seven, but with a cookbook of fifty recipes there would be nearly a hundred million, and a list of them all wouldn't fit in your computer's memory.

`plan-week` takes its rules as keyword arguments, and each rule has its own test function: `within-budget-p` and `enough-tagged-p`.  A missing rule always passes, so `plan-week` with no keywords at all returns the first plan it generates.  With a budget of 40 points and at least two breakfasts and four vegetable dishes, the fourth plan passes.  Its second value says so; `(mapcar #'recipe-name *)` uses `*`, the REPL's variable for the last value it printed, to show the plan by name.

With a budget of 35, every one of the eight plans fails, and `plan-week` returns `NIL` after trying them all.  Generate and test can only tell you that nothing passes by trying everything.  As the cookbook grows, the number of plans grows much faster, and generate and test stops being practical long before the cookbook gets big.  Part Three takes over from here: Chapter 3.16, State-Space Search, is about searching for plans without trying them all, and Chapter 3.19, Planning, is about building a plan step by step from what each step needs.

### Your Own Planner

Write a generator for your own planner's candidates, as a closure, and a planning function that tests each candidate against your rules, one test function per rule.  Find one set of rules that a plan can pass, and one that none can.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-11-diet-rules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-13-fixing-bugs/">Next &raquo;</a><li>
</ul>
