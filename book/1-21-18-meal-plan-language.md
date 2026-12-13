<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Capstone: A Language for Meal Plans</li>
</ol>

## Exercise 1.21.18

# Capstone: A Language for Meal Plans

This is the capstone of Challenge Three, and the last capstone of the chapter.  You have a language for recipes.  Now give the planner a language for meal plans.

The goal is a macro called `defmealplan`.  A meal plan describes a household and its week: the people, with the categories each of them avoids; the number of days; the number of servings; the budget in ration points; the least number of recipes with each tag; and the pantry to shop from.  `defmealplan` defines a function, with the name you give it, that takes no arguments, and when you call it:

* loads the diet facts for the household;
* plans the week from the suitable recipes, with the plan's rules;
* if there's a plan, prints the menu with `print-menu`, a blank line, and the shopping list with `print-shopping-list`, and returns the names of the plan's recipes;
* and if there isn't, prints `No plan for` and the plan's name, in lowercase, followed by `passes every test.`, and returns `NIL`.

The notation is up to you.  So is where the macro lives, and whether it uses keyword parameters, a list of clauses like Exercise 1.20.20's `defrota`, or something of your own.  The methods of Exercises 1.20.16--1.20.20 are your guide: write down how you'd *like* a meal plan to look before you write the macro, keep the macro small, and let it call functions you already have.  Think about which parts of the plan are data, to be quoted, and which are code, to be evaluated when the function runs, like the pantry, which could be any expression.

Use your notation to define two plans.  `lerner-week` is for Bill, George, Molly, who avoids dairy, and Peggy, for seven days at four servings, with a budget of 40 points, at least two breakfasts and four vegetable dishes, shopping from `*pantry*`.  `ration-week` is the same, with a budget of 35.  Then add these checks to the end of `checks.lisp`.

### In the File

```lisp
(defparameter *mealplan-checks*
  '(((lerner-week)
     . (tomato-soup potato-hash fried-rice bacon-and-eggs cabbage-rolls
        lentil-soup bean-stew))
    ((ration-week)
     . nil)))
```

### In the REPL

Evaluate your two `defmealplan` forms in your image first, or put them in a file and load it.  Then:

```lisp
(load (merge-pathnames "checks.lisp"
                       (asdf:component-pathname
                        (asdf:find-system "meal-planner"))))


(run-checks *mealplan-checks*)


(lerner-week)


(ration-week)

```

### What You Should See

```lisp
* (load (merge-pathnames "checks.lisp"
                         (asdf:component-pathname
                          (asdf:find-system "meal-planner"))))
T

* (run-checks *mealplan-checks*)
Monday    tomato soup                     4.0 points
Tuesday   potato hash                     4.0 points
Wednesday fried rice                      5.0 points
Thursday  bacon and eggs                 12.0 points
Friday    cabbage rolls                   3.0 points
Saturday  lentil soup                     3.5 points
Sunday    bean stew                       4.7 points
                                         36.2 points in all

  1.00 pound of bacon
  2.00 cups of beans
  3.00 cups of cabbage
  1.33 cups of carrots
     6 eggs
  2.00 cups of lentils
  1.33 cups of potatoes
  4.33 cups of tomatoes
No plan for ration-week passes every test.
NIL

* (lerner-week)
Monday    tomato soup                     4.0 points
Tuesday   potato hash                     4.0 points
Wednesday fried rice                      5.0 points
Thursday  bacon and eggs                 12.0 points
Friday    cabbage rolls                   3.0 points
Saturday  lentil soup                     3.5 points
Sunday    bean stew                       4.7 points
                                         36.2 points in all

  1.00 pound of bacon
  2.00 cups of beans
  3.00 cups of cabbage
  1.33 cups of carrots
     6 eggs
  2.00 cups of lentils
  1.33 cups of potatoes
  4.33 cups of tomatoes
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS CABBAGE-ROLLS LENTIL-SOUP
 BEAN-STEW)

* (ration-week)
No plan for ration-week passes every test.
NIL
```

`run-checks` prints each plan's output as it runs the checks, then returns `NIL`.  Calling the two functions yourself shows the same output, and the values the checks compared.  This is the same week you planned by hand in Exercise 1.21.16, and the same shopping list, so your language means exactly what the functions under it do.  `ration-week` can't be met, and says so in the plan's own terms.

If your expansion is wrong, read it with `macroexpand-1` before you change anything, as you did with `defrecipe` and `defrule`.  The most common problem is quoting: the people and the minimums need to be quoted in the expansion, so they reach `load-diet-facts` and `plan-week` as data, and the pantry needs to be left unquoted, so it's evaluated when the plan runs.  A pantry quoted by mistake reaches `shopping-list` as the symbol `*PANTRY*`, and `funcall` will look for a function by that name and tell you there isn't one.

### Your Own Planner

Design a language for your own planner's whole job, from your data to its reports, the same way: write the notation you'd like first, then the macro, then at least two definitions in it, one that works and one that can't, and checks for both.  When `run-checks` returns `NIL`, Challenge Three is done.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-17-loop-and-iterate/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-19-running/">Next &raquo;</a><li>
</ul>
