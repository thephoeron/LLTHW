<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Diet Rules with Negation</li>
</ol>

## Extra Credit Exercise 1.21.20

# Diet Rules with Negation

This exercise builds on Extra Credit Exercises 1.20.14 and 1.20.15, so your `datalog.lisp` has to have their negation, its safety rule and stratified evaluation.  If you skipped them, skip this one too.

In Exercise 1.21.11, `suitable-recipes` asked Datalog for the unsuitable recipes and took them away in Lisp, because the Datalog of Chapter 1.20's regular exercises can't say "not".  Yours can.  First, change `ask` in `datalog.lisp` to evaluate with `stratified-eval`, as Exercise 1.20.15 changed `?-`; otherwise a rule with `not` in it would be evaluated in the wrong order.

### In the File

```lisp
(defun ask (pattern)
  "Return a list of bindings, one for each fact that answers PATTERN."
  (query pattern (stratified-eval (reverse *rules*) *facts*)))
```

Then replace `rules.lisp` with this version, which says "suitable" in Datalog.

### In the File

```lisp
;;;; rules.lisp -- diet rules in Datalog

(in-package :menus)

(defun load-diet-facts (diets)
  "Replace the Datalog database with facts about the cookbook and DIETS,
a list of (person avoided-category ...), and the rules for unsuitable
and suitable recipes.  Return how many ingredients the recipes contain."
  (clear-database)
  (dolist (recipe *recipes*)
    (add-fact (list :recipe (recipe-name recipe)))
    (loop for (ingredient) in (recipe-ingredients recipe)
          do (add-fact (list :contains (recipe-name recipe) ingredient))
             (add-fact (list :in-category ingredient (category ingredient)))))
  (loop for (person . avoided) in diets
        do (dolist (category avoided)
             (add-fact (list :avoids person category))))
  (defrule (:unsuitable ?recipe ?person)
    (:avoids ?person ?category)
    (:in-category ?ingredient ?category)
    (:contains ?recipe ?ingredient))
  (defrule (:avoided ?recipe)
    (:unsuitable ?recipe ?person))
  (defrule (:suitable ?recipe)
    (:recipe ?recipe)
    (not (:avoided ?recipe)))
  (length (ask '(:contains ?recipe ?ingredient))))

(defun suitable-recipes ()
  "The recipes in the cookbook that nobody in the household has to avoid."
  (mapcar (lambda (bindings)
            (find-recipe (cdr (assoc '?recipe bindings))))
          (ask '(:suitable ?recipe))))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(load-diet-facts '((bill) (george) (molly dairy) (peggy)))


(?- (:avoided ?recipe))


(mapcar #'recipe-name (suitable-recipes))


(macroexpand-1 '(defrule (:suitable ?recipe)
                 (:recipe ?recipe)
                 (not (:unsuitable ?recipe ?person))))


(mapcar #'recipe-name
        (plan-week (suitable-recipes) :budget 40
                                      :at-least '((breakfast 2) (vegetable 4))))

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
[package kitchen]..
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (load-diet-facts '((bill) (george) (molly dairy) (peggy)))
33

* (?- (:avoided ?recipe))
(((?RECIPE . PANCAKES)) ((?RECIPE . PORRIDGE)) ((?RECIPE . POTATO-BAKE)))

* (mapcar #'recipe-name (suitable-recipes))
(BEAN-STEW LENTIL-SOUP CABBAGE-ROLLS CHICKEN-AND-RICE BACON-AND-EGGS FRIED-RICE
 POTATO-HASH TOMATO-SOUP)

* (macroexpand-1 '(defrule (:suitable ?recipe)
                   (:recipe ?recipe)
                   (not (:unsuitable ?recipe ?person))))
;; Error (SIMPLE-ERROR): Unsafe rule ((:SUITABLE ?RECIPE) (:RECIPE ?RECIPE) (NOT (:UNSUITABLE ?RECIPE ?PERSON))): ?PERSON in (NOT (:UNSUITABLE ?RECIPE ?PERSON)) is not bound by a positive literal.

* (mapcar #'recipe-name
          (plan-week (suitable-recipes) :budget 40
                                        :at-least '((breakfast 2) (vegetable 4))))
(BEAN-STEW LENTIL-SOUP CABBAGE-ROLLS BACON-AND-EGGS FRIED-RICE POTATO-HASH
 TOMATO-SOUP)
```

`load-diet-facts` now adds a `:recipe` fact for every recipe, so Datalog knows the whole cookbook, and two more rules.  A recipe is `:avoided` if it's unsuitable for anyone, and a recipe is `:suitable` if it's a recipe and isn't avoided.  `suitable-recipes` just asks for the suitable ones and finds each recipe by name.

Why the extra `:avoided` rule?  The third form tries to say it all in one rule, and the safety check from Exercise 1.20.14 refuses it: `?person` appears only inside the `not`, so nothing binds it.  "Not unsuitable for some person" doesn't say *which* person, and a negated literal can only throw away bindings, never make them.  `:avoided` forgets which person, so its negation has nothing left unbound.

The same eight recipes come back, but in the opposite order, because your Datalog keeps its facts newest first.  The planner's generator takes the recipes in the order it's given them, so the last form's plan is the same seven dishes as before, in a different order.  If the order of a plan matters to you, sort the recipes before you plan; if it doesn't, nothing has changed.

### Your Own Planner

If your Datalog has negation, move your own planner's "suits everyone" rule into it, with whatever extra rule its safety check needs, and check that it picks the same items as your Lisp version.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-19-running/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-21-cookbook-as-code/">Next &raquo;</a><li>
</ul>
