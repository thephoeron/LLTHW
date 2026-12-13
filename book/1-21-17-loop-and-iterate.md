<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">LOOP and Iterate as Languages</li>
</ol>

## Exercise 1.21.17

# LOOP and Iterate as Languages

`loop` and Iterate are languages too, as you saw in Chapters 1.17 and 1.18: each clause is a phrase, and a good loop reads as a sentence.  The planner's loops are written in `loop`, but `menus` imported Iterate in Exercise 1.21.3, so try two of them in Iterate.  Replace `plan-points` and `enough-tagged-p` in `planner.lisp` with these versions, and reload the system in your image.

### In the File

```lisp
(defun plan-points (plan servings)
  "The ration points every recipe in PLAN costs for SERVINGS people."
  (iter (for recipe in plan)
        (sum (recipe-points recipe servings))))

(defun enough-tagged-p (plan at-least)
  "True if PLAN has, for each (tag count) in AT-LEAST, at least count
recipes with that tag."
  (iter (for (tag count) in at-least)
        (always (>= (count-if (lambda (recipe) (tagged-p recipe tag)) plan)
                    count))))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :menus)


(plan-points kitchen::*week* 4)


(loop for recipe in kitchen::*week*
      sum (recipe-points recipe 4))


(enough-tagged-p kitchen::*week* '((breakfast 2) (vegetable 4)))


(enough-tagged-p kitchen::*week*
                 '((kitchen::breakfast 2) (kitchen::vegetable 4)))


(iter (for recipe in kitchen::*week*)
      (collect (recipe-name recipe)))


(in-package :kitchen)

```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
.
("meal-planner")

* (in-package :menus)
#<PACKAGE "MENUS">

* (plan-points kitchen::*week* 4)
217/6

* (loop for recipe in kitchen::*week*
        sum (recipe-points recipe 4))
217/6

* (enough-tagged-p kitchen::*week* '((breakfast 2) (vegetable 4)))
NIL

* (enough-tagged-p kitchen::*week*
                   '((kitchen::breakfast 2) (kitchen::vegetable 4)))
T

* (iter (for recipe in kitchen::*week*)
        (collect (recipe-name recipe)))
; in: ITER (FOR RECIPE IN KITCHEN::*WEEK*)
;     (MENUS::COLLECT (RECIPES:RECIPE-NAME MENUS::RECIPE))
; 
; caught STYLE-WARNING:
;   undefined function: MENUS::COLLECT
; 
; compilation unit finished
;   Undefined function:
;     COLLECT
;   caught 1 STYLE-WARNING condition
;; Error (UNDEFINED-FUNCTION): The function MENUS::COLLECT is undefined.

* (in-package :kitchen)
#<PACKAGE "KITCHEN">
```

`(in-package :menus)` moves you into the planner's own package, where Iterate's imported symbols are, and the unexported helpers like `enough-tagged-p` need no prefix.  `plan-points` gives the same answer, 217/6 points, written either way.  Compare the two: `loop for recipe in ... sum ...` reads as one sentence, while `iter` reads as a list of clauses, `(for ...)` and `(sum ...)`, each an ordinary Lisp form that you could wrap in a `when` or move around.  For a loop this small, the `loop` sentence is at least as clear.  In `enough-tagged-p`, Iterate's destructuring `for` and its `always` clause say the same as `loop`'s, but each clause stands on its own, and adding a third rule later would be one more clause, not a longer sentence.  That's why the planner keeps both: use whichever reads better for each loop.

The first `enough-tagged-p` call returns `NIL`, though the week has two breakfasts and six vegetable dishes.  You're in `menus` now, so `breakfast` here is `MENUS::BREAKFAST`, and the recipes' tags are `KITCHEN::BREAKFAST`: two different symbols, as Exercise 1.21.4 warned.  Written as `kitchen::breakfast`, the tags are the right symbols, and the answer is `T`.  Tags are data the kitchen writes, so you ask about them from the kitchen; if they ever had to be shared between packages, they'd have to be keywords too.

The last form is the same kind of mistake in the other direction.  `menus` imported only five of Iterate's symbols, and `collect` isn't one of them.  To `iter`, `(collect ...)` is a call to a function called `MENUS::COLLECT`, not a clause, and the compiler says so before the call fails.  You chose that import list in Exercise 1.21.3; now you've seen what it costs.  If the planner ever needs `collect`, it goes in the `:import-from` list.

Finally, `(in-package :kitchen)` takes you back where you work.

### Your Own Planner

Rewrite one of your planner's loops in the other language, `loop` if it was Iterate or Iterate if it was `loop`, and keep whichever version reads better.  Then make sure every Iterate clause word you use is imported into your package, and check what happens to one that isn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-16-reports/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-18-meal-plan-language/">Next &raquo;</a><li>
</ul>
