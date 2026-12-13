<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Running Your Planner</li>
</ol>

## Exercise 1.21.19

# Running Your Planner

Your planner is finished.  Now prove it doesn't depend on the image you grew it in.  Quit the Lisp you've been running since Exercise 1.21.9, start a fresh one, and build everything the planner needs from scratch: the system from its files, and the pantry and the diet facts from the REPL.

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(defvar *pantry* (make-pantry 'rice 6 'eggs 8 'carrots 4 'tomatoes 2
                              'potatoes 3))


(load-diet-facts '((bill) (george) (molly dairy) (peggy)))


(defparameter *week*
  (plan-week (suitable-recipes) :budget 40
                                :at-least '((breakfast 2) (vegetable 4))))


(print-menu *week* 4)


(print-shopping-list (shopping-list *week* 4 *pantry*))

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

* (defvar *pantry* (make-pantry 'rice 6 'eggs 8 'carrots 4 'tomatoes 2
                                'potatoes 3))
*PANTRY*

* (load-diet-facts '((bill) (george) (molly dairy) (peggy)))
33

* (defparameter *week*
    (plan-week (suitable-recipes) :budget 40
                                  :at-least '((breakfast 2) (vegetable 4))))
*WEEK*

* (print-menu *week* 4)
Monday    tomato soup                     4.0 points
Tuesday   potato hash                     4.0 points
Wednesday fried rice                      5.0 points
Thursday  bacon and eggs                 12.0 points
Friday    cabbage rolls                   3.0 points
Saturday  lentil soup                     3.5 points
Sunday    bean stew                       4.7 points
                                         36.2 points in all
NIL

* (print-shopping-list (shopping-list *week* 4 *pantry*))
  1.00 pound of bacon
  2.00 cups of beans
  3.00 cups of cabbage
  1.33 cups of carrots
     6 eggs
  2.00 cups of lentils
  1.33 cups of potatoes
  4.33 cups of tomatoes
NIL
```

The system loads from its files in the order `meal-planner.asd` gives, so the cookbook is exactly what `cookbook.lisp` says, written in your own recipe language.  The pantry and the diet facts lived only in your old image, so you made them again: the same pantry, with the eight eggs you left it with, and the same household.  The menu and the shopping list are the same as in Exercise 1.21.16, so nothing your planner does depended on anything left over in the old image.  That's the test every program grown in a live image has to pass, sooner or later.

Your `defmealplan` definitions lived only in your old image too.  If you'd like to keep them, along with the pantry and the household, put them in a file of their own and load it after the system, or add them to the system as a component.  Either way, write down everything a fresh image needs, because anything you don't write down is gone the moment you quit.

Now share your planner, as you shared your game in Exercise 1.12.12: with the people you cook for, or in a repository on GitHub or a similar site, with a short README that says what it plans and how to load it.  If you post it, include `checks.lisp`, so anyone can see what it promises.

Look back at what you built.  The planner's interface was designed before its code, with packages, keywords, keyword parameters and closures.  It grew in a running image, which you looked inside, traced and fixed without stopping.  And it ended with languages of its own, for recipes and for meal plans, built from macros, with `loop`, Iterate and `format` doing the rest.  Almost every chapter of Part One is somewhere in the planner, and you used all of them together, the way you'll use them from now on.

Before you start Part Two, gather up the notes you made in each Challenge: the mistakes the checks caught, the bugs you fixed in the debugger, and the decisions you'd make differently next time.  Then take a break.  A week away is not too long.  Let it all settle, and when you come back, read your notes before you begin.  Part Two goes deeper into almost everything you used here, and you'll find you already know where most of it fits.

See you in Part Two!

### Your Own Planner

Quit your image, start a fresh one, and run your own planner from scratch.  Fix anything that only worked because of something left in your old image.  Then share it, and write down, for your notes, one thing about Common Lisp you didn't understand when you started Part One and do now.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-18-meal-plan-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-20-negation/">Next &raquo;</a><li>
</ul>
