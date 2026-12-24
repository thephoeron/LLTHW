<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Languages for Domains</li>
</ol>

## Exercise 2.1.8

# Languages for Domains


You've already built two frames of your own, without calling them that.  In Chapter 1.29 you built Datalog, a language for facts and rules, and in Chapter 1.30 you built a language for recipes.  Each of them is a *domain-specific language*, a DSL, and each is also a paradigm in the sense of this chapter: a choice of what can be said, made to fit a problem.  Datalog has no assignment and no loops, only facts, rules and questions.  The recipe language has nothing in it but recipes.

Every paradigm chapter in Part Two builds or uses a language like these, and they all follow one principle: a DSL should turn its domain into Lisp without compromising the domain or the language underneath.  The domain keeps its own notation and its own rules, as a recipe reads like a recipe.  The language underneath stays whole, so a DSL form is still an ordinary Lisp form that macroexpands, compiles, and mixes with any other code.  Load your planner from Chapter 1.30 and look at both sides of that.

### In the REPL

```lisp
(ql:quickload "meal-planner" :silent t)

(in-package :kitchen)

(macroexpand-1 '(defrecipe toast (:serves 2 :tags (breakfast))
                 (flour 1/2) (eggs 1)))

(macroexpand-1 '(?- (:avoids ?person ?category)))

(defun recipes-tagged (tag)
  "Return the names of the recipes in the cookbook with TAG."
  (loop for recipe in *recipes*
        when (member tag (recipe-tags recipe))
          collect (recipe-name recipe)))

(recipes-tagged 'breakfast)

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "meal-planner" :silent t)
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (macroexpand-1 '(defrecipe toast (:serves 2 :tags (breakfast))
                   (flour 1/2) (eggs 1)))
(ADD-RECIPE
 (MAKE-RECIPE 'TOAST :SERVES 2 :TAGS '(BREAKFAST) :INGREDIENTS
              '((FLOUR 1/2) (EGGS 1))))
T

* (macroexpand-1 '(?- (:avoids ?person ?category)))
(DATALOG::QUERY '(:AVOIDS ?PERSON ?CATEGORY)
                (DATALOG::STRATIFIED-EVAL (REVERSE DATALOG::*RULES*)
                                          DATALOG::*FACTS*))
T

* (defun recipes-tagged (tag)
    "Return the names of the recipes in the cookbook with TAG."
    (loop for recipe in *recipes*
          when (member tag (recipe-tags recipe))
            collect (recipe-name recipe)))
RECIPES-TAGGED

* (recipes-tagged 'breakfast)
(POTATO-HASH BACON-AND-EGGS PORRIDGE PANCAKES)

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`defrecipe` expands into a call to `add-recipe`, and `?-` into a call to `query` on the result of evaluating the rules.  The notation is the domain's, and the expansion is ordinary Lisp that you could have written by hand.  That's the first half of the principle: the domain is written in its own terms, and nothing about the domain was given up to fit it into Lisp.  The second half is the function after it.  `recipes-tagged` is plain Lisp, with `loop`, working on the data that `defrecipe` made, without any special interface between the two.  The DSL didn't wall the domain off from the rest of the language.

Other languages have taken this idea further in a different direction.  Racket calls it *Language-Oriented Programming*: every module starts with a line like `#lang datalog` that names the language it's written in, and that language can have its own reader, its own syntax and its own rules, checked before any of the module runs.  Each language is a separate world, and modules in different languages meet only at their interfaces.

Common Lisp works the other way.  Its frames live together in one image, in packages, macros and metaclasses, and a single function can use several of them at once, as `recipes-tagged` did.  You lose some of the separation that `#lang` gives you, which is Van Roy's complaint from Exercise 2.1.4, and you gain the ability to change and combine frames while the program runs.  Part Two is about using that well.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-07-metaclass-frame/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-09-imperative/">Next &raquo;</a><li>
</ul>
