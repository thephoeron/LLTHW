<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Whole Measures</li>
</ol>

## Exercise 1.30.7

# Whole Measures

Exact arithmetic keeps every amount exact, but an exact amount isn't always one you can use.  Scale the pancakes to five people, and the recipe asks for 5/2 eggs.  Flour and milk are measured in cups, and half a cup is easy to measure, but eggs come one at a time.  The ingredients with no unit are the ones you count, and for those, only some numbers of servings work out.

Which numbers work is a question about divisors, and you already have the tools to answer it.  Each counted ingredient's share for one person is its amount divided by the number of people the recipe serves: the pancakes use 2 eggs for 4 people, so each person's share is 1/2 an egg.  For any number of people, you need that many halves, which is a whole number of eggs exactly when the number of people is a multiple of 2, the share's denominator.  Lisp keeps every ratio in its lowest terms, which it finds with the greatest common divisor, as you saw in Exercise 1.27.7, so `denominator` gives you the smallest number of people that the ingredient divides among evenly.  A number of servings that suits every counted ingredient at once has to be a multiple of every one of those denominators, and the smallest such number is their least common multiple, which `lcm` finds for you.

Add `whole-servings` to the end of `recipes.lisp`.

### In the File

```lisp
(defun whole-servings (recipe)
  "The smallest number of servings for which RECIPE needs a whole number
of everything that you count rather than measure, such as eggs."
  (reduce #'lcm
          (loop for (ingredient amount) in (recipe-ingredients recipe)
                unless (unit ingredient)
                  collect (denominator (/ amount (recipe-serves recipe))))
          :initial-value 1))
```

It's a new part of the interface, so add it to the export list of `recipes` in `packages.lisp`, after `recipe-points`.  The rest of the `defpackage` form stays as it was.

### In the File

```lisp
(defpackage :recipes
  (:use :cl)
  (:export #:define-ingredient #:ingredient-p #:category #:unit #:points
           #:make-recipe #:recipe-name #:recipe-serves
           #:recipe-ingredients #:recipe-tags
           #:*recipes* #:add-recipe #:find-recipe #:defrecipe
           #:scale-recipe #:recipe-points #:whole-servings
           #:make-pantry))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")

(in-package :kitchen)

(recipe-ingredients (scale-recipe (find-recipe 'pancakes) 5))

(denominator (/ 2 4))

(whole-servings (find-recipe 'pancakes))

(whole-servings (find-recipe 'bacon-and-eggs))

(mapcar #'whole-servings *recipes*)

(reduce #'lcm (mapcar #'whole-servings *recipes*))

(recipe-ingredients (scale-recipe (find-recipe 'pancakes) 6))
```

### What You Should See

In a fresh Lisp session:

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package recipes].................................
[package menus]...................................
[package kitchen]
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (recipe-ingredients (scale-recipe (find-recipe 'pancakes) 5))
((FLOUR 5/2) (MILK 15/8) (EGGS 5/2))

* (denominator (/ 2 4))
2

* (whole-servings (find-recipe 'pancakes))
2

* (whole-servings (find-recipe 'bacon-and-eggs))
1

* (mapcar #'whole-servings *recipes*)
(1 1 2 1 1 1 1 1 1 1 2)

* (reduce #'lcm (mapcar #'whole-servings *recipes*))
2

* (recipe-ingredients (scale-recipe (find-recipe 'pancakes) 6))
((FLOUR 3) (MILK 9/4) (EGGS 3))
```

Five people get 5/2 cups of flour and 15/8 cups of milk, which you can measure, and 5/2 eggs, which you can't.  The share of one egg for each person is 2/4, which Lisp has already reduced to 1/2 by dividing both numbers by their greatest common divisor, 2, so its denominator is 2, and the pancakes need an even number of people.  Bacon and eggs serves 2 with 4 eggs, a whole 2 eggs each, so any number of people works.

The list shows `whole-servings` for every recipe in the cookbook, newest first.  Only the pancakes and the fried rice use eggs in a way that doesn't divide evenly, and the least common multiple of the whole list is 2, so any even number of servings is safe for the whole cookbook.  Six people get exactly 3 eggs.

`reduce` with `:initial-value 1` makes `whole-servings` work for a recipe with nothing to count: `lcm` of nothing but the 1 is 1, so every number of servings is fine.  This is also why `lcm` is the right operation and multiplying the denominators isn't.  Two denominators of 2 and 4 need multiples of 4, not of 8.

Notice that `whole-servings` needed nothing new from the planner.  It's built from readers you already had, and the one change to `packages.lisp` was a decision to make it part of the interface.

### Your Own Planner

Find the things in your planner that only come in whole numbers: people, packets, tickets, seats.  Write a function that tells you which quantities keep them whole, and decide whether it belongs in your package's interface.  If your planner has nothing like that, use `gcd` or `lcm` to answer a question it does have, such as the largest number of equal portions that two quantities share.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-06-scaling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-08-pantry/">Next &raquo;</a><li>
</ul>
