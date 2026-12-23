<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Fixing Bugs Without Restarting</li>
</ol>

## Exercise 1.30.13

# Fixing Bugs Without Restarting

Every program has bugs, and in a live image you fix them without stopping.  To see how, you're going to make one on purpose.  `enough-tagged-p` would read better if the test inside its `lambda` had a name, so replace it in `planner.lisp` with this version, which calls a helper called `tagged-p`.  Then forget to write `tagged-p`, save the file, and reload.

### In the File

```lisp
(defun enough-tagged-p (plan at-least)
  "True if PLAN has, for each (tag count) in AT-LEAST, at least count
recipes with that tag."
  (loop for (tag count) in at-least
        always (>= (count-if (lambda (recipe) (tagged-p recipe tag)) plan)
                   count)))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")

(plan-week (suitable-recipes) :budget 40
                              :at-least '((breakfast 2) (vegetable 4)))
```

Now you're in the debugger.  Don't leave it.  Add `tagged-p` to `planner.lisp`, just before `enough-tagged-p`, and save the file.

### In the File

```lisp
(defun tagged-p (recipe tag)
  "True if RECIPE has TAG among its tags."
  (member tag (recipe-tags recipe)))
```

Then, at the debugger's `0]` prompt, reload the system and continue.  Back at the ordinary prompt, try the rest.

```lisp
(ql:quickload "meal-planner")

continue

(mapcar #'recipe-name *)

(trace menus::tagged-p)

(plan-week (suitable-recipes) :days 2 :at-least '((breakfast 1)))

(untrace)

(funcall *pantry* :have 'eggs)
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

("meal-planner")

* (plan-week (suitable-recipes) :budget 40
                                :at-least '((breakfast 2) (vegetable 4)))

debugger invoked on a UNDEFINED-FUNCTION @B800000C4C in thread
#<THREAD tid=1399 "main thread" RUNNING {1200038003}>:
  The function MENUS::TAGGED-P is undefined.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE      ] Retry calling MENUS::TAGGED-P.
  1: [USE-VALUE     ] Call specified function.
  2: [RETURN-VALUE  ] Return specified values.
  3: [RETURN-NOTHING] Return zero values.
  4: [ABORT         ] Exit debugger, returning to top level.

("undefined function" (:NAME TOMATO-SOUP :SERVES 4 :INGREDIENTS ((TOMATOES 3) (CARROTS 1) (RICE 1/2)) :TAGS (VEGETABLE)) BREAKFAST)
0] (ql:quickload "meal-planner")
; No debug variables for current frame: using EVAL instead of EVAL-IN-FRAME.
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

("meal-planner")
0] continue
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

* (trace menus::tagged-p)
(MENUS::TAGGED-P)

* (plan-week (suitable-recipes) :days 2 :at-least '((breakfast 1)))
  0: (MENUS::TAGGED-P
      (:NAME KITCHEN::TOMATO-SOUP :SERVES 4 :INGREDIENTS
       ((KITCHEN::TOMATOES 3) (KITCHEN::CARROTS 1) (KITCHEN::RICE 1/2)) :TAGS
       (KITCHEN::VEGETABLE))
      KITCHEN::BREAKFAST)
  0: MENUS::TAGGED-P returned NIL
  0: (MENUS::TAGGED-P
      (:NAME KITCHEN::POTATO-HASH :SERVES 4 :INGREDIENTS
       ((KITCHEN::POTATOES 3) (KITCHEN::CARROTS 1) (KITCHEN::EGGS 4)) :TAGS
       (KITCHEN::BREAKFAST KITCHEN::VEGETABLE))
      KITCHEN::BREAKFAST)
  0: MENUS::TAGGED-P returned (BREAKFAST VEGETABLE)
((:NAME TOMATO-SOUP :SERVES 4 :INGREDIENTS
  ((TOMATOES 3) (CARROTS 1) (RICE 1/2)) :TAGS (VEGETABLE))
 (:NAME POTATO-HASH :SERVES 4 :INGREDIENTS ((POTATOES 3) (CARROTS 1) (EGGS 4))
  :TAGS (BREAKFAST VEGETABLE)))
1

* (untrace)
T

* (funcall *pantry* :have 'eggs)
8
```

Quicklisp loaded the broken file without a word.  A call to a function that doesn't exist yet isn't an error in Lisp, because you might define it later, so the compiler only notes it, and `ql:quickload` keeps quiet about notes like that unless you ask for them.

The error came when `plan-week` first called `tagged-p`, and it put you in the debugger, as you learned in Exercise 1.3.3, with the program stopped right where it was: in `enough-tagged-p`, testing the first plan that came within the budget.  Read the restarts from Exercise 1.3.4.  `ABORT` would throw the whole call away.  `CONTINUE` is more interesting: *Retry calling* `MENUS::TAGGED-P`.  If `tagged-p` existed now, the program could carry on as if it always had.

So you made it exist.  The debugger's prompt is a REPL too, and you can evaluate anything there; SBCL notes that it's evaluating in the global environment, not the stopped frame's, which is fine for reloading a system.  You fixed the file, reloaded the system from inside the debugger, and chose `continue`.  The stopped call went ahead, every later call to `tagged-p` found the new function, and `plan-week` returned the same plan as in the last exercise.  You fixed a bug in a running program without losing its place.

`trace` shows every call to `tagged-p`, with its arguments and what it returns, as you learned in Exercise 1.11.5.  The planner needs only one breakfast in two days, so the first plan passes after two calls.  `trace` prints every symbol with its package prefix, whatever package you're in, so a recipe looks busier than usual; that's normal.  Always `untrace` when you're done, or a big run will bury you in output.

The last form is the point of the exercise.  Through the error, the debugger, the reload and the trace, your pantry kept its eight eggs, your cookbook kept all eleven recipes, and your diet facts stayed loaded.  Nothing was restarted.

### Your Own Planner

Break one of your own planner's functions on purpose, by calling a helper that doesn't exist yet.  Run your planner, and when you land in the debugger, write the helper, reload, and choose `continue`.  Then trace one of your test functions while your planner runs, and `untrace` it.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-12-generate-and-test/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-14-growing-the-planner/">Next &raquo;</a><li>
</ul>
