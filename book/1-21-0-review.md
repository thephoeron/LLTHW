<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-13):</strong> Chapter 1.21 has been written as one file per exercise, starting at <code>1-21-00-review.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Term Project: Part One in Review</li>
</ol>

## Chapter 1.21 --- Term Project

# Part One in Review

> "Horses can manufacture more horses and that is one trick that tractors have never learned."
> <footer>Robert A. Heinlein, <em>Farmer in the Sky</em></footer>

<!-- To be verified by the author (2026-12-13): this epigraph's wording and its attribution to Farmer in the Sky have not been checked against the book. Quotepark places it in Chapter 18, "Pioneer Party" (p. 187, edition unknown). Example names come from the novel (the Lerner household: Bill, his father George, his stepmother Molly and his stepsister Peggy) along with its ration points; each is checked against the Heinlein Society concordance when the chapter is drafted. The diets given to them in the examples are invented, not taken from the book. -->

<!-- Outline revised on 2026-12-13. This chapter is Part One's Term Project (decided by the Phoeron; STYLE.md §2 and §3): a required project chapter in the Midterm's format, reviewing all of Part One in a single project, a recipe and meal planner, extended with three Challenges. Rules for this chapter: regular exercises use only the material of Part One's regular chapters and the Midterm, so nothing from Chapters 1.14 or 1.16 or from any Extra Credit exercise; recipes, pantries and plans are built from lists, association lists, property lists and closures, since hash tables are taught in Chapter 2.5 and structures and classes in Part Two; the Datalog code is the reader's own datalog.lisp from the regular Exercises 1.20.5-1.20.12, with two additions to its interface in Exercise 1.21.3; the planner works by generate-and-test only, and points forward to Chapters 3.16, 3.18 and 3.19 rather than teaching search or planning; each Challenge's capstone states the goal and a list of checks in the style of run-checks from Exercise 1.20.20, and leaves the design and the code to the reader. A prototype of the project was run on SBCL 2.6.11 with iterate from Quicklisp while revising the outline. -->

You've reached the end of Part One.  You can write your own functions and macros, keep your data in lists, trees and arrays, ask your users for input and answer them with `format`, organize your code into packages and systems, loop in three different ways, and design small languages of your own.  In Chapter 1.12 you put the first half of that to work in your Midterm Project.  Now it's time to put all of it to work at once.

This chapter is your *Term Project*.  Like the Midterm, it builds one larger program over a chapter of exercises, mine alongside yours, and every exercise ends by asking you to take the same step in your own project.  But a Term Project adds something new: three *Challenges*.  Each Challenge is a stage of the project, made of several exercises, and each one works a skill that sets Common Lisp programming apart.  The first exercises in a Challenge guide you as closely as the Midterm did.  Its last exercise is a *capstone*: it tells you what your code has to do and gives you a list of checks it has to pass, and the rest is up to you.  That's the step between the guided projects of Parts One and Two and the projects of Part Three, where my example implementation is only a baseline for you to improve on.

The project is a recipe and meal planner.  It keeps a cookbook and a pantry, knows which recipes suit which members of a household, plans a week of meals within a budget of ration points, and prints the menu and the shopping list.  My planner feeds the Lerner household from this chapter's epigraph; yours should feed your own, with your own recipes, or plan something else entirely that has the same shape: items, rules about which items suit whom, and limits on how they can be combined.  Along the way, the planner gives you a first taste of the kind of reasoning that Part Three's Logic Programming, Planning and Artificial Intelligence chapters take much further, using nothing but what you already know.

The three Challenges are:

* **Challenge One: Designing the Interface.**  Packages, symbols and namespaces; lambda lists and closures.  Before you write much code, you decide what the parts of your program are called, which of them other parts can see, and how they're called.
* **Challenge Two: Growing a Live Image.**  You build the planner in a running Lisp that you never restart: loading and reloading code, looking inside your data, tracing your functions, and fixing bugs from the debugger, while your cookbook stays loaded.
* **Challenge Three: Code as Data.**  Macros and domain-specific languages, and the languages built into Common Lisp: `loop`, Iterate and `format`.  You finish by giving your planner a language of its own.

When you've finished your planner, and it plans a week of meals for your household from a fresh Lisp image, you've finished Part One.

This chapter will contain exercises on:

* Term Projects and Challenges
* Setting Up the Project
* Challenge One: Designing the Interface
    * Packages for the Planner
    * Ingredients as Symbols
    * Recipes and Keyword Arguments
    * Scaling with Exact Arithmetic
    * A Pantry Made of Closures
    * Capstone: The Shopping List
* Challenge Two: Growing a Live Image
    * Working in a Live Image
    * Looking Inside Your Data
    * Diet Rules in Datalog
    * Generate and Test
    * Fixing Bugs Without Restarting
    * Capstone: Growing the Planner
* Challenge Three: Code as Data
    * A Language for Recipes
    * The Menu and the Shopping List with FORMAT
    * LOOP and Iterate as Languages
    * Capstone: A Language for Meal Plans
* Running Your Planner

Extra Credit exercises on:

* Diet Rules with Negation
* Printing Your Cookbook as Code

## Exercise 1.21.1

**Term Projects and Challenges**

What a Term Project is, and how it differs from the Midterm Project of Chapter 1.12: one project that reviews the whole of Part One, three Challenges, and guidance that tapers off within each Challenge to a capstone; how to work a capstone, from its goal and its list of checks, with a checker like `run-checks` from Exercise 1.20.20; what the meal planner will do when it's finished, shown as a short session at the REPL; choosing your own project, either your own household and recipes or another planning problem of the same shape.  A background exercise, with no Your Own Planner section.

## Exercise 1.21.2

**Setting Up the Project**

A new ASDF system in `~/quicklisp/local-projects/meal-planner/`, pointing back to Exercises 1.13.12--1.13.17: the `.asd` file, `:depends-on` for Iterate from Quicklisp, and `:serial t` with one component per file, starting with a copy of your `datalog.lisp` from Chapter 1.20; loading it with `ql:quickload`; why the order of the components will matter, which Exercise 1.21.15 makes plain.

## Exercise 1.21.3

**Packages for the Planner**

The first exercise of Challenge One.  Three packages: `recipes` for ingredients, recipes and the pantry; `menus` for the rules, the planner and the reports; and `kitchen`, where the data lives and where you work; the exported symbols as the planner's interface, pointing back to Exercises 1.13.6--1.13.10; `:use` for whole packages and `:import-from` for only the Iterate symbols you need, pointing back to Chapter 1.18; changing your own language's interface, by exporting `add-fact` from `datalog` and adding an `ask` function that runs a query from code rather than from the REPL; why a Lisp-2 lets you name a variable `list` or `count` without losing the function.

## Exercise 1.21.4

**Ingredients as Symbols**

Each ingredient as a symbol, with its category, its unit and its cost in ration points on the symbol's property list, using `get` and `setf`, pointing back to Exercise 1.5.4; `define-ingredient` and `ingredient-p`; why units are keywords: a counterexample in which the symbol `cup` typed in two packages names two different symbols, pointing back to Exercise 1.13.5.

## Exercise 1.21.5

**Recipes and Keyword Arguments**

A recipe as a property list of its name, the number of people it serves, its ingredients and its tags; `make-recipe` with keyword parameters and their defaults, pointing back to Exercises 1.9.9 and 1.9.11, and an error for an ingredient it doesn't know; accessor functions as the interface, so the rest of the program never calls `getf` on a recipe; a cookbook in a global variable, with `add-recipe` and `find-recipe` using the `:key` argument.

## Exercise 1.21.6

**Scaling with Exact Arithmetic**

`scale-recipe`, which scales every ingredient to a new number of servings, and `recipe-points`, whose optional `servings` parameter defaults to the recipe's own; rationals, pointing back to Chapter 1.6, so that a third of a cup stays exactly a third however often it's scaled, and floats only when the amounts are printed; destructuring each ingredient in a `loop`, pointing back to Chapter 1.17.

## Exercise 1.21.7

**A Pantry Made of Closures**

`make-pantry`, which takes its starting stock as a `&rest` list of ingredients and amounts and returns a closure over an association list, pointing back to Chapter 1.10; asking the pantry what it has, stocking it and taking from it, with the message dispatched by `ecase` and an `&optional` ingredient and amount; errors for taking what isn't there; why each pantry's shelves are private to it.

## Exercise 1.21.8

**Capstone: The Shopping List**

The capstone of Challenge One.  The goal: a `shopping-list` function that takes a list of recipes, the number of servings and a pantry, and returns what you need to buy, each ingredient once, with its amounts added up across the recipes and what's in the pantry taken off, sorted by name.  Only the checks are given: the result for my example plan and pantry, an empty list when the pantry has everything, and exact amounts after scaling.  The lambda list and the design are up to you.

## Exercise 1.21.9

**Working in a Live Image**

The first exercise of Challenge Two.  Loading the system once and keeping that Lisp running for the rest of the chapter; reloading one changed definition from your editor or with `load`, or the whole system with `ql:quickload`, pointing back to Exercises 1.1.8 and 1.1.9; why reloading doesn't empty your cookbook, because `defvar` doesn't assign a variable that already has a value while `defparameter` does, pointing back to Exercises 1.8.5 and 1.8.6; a counterexample: redefining `make-pantry` doesn't change the pantries you've already made, because each is a closure over the old code.

## Exercise 1.21.10

**Looking Inside Your Data**

`describe` and `inspect`, pointing back to Exercise 1.8.2: an ingredient symbol and its property list, a recipe, and a pantry closure; documentation strings on the planner's exported functions, and reading them back with `documentation`, pointing back to Exercise 1.11.1.

## Exercise 1.21.11

**Diet Rules in Datalog**

`load-diet-facts`, which turns the cookbook and each person's diet into Datalog facts with `add-fact`: which recipes contain which ingredients, which category each ingredient is in, and which categories each person avoids; a rule for unsuitable recipes; `suitable-recipes`, which uses `ask` and removes the unsuitable recipes in Lisp, because the Datalog of Chapter 1.20's regular exercises has no negation; Molly, who avoids dairy, as the example.  Lisp code writing facts in another language, a first taste of Challenge Three.

## Exercise 1.21.12

**Generate and Test**

Planning a week by generating candidate plans and testing each one: `make-combinations`, a closure that returns the next combination of recipes each time it's called, pointing back to Chapter 1.10; `plan-week`, with keyword parameters for the number of days, the servings, a budget of ration points and the least number of recipes with a given tag, which returns the first plan that passes every test and how many plans it tried; a counterexample in which the budget is too small and every plan fails; why generate-and-test stops scaling as the cookbook grows, pointing forward to Chapter 3.16, State-Space Search, and Chapter 3.19, Planning.

## Exercise 1.21.13

**Fixing Bugs Without Restarting**

A planted bug in the planner's tests; watching the planner work with `trace`, pointing back to Exercise 1.11.5; landing in the debugger, fixing the definition in the running image, and choosing a restart to carry on, pointing back to Exercises 1.3.3 and 1.3.4; why your cookbook, your pantry and your Datalog facts are all still there when you've finished.

## Exercise 1.21.14

**Capstone: Growing the Planner**

The capstone of Challenge Two.  The goal: two new tests for `plan-week`, added to the running image without restarting it: no tag may be served on two days running, and a plan should prefer the recipes that the pantry can already cover.  Only the checks are given, including one that fails if the image was restarted, using a `defvar` set when the system was first loaded.

## Exercise 1.21.15

**A Language for Recipes**

The first exercise of Challenge Three.  `defrecipe`, a macro that turns a recipe written in its own notation into a call to `add-recipe`, and checks its ingredients while it expands, as `defrule` checked its rules in Exercise 1.20.12; reading the expansion with `macroexpand-1`, pointing back to Exercise 1.11.14; a counterexample in which the ingredients and the recipes share one file and every recipe fails to compile, because the ingredients aren't defined until the file is loaded; moving the ingredients to a file of their own that comes first in the system, pointing back to Exercise 1.13.16.

## Exercise 1.21.16

**The Menu and the Shopping List with FORMAT**

`print-menu` and `print-shopping-list` as small programs in `format`'s language, pointing back to Chapter 1.19: iterating over sublists with `~:{`, columns with `~T`, case conversion with `~(`, plurals with `~P`, and the empty list handled with `~:[`; a counterexample in which `~:P` backs up to the wrong argument and prints the wrong plural.

## Exercise 1.21.17

**LOOP and Iterate as Languages**

The planner's loops reread as sentences in two languages: destructuring, `sum`, `always` and `finally` in `loop`, pointing back to Chapter 1.17, and the same loops in Iterate, pointing back to Chapter 1.18; which reads better for which loop, and why the planner keeps both.

## Exercise 1.21.18

**Capstone: A Language for Meal Plans**

The capstone of Challenge Three.  The goal: `defmealplan`, a macro that describes a household and its week (the people and their diets, the number of days and servings, the budget and the minimums for each tag) and defines a function that loads the diet rules, plans the week and prints the menu and the shopping list.  Only the checks are given, including the planner's result for the Lerner household and a plan whose budget can't be met.  The notation and the expansion are up to you; the methods of Exercises 1.20.16--1.20.20 are your guide.

## Exercise 1.21.19

**Running Your Planner**

A fresh Lisp image: loading the finished system with `ql:quickload`, and planning a week for the Lerner household from start to finish; sharing your own planner, as you shared your game in Exercise 1.12.12; looking back over Part One, keeping the notes you made in each Challenge, and taking a break before you start Part Two.

## Extra Credit Exercise 1.21.20

**Diet Rules with Negation**

For readers who did Extra Credit Exercises 1.20.14 and 1.20.15: moving `suitable-recipes` into Datalog itself, with a rule that uses negation, and checking that the program is stratified; comparing the answer with the Lisp version from Exercise 1.21.11.

## Extra Credit Exercise 1.21.21

**Printing Your Cookbook as Code**

For readers who did Extra Credit Exercise 1.19.28: printing each recipe back out as the `defrecipe` form that defines it, with the pretty printer, so that a cookbook you've built at the REPL can be saved as a file and loaded again; code as data, in both directions.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-20-implementing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-0-0-overview/">Next &raquo;</a><li>
</ul>
