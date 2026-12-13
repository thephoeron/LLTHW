<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Scaling with Exact Arithmetic</li>
</ol>

## Exercise 1.21.6

# Scaling with Exact Arithmetic

A recipe for four is no use when six people come to dinner.  `scale-recipe` makes a copy of a recipe with every amount multiplied by the right factor, and `recipe-points` adds up what a recipe costs in ration points.  Add these definitions to the end of `recipes.lisp`.

### In the File

```lisp
(defun scale-recipe (recipe servings)
  "A copy of RECIPE with every amount scaled to serve SERVINGS people."
  (let ((factor (/ servings (recipe-serves recipe))))
    (make-recipe (recipe-name recipe)
                 :serves servings
                 :tags (recipe-tags recipe)
                 :ingredients (loop for (ingredient amount)
                                      in (recipe-ingredients recipe)
                                    collect (list ingredient
                                                  (* amount factor))))))

(defun recipe-points (recipe &optional (servings (recipe-serves recipe)))
  "The ration points RECIPE costs to make for SERVINGS people."
  (loop for (ingredient amount)
          in (recipe-ingredients (scale-recipe recipe servings))
        sum (* amount (points ingredient))))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(scale-recipe (find-recipe 'lentil-soup) 6)


(recipe-points (find-recipe 'lentil-soup))


(recipe-points (find-recipe 'bean-stew))


(recipe-points (find-recipe 'bean-stew) 4)


(float (recipe-points (find-recipe 'bean-stew) 4))


(let ((stew (find-recipe 'bean-stew)))
  (equal (recipe-ingredients (scale-recipe (scale-recipe stew 7) 6))
         (recipe-ingredients stew)))


(* 3 (/ 6 7) (/ 7 6))


(* 3 (/ 6.0 7) (/ 7.0 6))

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

* (scale-recipe (find-recipe 'lentil-soup) 6)
(:NAME LENTIL-SOUP :SERVES 6 :INGREDIENTS
 ((LENTILS 3) (CARROTS 3/2) (TOMATOES 3/2)) :TAGS (VEGETABLE))

* (recipe-points (find-recipe 'lentil-soup))
7/2

* (recipe-points (find-recipe 'bean-stew))
7

* (recipe-points (find-recipe 'bean-stew) 4)
14/3

* (float (recipe-points (find-recipe 'bean-stew) 4))
4.6666665

* (let ((stew (find-recipe 'bean-stew)))
    (equal (recipe-ingredients (scale-recipe (scale-recipe stew 7) 6))
           (recipe-ingredients stew)))
T

* (* 3 (/ 6 7) (/ 7 6))
3

* (* 3 (/ 6.0 7) (/ 7.0 6))
2.9999998
```

`scale-recipe` works out its factor with `/`, and since both numbers are integers, the factor is a rational, as you learned in Chapter 1.6.  Scaling the lentil soup from four servings to six multiplies everything by 3/2, so a cup of carrots becomes exactly 3/2 of a cup.  It doesn't become 1.5, or anything close to it; it's exact.  It goes through `make-recipe` to build the copy, so the copy is checked like any other recipe.

`recipe-points` has an optional parameter whose default is computed from another parameter: `servings` defaults to the recipe's own number of servings, so with no second argument you get the cost of the recipe as written.  You learned in Exercise 1.9.9 that a default can be any expression, and that it can use the parameters before it; this is where that pays off.  The bean stew serves six and costs 7 points.  Made for four, it costs exactly 14/3.

Both functions destructure each ingredient in a `loop` clause, `for (ingredient amount) in ...`, as you learned in Chapter 1.17.  `collect` builds the new list in `scale-recipe`, and `sum` adds up the cost in `recipe-points`.

The next form scales the stew up to seven servings and back down to six, and gets back exactly the ingredients it started with.  The last two forms show why that matters.  With rationals, 6/7 times 7/6 is exactly 1, so three of them make 3.  With floats, the same arithmetic gives 2.9999998.  A floating-point number can't hold 6/7 exactly, and the error grows with every step.  A planner that scales recipes again and again would drift, and two shopping lists that should match wouldn't.  So the planner keeps every amount exact, and turns it into a float only when it prints it, in Exercise 1.21.16.

### Your Own Planner

Add a way to scale your own items, if they have amounts, and a way to add up what they cost.  Keep every quantity exact, and use an optional or keyword parameter whose default comes from the data.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-05-recipes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-07-pantry/">Next &raquo;</a><li>
</ul>
