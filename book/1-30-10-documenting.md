<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Documenting the Interface</li>
</ol>

## Exercise 1.30.10

# Documenting the Interface

An interface is only as good as what it tells the people who use it.  The export lists in `packages.lisp` say which names other packages may use, and the documentation strings say what those names do.  Before the capstone, check that the interface you've designed is documented, with the tools you wrote in Chapter 1.24.

Copy `explore.lisp`, from the end of Exercise 1.24.16, into your `meal-planner` folder.  It isn't one of the system's components, because it isn't part of the planner: it's a tool for looking at the planner, which you load yourself when you want it.  Its `manual` uses `trivial-arguments` to find each function's lambda list, so load that too.

### In the REPL

```lisp
(ql:quickload '("meal-planner" "trivial-arguments"))

(in-package :kitchen)

(load (merge-pathnames "explore.lisp"
                       (asdf:component-pathname
                        (asdf:find-system "meal-planner"))))

(explore:undocumented :recipes)

(explore:survey :menus)

(explore:undocumented :menus)

(explore:undocumented :datalog)

(explore:manual :recipes)
```

### What You Should See

In a fresh Lisp session:

```lisp
* (ql:quickload '("meal-planner" "trivial-arguments"))
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"

To load "trivial-arguments":
  Load 1 ASDF system:
    trivial-arguments
; Loading "trivial-arguments"

("meal-planner" "trivial-arguments")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (load (merge-pathnames "explore.lisp"
                         (asdf:component-pathname
                          (asdf:find-system "meal-planner"))))
T

* (explore:undocumented :recipes)
(DEFRECIPE RECIPE-INGREDIENTS RECIPE-NAME RECIPE-SERVES RECIPE-TAGS)

* (explore:survey :menus)
((LOAD-DIET-FACTS) (PLAN-POINTS) (PLAN-WEEK) (PRINT-MENU) (PRINT-SHOPPING-LIST)
 (SHOPPING-LIST) (SUITABLE-RECIPES))

* (explore:undocumented :menus)
(LOAD-DIET-FACTS PLAN-POINTS PLAN-WEEK PRINT-MENU PRINT-SHOPPING-LIST
 SHOPPING-LIST SUITABLE-RECIPES)

* (explore:undocumented :datalog)
(?- ADD-FACT CLEAR-DATABASE DEFFACT DEFRULE)

* (explore:manual :recipes)
# Recipes

## `*recipes*`

The cookbook: a list of recipes, the most recently added first.

## `(add-recipe recipe)`

Add RECIPE to the cookbook, replacing any recipe with the same name.

## `(category ingredient)`

The category of INGREDIENT, such as GRAIN or DAIRY.

## `(define-ingredient name &key category unit (points 0))`

Make the symbol NAME an ingredient, with a CATEGORY, a UNIT and a cost
in ration POINTS for each unit.  An ingredient you count has no UNIT.

## `defrecipe`

## `(find-recipe name)`

The recipe in the cookbook called NAME, or NIL.

## `(ingredient-p name)`

True if NAME is a symbol that has been defined as an ingredient.

## `(make-pantry &rest stock)`

Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed.

## `(make-recipe name &key (serves 4) ingredients tags)`

Make a recipe called NAME that SERVES a number of people.
INGREDIENTS is a list of (ingredient amount) lists, and TAGS a list
of symbols describing the dish.

## `(points ingredient)`

The ration points one unit of INGREDIENT costs.

## `(recipe-ingredients recipe)`

## `(recipe-name recipe)`

## `(recipe-points recipe &optional (servings (recipe-serves recipe)))`

The ration points RECIPE costs to make for SERVINGS people.

## `(recipe-serves recipe)`

## `(recipe-tags recipe)`

## `(scale-recipe recipe servings)`

A copy of RECIPE with every amount scaled to serve SERVINGS people.

## `(unit ingredient)`

The keyword naming the unit INGREDIENT is measured in, or NIL.

## `(whole-servings recipe)`

The smallest number of servings for which RECIPE needs a whole number
of everything that you count rather than measure, such as eggs.

NIL
```

`undocumented` finds five names in `recipes` without a documentation string.  One is `defrecipe`, which is in the export list but won't be written until Challenge Three, so it has nothing to document yet.  The other four are the readers `recipe-name`, `recipe-serves`, `recipe-ingredients` and `recipe-tags`.  Each of them is a single line that reads one value out of a recipe, and its name says exactly which.  Documenting them would add four strings that repeat their names, so I've left them as they are, and that's a decision you can make for your own planner too.  Every exported function that does any real work has its string.

`survey` lists each external symbol of `menus` with the kinds of thing it names, and every one of them names nothing yet.  They're the parts of the planner that Challenges Two and Three will write, and you put their names in the export list in Exercise 1.30.3 before writing a line of them.  Until then, `undocumented` reports every one of them, because a function that doesn't exist has no documentation either.  Run it again at the end of the chapter, and the list should be empty.

Your Datalog's interface is a different story.  Chapter 1.29 built it one exercise at a time, and the only exported name with a documentation string is `ask`, which you wrote in Exercise 1.30.3.  It's part of your planner now, and a package that other packages use is exactly the kind that needs them, so adding the other five is the first job in this exercise's Your Own Planner section.

`manual` writes the reference manual for `recipes` in Markdown, as you learned in Exercise 1.24.16, one section for each exported name, with its lambda list and its documentation string, in alphabetical order.  It's built entirely from the image, so it's never out of date with your code, as long as your documentation strings aren't.

### Your Own Planner

Add a documentation string to every function and macro that your Datalog exports, and run `undocumented` on it again until the list is empty.  Then run `undocumented` and `manual` on your own planner's packages, and decide, name by name, which of the undocumented ones need a string.  Write a short `README.md` for your planner, as you did in Exercise 1.24.15, with what it does, how to load it, and a link to the manual.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-09-hash-shelves/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-11-shopping-list/">Next &raquo;</a><li>
</ul>
