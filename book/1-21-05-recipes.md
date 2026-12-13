<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Recipes and Keyword Arguments</li>
</ol>

## Exercise 1.21.5

# Recipes and Keyword Arguments

A recipe has a name, the number of people it serves, its ingredients with their amounts, and some tags that describe the dish.  Most recipes serve four, and most have only a tag or two, so `make-recipe` takes everything but the name as keyword parameters, with defaults, as you learned in Exercises 1.9.9 and 1.9.11.  Save this in a file called `recipes.lisp`.

### In the File

```lisp
;;;; recipes.lisp -- recipes and the cookbook

(in-package :recipes)

(defvar *recipes* '()
  "The cookbook: a list of recipes, the most recently added first.")

(defun make-recipe (name &key (serves 4) ingredients tags)
  "Make a recipe called NAME that SERVES a number of people.
INGREDIENTS is a list of (ingredient amount) lists, and TAGS a list
of symbols describing the dish."
  (dolist (item ingredients)
    (unless (ingredient-p (first item))
      (error "~S in recipe ~S is not an ingredient." (first item) name)))
  (list :name name :serves serves :ingredients ingredients :tags tags))

(defun recipe-name (recipe) (getf recipe :name))
(defun recipe-serves (recipe) (getf recipe :serves))
(defun recipe-ingredients (recipe) (getf recipe :ingredients))
(defun recipe-tags (recipe) (getf recipe :tags))

(defun add-recipe (recipe)
  "Add RECIPE to the cookbook, replacing any recipe with the same name."
  (setf *recipes*
        (cons recipe (remove (recipe-name recipe) *recipes*
                             :key #'recipe-name)))
  (recipe-name recipe))

(defun find-recipe (name)
  "The recipe in the cookbook called NAME, or NIL."
  (find name *recipes* :key #'recipe-name))
```

Then the Lerners' recipes, in a file called `cookbook.lisp`.

### In the File

```lisp
;;;; cookbook.lisp -- the Lerners' recipes

(in-package :kitchen)

(add-recipe (make-recipe 'pancakes :tags '(breakfast)
                         :ingredients '((flour 2) (milk 3/2) (eggs 2))))
(add-recipe (make-recipe 'porridge :tags '(breakfast)
                         :ingredients '((oats 2) (milk 2))))
(add-recipe (make-recipe 'bean-stew :serves 6 :tags '(vegetable)
                         :ingredients '((beans 3) (carrots 2)
                                        (tomatoes 2) (potatoes 2))))
(add-recipe (make-recipe 'lentil-soup :tags '(vegetable)
                         :ingredients '((lentils 2) (carrots 1) (tomatoes 1))))
(add-recipe (make-recipe 'cabbage-rolls :tags '(vegetable)
                         :ingredients '((cabbage 2) (rice 1) (tomatoes 1))))
(add-recipe (make-recipe 'chicken-and-rice :tags '(meat)
                         :ingredients '((chicken 2) (rice 2) (carrots 1))))
(add-recipe (make-recipe 'potato-bake :tags '(vegetable)
                         :ingredients '((potatoes 4) (cheese 1) (milk 1))))
(add-recipe (make-recipe 'bacon-and-eggs :serves 2 :tags '(breakfast meat)
                         :ingredients '((bacon 1/2) (eggs 4))))
(add-recipe (make-recipe 'fried-rice :tags '(vegetable)
                         :ingredients '((rice 3) (eggs 2) (carrots 1)
                                        (cabbage 1))))
(add-recipe (make-recipe 'potato-hash :tags '(breakfast vegetable)
                         :ingredients '((potatoes 3) (carrots 1) (eggs 4))))
(add-recipe (make-recipe 'tomato-soup :tags '(vegetable)
                         :ingredients '((tomatoes 3) (carrots 1) (rice 1/2))))
```

Add both files to the components in `meal-planner.asd`: `recipes` after `ingredients`, since it calls `ingredient-p`, and `cookbook` last, after `larder`, since the recipes use the ingredients.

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
               (:file "larder")
               (:file "cookbook")))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(length *recipes*)


(mapcar #'recipe-name *recipes*)


(find-recipe 'lentil-soup)


(recipe-serves (find-recipe 'bean-stew))


(recipe-tags (find-recipe 'potato-hash))


(find-recipe 'mud-pie)


(make-recipe 'toast :ingredients '((flour 1/2)))


(make-recipe 'mud-pie :ingredients '((mud 2) (water 1)))


(add-recipe (make-recipe 'porridge :serves 2 :tags '(breakfast)
                                   :ingredients '((oats 1) (milk 1))))


(length *recipes*)


(recipe-serves (find-recipe 'porridge))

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

* (length *recipes*)
11

* (mapcar #'recipe-name *recipes*)
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS POTATO-BAKE CHICKEN-AND-RICE
 CABBAGE-ROLLS LENTIL-SOUP BEAN-STEW PORRIDGE PANCAKES)

* (find-recipe 'lentil-soup)
(:NAME LENTIL-SOUP :SERVES 4 :INGREDIENTS
 ((LENTILS 2) (CARROTS 1) (TOMATOES 1)) :TAGS (VEGETABLE))

* (recipe-serves (find-recipe 'bean-stew))
6

* (recipe-tags (find-recipe 'potato-hash))
(BREAKFAST VEGETABLE)

* (find-recipe 'mud-pie)
NIL

* (make-recipe 'toast :ingredients '((flour 1/2)))
(:NAME TOAST :SERVES 4 :INGREDIENTS ((FLOUR 1/2)) :TAGS NIL)

* (make-recipe 'mud-pie :ingredients '((mud 2) (water 1)))
;; Error (SIMPLE-ERROR): MUD in recipe MUD-PIE is not an ingredient.

* (add-recipe (make-recipe 'porridge :serves 2 :tags '(breakfast)
                                     :ingredients '((oats 1) (milk 1))))
PORRIDGE

* (length *recipes*)
11

* (recipe-serves (find-recipe 'porridge))
2
```

A recipe is a property list, and it prints as one, but nothing outside `recipes.lisp` should ever call `getf` on it.  `recipe-name`, `recipe-serves`, `recipe-ingredients` and `recipe-tags` are the interface.  If you ever change how a recipe is stored, say to one of the structures or classes you'll meet in Part Two, only these four functions change, and everything that uses them keeps working.

`make-recipe` fills in its defaults, so `toast` serves four and has no tags, and it refuses an ingredient it doesn't know, with an error message that names the recipe.  Catching mistakes when the data is made, rather than when it's used, means the error points straight at the problem.

The cookbook is a list in a global variable, made with `defvar`, the most recent recipe first.  `add-recipe` uses `remove` with `:key #'recipe-name` to take out any recipe with the same name before adding the new one, so adding `porridge` again replaces it rather than making two.  The cookbook still has eleven recipes, and the new porridge serves two.  That choice matters more than it looks.  You'll reload `cookbook.lisp` many times in Challenge Two, and every time, each recipe will replace itself instead of piling up.

### Your Own Planner

Write `make-recipe` for your own items, or whatever your planner combines them into, with keyword parameters and sensible defaults, and accessor functions for every field.  Put your data in a file of its own, and check that adding the same item twice replaces it.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-04-ingredients/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-06-scaling/">Next &raquo;</a><li>
</ul>
