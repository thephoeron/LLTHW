<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Term Project: Part One in Review</li>
</ol>

## Chapter 1.30 --- Term Project

# Part One in Review

> "Horses can manufacture more horses and that is one trick that tractors have never learned."
> <footer>Robert A. Heinlein, <em>Farmer in the Sky</em></footer>

<!-- To be verified by the author (2026-12-13): this epigraph's wording and its attribution to Farmer in the Sky have not been checked against the book. Quotepark places it in Chapter 18, "Pioneer Party" (p. 187, edition unknown). Example names come from the novel (the Lerner household: Bill, his father George, his stepmother Molly and his stepsister Peggy) along with its ration points; each is to be checked against the Heinlein Society concordance. The diets given to them in the examples are invented, not taken from the book. -->

You've reached the end of Part One.  You can write your own functions and macros, keep your data in lists, trees and arrays, ask your users for input and answer them with `format`, organize your code into packages and systems, loop in three different ways, and design small languages of your own.  In Chapter 1.15 you put the first half of that to work in your Midterm Project.  Now it's time to put all of it to work at once.

This chapter is your *Term Project*.  Like the Midterm, it builds one larger program over a chapter of exercises, mine alongside yours, and every exercise ends by asking you to take the same step in your own project.  But a Term Project adds something new: three *Challenges*.  Each Challenge is a stage of the project, made of several exercises, and each one works a skill that sets Common Lisp programming apart.  The first exercises in a Challenge guide you as closely as the Midterm did.  Its last exercise is a *capstone*: it tells you what your code has to do and gives you a list of checks it has to pass, and the rest is up to you.  That's the step between the guided projects of Parts One and Two and the projects of Part Three, where my example implementation is only a baseline for you to improve on.

The project is a recipe and meal planner.  It keeps a cookbook and a pantry, knows which recipes suit which members of a household, plans a week of meals within a budget of ration points, and prints the menu and the shopping list.  My planner feeds the Lerner household from this chapter's epigraph; yours should feed your own, with your own recipes, or plan something else entirely that has the same shape: items, rules about which items suit whom, and limits on how they can be combined.  Along the way, the planner gives you a first taste of the kind of reasoning that Part Three's Logic Programming, Planning and Artificial Intelligence chapters take much further, using nothing but what you already know.

The three Challenges are:

* **Challenge One: Designing the Interface.**  Packages, symbols and namespaces; lambda lists and closures.  Before you write much code, you decide what the parts of your program are called, which of them other parts can see, and how they're called.
* **Challenge Two: Growing a Live Image.**  You build the planner in a running Lisp that you never restart: loading and reloading code, looking inside your data, tracing your functions, and fixing bugs from the debugger, while your cookbook stays loaded.
* **Challenge Three: Code as Data.**  Macros and domain-specific languages, and the languages built into Common Lisp: `loop`, Iterate and `format`.  You finish by giving your planner a language of its own.

When your planner plans a week of meals for your household from a fresh Lisp image, you've finished Part One.

This chapter contains:

* [Term Projects and Challenges](/book/1-30-01-term-projects/)
* [Setting Up the Project](/book/1-30-02-setup/)

### Challenge One: Designing the Interface

* [Packages for the Planner](/book/1-30-03-packages/)
* [Ingredients as Symbols](/book/1-30-04-ingredients/)
* [Recipes and Keyword Arguments](/book/1-30-05-recipes/)
* [Scaling with Exact Arithmetic](/book/1-30-06-scaling/)
* [A Pantry Made of Closures](/book/1-30-07-pantry/)
* [Capstone: The Shopping List](/book/1-30-08-shopping-list/)

### Challenge Two: Growing a Live Image

* [Working in a Live Image](/book/1-30-09-live-image/)
* [Looking Inside Your Data](/book/1-30-10-looking-inside/)
* [Diet Rules in Datalog](/book/1-30-11-diet-rules/)
* [Generate and Test](/book/1-30-12-generate-and-test/)
* [Fixing Bugs Without Restarting](/book/1-30-13-fixing-bugs/)
* [Capstone: Growing the Planner](/book/1-30-14-growing-the-planner/)

### Challenge Three: Code as Data

* [A Language for Recipes](/book/1-30-15-recipe-language/)
* [The Menu and the Shopping List with FORMAT](/book/1-30-16-reports/)
* [LOOP and Iterate as Languages](/book/1-30-17-loop-and-iterate/)
* [Capstone: A Language for Meal Plans](/book/1-30-18-meal-plan-language/)

### Finishing the Project

* [Running Your Planner](/book/1-30-19-running/)
* Extra Credit: [Diet Rules with Negation](/book/1-30-20-negation/)
* Extra Credit: [Printing Your Cookbook as Code](/book/1-30-21-cookbook-as-code/)

<ul class="pager">
  <li class="previous"><a href="/book/1-29-20-implementing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-01-term-projects/">Next &raquo;</a><li>
</ul>
