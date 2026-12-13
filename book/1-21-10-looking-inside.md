<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Looking Inside Your Data</li>
</ol>

## Exercise 1.21.10

# Looking Inside Your Data

A live image is full of data you made yourself, and Lisp lets you look at any of it.  You met `describe` and `inspect` in Exercise 1.8.2, on a list of strings.  Now use them on the planner, in the same image as the last exercise.

### In the REPL

```lisp
(describe 'flour)


(describe *pantry*)


(documentation 'make-pantry 'function)


(documentation '*recipes* 'variable)


(documentation 'recipe-name 'function)


(inspect (find-recipe 'lentil-soup))
```

When `inspect` prompts you with `>`, type `5`, then `0`, then `u`, then `q`, as in the transcript.

### What You Should See

```lisp
* (describe 'flour)
KITCHEN::FLOUR
  [symbol]

Symbol-plist:
  POINTS -> 1
  UNIT -> :CUP
  CATEGORY -> GRAIN
  RECIPES::INGREDIENT -> T

* (describe *pantry*)
#<FUNCTION (LAMBDA..
  [compiled closure]


Lambda-list: (MESSAGE &OPTIONAL INGREDIENT (AMOUNT 0))
Derived type: (FUNCTION (T &OPTIONAL T T) (VALUES T &OPTIONAL))
Source file: /home/you/quicklisp/local-projects/meal-planner/pantry.lisp

* (documentation 'make-pantry 'function)
"Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :EMPTY-P, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed."

* (documentation '*recipes* 'variable)
"The cookbook: a list of recipes, the most recently added first."

* (documentation 'recipe-name 'function)
NIL

* (inspect (find-recipe 'lentil-soup))

The object is a proper list of length 8.
0. 0: :NAME
1. 1: LENTIL-SOUP
2. 2: :SERVES
3. 3: 4
4. 4: :INGREDIENTS
5. 5: ((LENTILS 2) (CARROTS 1) (TOMATOES 1))
6. 6: :TAGS
7. 7: (VEGETABLE)
> 5

The object is a proper list of length 3.
0. 0: (LENTILS 2)
1. 1: (CARROTS 1)
2. 2: (TOMATOES 1)
> 0

The object is a proper list of length 2.
0. 0: LENTILS
1. 1: 2
> u

The object is a proper list of length 3.
0. 0: (LENTILS 2)
1. 1: (CARROTS 1)
2. 2: (TOMATOES 1)
> q
```

`describe` on an ingredient shows its property list, laid out one property to a line, with the private indicator `RECIPES::INGREDIENT` among them.  You don't need `symbol-plist` or the readers from Exercise 1.21.4 to see what an ingredient is; you can just ask.

`describe` on the pantry shows a compiled closure, and SBCL abbreviates the function's name.  What matters is the rest: its lambda list, `(MESSAGE &OPTIONAL INGREDIENT (AMOUNT 0))`, which is how you call it, and the file its code came from.  What `describe` doesn't show is the shelves.  The closure's variables are private, even from `describe`, and the only way to see them is to ask the pantry with `:contents`.  Your Lisp may print a little more or less than mine here.  What `describe` prints is up to each implementation, and SBCL's output changes from version to version.

`documentation` reads back the documentation strings you've been writing since Exercise 1.21.4, as you learned in Exercise 1.11.1.  The string for `make-pantry` mentions `:EMPTY-P`, because it's the string from the file you reloaded in the last exercise.  It's the newest definition's documentation, not the one `*pantry*` was made from, which is one more reason to keep a documentation string up to date.  `*recipes*` has its documentation as a variable.  `recipe-name` has none, which is why `documentation` returns `NIL`: one-line readers whose names say what they do don't need it, but every exported function that does real work should have it.

`inspect` lets you walk into a recipe.  The recipe is a list of eight things, its keys and values in turn; `5` takes you into the ingredients, `0` into the first ingredient, `u` back up a level, and `q` out of the inspector.  Every other part of your planner's data can be explored the same way, without writing any code to print it.

### Your Own Planner

Write a documentation string for every function your planner exports that does more than read a field, and read each one back with `documentation`.  Then `describe` one of your items and one of your closures, and `inspect` your way down into the most deeply nested piece of data your planner has.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-09-live-image/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-11-diet-rules/">Next &raquo;</a><li>
</ul>
