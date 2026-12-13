<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Ingredients as Symbols</li>
</ol>

## Exercise 1.21.4

# Ingredients as Symbols

An ingredient needs a name, a category, a unit to measure it in, and a cost in ration points.  You could keep those in an association list, but every ingredient already has a perfectly good name, and in Lisp a name is a symbol, and every symbol has a property list of its own.  You met property lists on symbols in Exercise 1.5.4.  Here they make each ingredient its own little record, found by name, with no table to look it up in.

Save this in a file called `ingredients.lisp`.

### In the File

```lisp
;;;; ingredients.lisp -- ingredients as symbols

(in-package :recipes)

(defun define-ingredient (name &key category unit (points 0))
  "Make the symbol NAME an ingredient, with a CATEGORY, a UNIT and a cost
in ration POINTS for each unit.  An ingredient you count has no UNIT."
  (setf (get name 'ingredient) t
        (get name 'category) category
        (get name 'unit) unit
        (get name 'points) points)
  name)

(defun ingredient-p (name)
  "True if NAME is a symbol that has been defined as an ingredient."
  (and (symbolp name) (get name 'ingredient)))

(defun category (ingredient)
  "The category of INGREDIENT, such as GRAIN or DAIRY."
  (get ingredient 'category))

(defun unit (ingredient)
  "The keyword naming the unit INGREDIENT is measured in, or NIL."
  (get ingredient 'unit))

(defun points (ingredient)
  "The ration points one unit of INGREDIENT costs."
  (get ingredient 'points))
```

Then the Lerners' ingredients, in a file called `larder.lisp`.  It's in the `kitchen` package, because it's data, and the data lives in the kitchen.

### In the File

```lisp
;;;; larder.lisp -- the ingredients the Lerners cook with

(in-package :kitchen)

(define-ingredient 'flour    :category 'grain     :unit :cup   :points 1)
(define-ingredient 'oats     :category 'grain     :unit :cup   :points 1)
(define-ingredient 'rice     :category 'grain     :unit :cup   :points 1)
(define-ingredient 'milk     :category 'dairy     :unit :cup   :points 2)
(define-ingredient 'cheese   :category 'dairy     :unit :cup   :points 4)
(define-ingredient 'eggs     :category 'egg                    :points 1/2)
(define-ingredient 'beans    :category 'legume    :unit :cup   :points 1)
(define-ingredient 'lentils  :category 'legume    :unit :cup   :points 1)
(define-ingredient 'potatoes :category 'vegetable :unit :cup   :points 1/2)
(define-ingredient 'carrots  :category 'vegetable :unit :cup   :points 1/2)
(define-ingredient 'cabbage  :category 'vegetable :unit :cup   :points 1/2)
(define-ingredient 'tomatoes :category 'vegetable :unit :cup   :points 1)
(define-ingredient 'chicken  :category 'meat      :unit :pound :points 6)
(define-ingredient 'bacon    :category 'meat      :unit :pound :points 8)
```

Add both files to the components in `meal-planner.asd`, `ingredients` after `packages` and `larder` after that.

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
               (:file "larder")))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(ingredient-p 'flour)


(symbol-plist 'flour)


(list (category 'milk) (unit 'milk) (points 'milk))


(unit 'eggs)


(ingredient-p 'sawdust)


(ingredient-p "flour")


(eq 'cup 'recipes::cup)


(eq :cup (unit 'flour))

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
[package kitchen]
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (ingredient-p 'flour)
T

* (symbol-plist 'flour)
(POINTS 1 UNIT :CUP CATEGORY GRAIN RECIPES::INGREDIENT T)

* (list (category 'milk) (unit 'milk) (points 'milk))
(DAIRY :CUP 2)

* (unit 'eggs)
NIL

* (ingredient-p 'sawdust)
NIL

* (ingredient-p "flour")
NIL

* (eq 'cup 'recipes::cup)
NIL

* (eq :cup (unit 'flour))
T
```

`define-ingredient` stores four properties on the symbol, and `symbol-plist` shows them all.  Look at the last one: `RECIPES::INGREDIENT`.  The property *indicators*, the keys of the property list, are symbols too, and the ones `define-ingredient` uses were read in the `recipes` package and never exported.  No other package can stumble on them by accident, which is how a property list stays private to the code that owns it.  The readers `category`, `unit` and `points` are the interface; the indicators behind them aren't.

`eggs` has no unit, because you count eggs rather than measure them.  `ingredient-p` returns `NIL` for a symbol that was never defined as an ingredient, and for a string, which isn't a symbol at all.

The last two forms are why the units are keywords.  The symbol `cup` typed in `kitchen` and the symbol `cup` typed in `recipes` are two different symbols, as you learned in Exercise 1.13.5, so they aren't `eq`, even though they print the same way.  If `larder.lisp` had said `:unit 'cup`, every unit would have been `KITCHEN::CUP`, and any code in `menus` that compared it with `'cup` would have quietly failed.  A keyword is the same symbol in every package, so `:cup` is `:cup` wherever you write it.  Use keywords for names that have to mean the same thing in more than one package.

The ingredient names and categories are ordinary symbols in `kitchen`, and that's fine for now: the data and the code that reads it are all in the kitchen.  Keep this in mind, though.  It'll come back in Exercise 1.21.17.

### Your Own Planner

Write `ingredients.lisp` for your own planner's items, deciding what each item needs to record, and put your items in a data file of their own.  Use keywords for any values that other packages will compare, and try `symbol-plist` on a few of your items.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-03-packages/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-05-recipes/">Next &raquo;</a><li>
</ul>
