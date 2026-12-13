<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Diet Rules in Datalog</li>
</ol>

## Exercise 1.21.11

# Diet Rules in Datalog

Molly doesn't eat dairy, so the planner mustn't give her pancakes.  That's a rule, and rules about facts are what you built Datalog for in Chapter 1.20.  The facts are already in your image, scattered through the cookbook and the ingredients' property lists; the planner only has to say them in Datalog.  Save this in a file called `rules.lisp`.

### In the File

```lisp
;;;; rules.lisp -- diet rules in Datalog

(in-package :menus)

(defun load-diet-facts (diets)
  "Replace the Datalog database with facts about the cookbook and DIETS,
a list of (person avoided-category ...), and the rule for unsuitable
recipes.  Return how many ingredients the recipes contain."
  (clear-database)
  (dolist (recipe *recipes*)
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
  (length (ask '(:contains ?recipe ?ingredient))))

(defun suitable-recipes ()
  "The recipes in the cookbook that nobody in the household has to avoid."
  (let ((unsuitable (mapcar (lambda (bindings)
                              (cdr (assoc '?recipe bindings)))
                            (ask '(:unsuitable ?recipe ?person)))))
    (remove-if (lambda (recipe)
                 (member (recipe-name recipe) unsuitable))
               *recipes*)))
```

Add `rules` to the components in `meal-planner.asd`, after `shopping`.  Then, still in the same image, reload the system and try the rules.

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
               (:file "larder")
               (:file "cookbook")))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(load-diet-facts '((bill) (george) (molly dairy) (peggy)))


(ask '(:avoids ?person ?category))


(?- (:contains potato-bake ?ingredient))


(ask '(:unsuitable ?recipe ?person))


(mapcar #'recipe-name (suitable-recipes))


(length *recipes*)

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

* (load-diet-facts '((bill) (george) (molly dairy) (peggy)))
33

* (ask '(:avoids ?person ?category))
(((?CATEGORY . DAIRY) (?PERSON . MOLLY)))

* (?- (:contains potato-bake ?ingredient))
(((?INGREDIENT . MILK)) ((?INGREDIENT . CHEESE)) ((?INGREDIENT . POTATOES)))

* (ask '(:unsuitable ?recipe ?person))
(((?PERSON . MOLLY) (?RECIPE . PANCAKES))
 ((?PERSON . MOLLY) (?RECIPE . PORRIDGE))
 ((?PERSON . MOLLY) (?RECIPE . POTATO-BAKE)))

* (mapcar #'recipe-name (suitable-recipes))
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS CHICKEN-AND-RICE
 CABBAGE-ROLLS LENTIL-SOUP BEAN-STEW)

* (length *recipes*)
11
```

`load-diet-facts` is Lisp code that writes Datalog.  It starts with an empty database, then walks the cookbook and builds three kinds of fact: which recipes contain which ingredients, which category each ingredient is in, and which categories each person avoids.  It adds each one with `add-fact`, which you exported in Exercise 1.21.3.  A Datalog fact is just a list, so building one is just building a list.  That's a first taste of Challenge Three, and of the whole idea of code as data.

The relation names are keywords, like the units in Exercise 1.21.4.  The facts are built in `menus`, but you ask about them in `kitchen`; if the relations were ordinary symbols, `contains` in one package and `contains` in the other would be different symbols, and every question you asked from the kitchen would find nothing.  The recipe and ingredient names don't have that problem, because they came from the kitchen in the first place.

The rule says a recipe is unsuitable for a person if they avoid a category, an ingredient is in that category, and the recipe contains that ingredient.  `ask` and `?-` both answer it, and the only one who avoids anything is Molly, who rules out the pancakes, the porridge and the potato bake.  `?-` works from the kitchen because `kitchen` uses `datalog`.

`suitable-recipes` needs the opposite: every recipe that *isn't* unsuitable.  The Datalog you built in Chapter 1.20's regular exercises can't say "not", so `suitable-recipes` asks for the unsuitable recipes and removes them from the cookbook in Lisp.  If you did Extra Credit Exercises 1.20.14 and 1.20.15, your Datalog can say "not", and Extra Credit Exercise 1.21.20 will show you how to move this rule into it.  Either way, eight of the eleven recipes are left, and your cookbook still has all eleven: the rules choose recipes; they don't change the cookbook.

Notice also that `load-diet-facts` returns 33, the number of ingredient lines in the cookbook.  That's a quick check that it found every recipe.  If you added a recipe at the REPL, it would be counted too, because `load-diet-facts` reads `*recipes*` as it is in your image right now.

### Your Own Planner

Write your planner's rules in Datalog: a function that turns your items and your people into facts, at least one rule that combines three facts, and a function that uses `ask` to pick out the items that suit everyone.  Use keywords for your relation names.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-10-looking-inside/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-12-generate-and-test/">Next &raquo;</a><li>
</ul>
