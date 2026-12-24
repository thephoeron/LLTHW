<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">A Language for Recipes</li>
</ol>

## Exercise 1.30.20

# A Language for Recipes

This is the first exercise of Challenge Three, Code as Data.  Look at `cookbook.lisp`.  Every recipe in it says `add-recipe`, `make-recipe`, `:ingredients` and a quote, and none of that has anything to do with cooking.  A cookbook should read like a cookbook.  In Chapter 1.29 you learned to write a macro that lets a domain be written in its own notation, so do that here: add `defrecipe` to the end of `recipes.lisp`.  It's already in the `recipes` export list.

### In the File

```lisp
(defmacro defrecipe (name (&key (serves 4) tags) &body ingredients)
  "Define a recipe called NAME and add it to the cookbook.  Each of the
INGREDIENTS is written (ingredient amount)."
  (dolist (item ingredients)
    (unless (ingredient-p (first item))
      (error "~S in recipe ~S is not an ingredient." (first item) name)))
  `(add-recipe (make-recipe ',name
                            :serves ,serves
                            :tags ',tags
                            :ingredients ',ingredients)))
```

Then rewrite `cookbook.lisp` in the new notation.

### In the File

```lisp
;;;; cookbook.lisp -- the Lerners' recipes

(in-package :kitchen)

(defrecipe pancakes (:tags (breakfast))
  (flour 2) (milk 3/2) (eggs 2))

(defrecipe porridge (:tags (breakfast))
  (oats 2) (milk 2))

(defrecipe bean-stew (:serves 6 :tags (vegetable))
  (beans 3) (carrots 2) (tomatoes 2) (potatoes 2))

(defrecipe lentil-soup (:tags (vegetable))
  (lentils 2) (carrots 1) (tomatoes 1))

(defrecipe cabbage-rolls (:tags (vegetable))
  (cabbage 2) (rice 1) (tomatoes 1))

(defrecipe chicken-and-rice (:tags (meat))
  (chicken 2) (rice 2) (carrots 1))

(defrecipe potato-bake (:tags (vegetable))
  (potatoes 4) (cheese 1) (milk 1))

(defrecipe bacon-and-eggs (:serves 2 :tags (breakfast meat))
  (bacon 1/2) (eggs 4))

(defrecipe fried-rice (:tags (vegetable))
  (rice 3) (eggs 2) (carrots 1) (cabbage 1))

(defrecipe potato-hash (:tags (breakfast vegetable))
  (potatoes 3) (carrots 1) (eggs 4))

(defrecipe tomato-soup (:tags (vegetable))
  (tomatoes 3) (carrots 1) (rice 1/2))
```

Save both files, and reload the system in your image.  Then make a file called `pie.lisp` in the folder your Lisp was started in, with a new ingredient and a recipe that uses it, and compile it.

### In the File

```lisp
(in-package :kitchen)

(define-ingredient 'apples :category 'fruit :unit :cup :points 1)

(defrecipe apple-pie (:tags (dessert))
  (apples 3) (flour 2))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")

(length *recipes*)

(macroexpand-1 '(defrecipe toast (:serves 2 :tags (breakfast))
                 (flour 1/2) (eggs 1)))

(macroexpand-1 '(defrecipe mud-pie ()
                 (mud 2) (water 1)))

(compile-file "pie.lisp")

(ingredient-p 'apples)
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

* (length *recipes*)
11

* (macroexpand-1 '(defrecipe toast (:serves 2 :tags (breakfast))
                   (flour 1/2) (eggs 1)))
(ADD-RECIPE
 (MAKE-RECIPE 'TOAST :SERVES 2 :TAGS '(BREAKFAST) :INGREDIENTS
              '((FLOUR 1/2) (EGGS 1))))
T

* (macroexpand-1 '(defrecipe mud-pie ()
                   (mud 2) (water 1)))
;; Error (SIMPLE-ERROR): MUD in recipe MUD-PIE is not an ingredient.

* (compile-file "pie.lisp")
; compiling file "/home/you/pie.lisp" (written 13 DEC 2026 12:44:53 PM):

; file: /home/you/pie.lisp
; in: DEFRECIPE APPLE-PIE
;     (RECIPES:DEFRECIPE KITCHEN::APPLE-PIE
;         (:TAGS (KITCHEN::DESSERT))
;       (KITCHEN::APPLES 3)
;       (KITCHEN::FLOUR 2))
; 
; caught ERROR:
;   (during macroexpansion of (DEFRECIPE APPLE-PIE
;       ...))
;   APPLES in recipe APPLE-PIE is not an ingredient.
; 
; compilation unit finished
;   caught 1 ERROR condition


; wrote /home/you/pie.fasl
; compilation finished in 0:00:00.000
#P"/home/you/pie.fasl"
T
T

* (ingredient-p 'apples)
NIL
```

`defrecipe`'s lambda list does a lot of the work.  The recipe's options are a destructuring list with keyword parameters, `(&key (serves 4) tags)`, as you saw in the destructuring lambda lists of Exercise 1.9.15, so `(:tags (breakfast))` and `()` are both fine, and the ingredients are the `&body`.  The macro checks every ingredient *while it expands*, as `defrule` checked its rules in Exercise 1.29.12, so a recipe with an unknown ingredient never becomes code at all.  `macroexpand-1` shows the expansion is just the `add-recipe` call you were writing by hand, and the mud pie never gets that far.  The reloaded cookbook still has eleven recipes, so the new notation means exactly what the old one did.

Then the surprise.  `pie.lisp` defines `apples`, and then a recipe that uses it, and the compiler refuses the recipe: `APPLES in recipe APPLE-PIE is not an ingredient`.  `compile-file`'s third value, `T`, says the compilation failed.  The file's date and your folder will be different on your computer.

The reason is *when* each form runs.  Compiling a file doesn't run its forms; it translates them, so `define-ingredient` hasn't run yet, and `(ingredient-p 'apples)` is still `NIL` afterwards.  But a macro *does* run while the file is compiled, because the compiler has to expand it to know what code to write.  So `defrecipe` asked whether `apples` was an ingredient before anything had made it one.

This is why the planner keeps its ingredients and its recipes in different files.  `larder.lisp` comes before `cookbook.lisp` in a serial system, and ASDF compiles *and loads* each file before it compiles the next, as you saw in Exercise 1.12.16.  By the time `cookbook.lisp` is compiled, every ingredient has been defined.  Exercise 1.30.2 promised the order of the components would matter, and this is how.  It's a lesson you'll meet again in every language you design: a macro that checks its input can only check against what exists when it expands.

### Your Own Planner

Write a defining macro for your own planner's data, with a lambda list that makes its notation read naturally, and have it check its input as it expands.  Rewrite your data file in the new notation, and make sure anything the macro checks against is defined in an earlier file.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-19-growing-the-planner/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-21-recipes-from-text/">Next &raquo;</a><li>
</ul>
