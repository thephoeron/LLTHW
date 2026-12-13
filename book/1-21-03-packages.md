<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Packages for the Planner</li>
</ol>

## Exercise 1.21.3

# Packages for the Planner

This is the first exercise of Challenge One, Designing the Interface.  Before you write the planner, you decide what its parts are called and which of those names each part can see.  In Common Lisp, that's what packages are for: as you learned in Exercises 1.13.6--1.13.10, a package is a namespace for symbols, and the symbols it exports are its interface to the rest of the program.

The planner has three packages.  `recipes` holds the ingredients, the recipes and the pantry.  `menus` holds the rules about who can eat what, the planner itself, and the reports it prints.  `kitchen` is where the data lives and where you'll work at the REPL.  Save this in a file called `packages.lisp`, in your `meal-planner` folder.

### In the File

```lisp
;;;; packages.lisp -- the meal planner's packages and their interfaces

(defpackage :recipes
  (:use :cl)
  (:export #:define-ingredient #:ingredient-p #:category #:unit #:points
           #:make-recipe #:recipe-name #:recipe-serves
           #:recipe-ingredients #:recipe-tags
           #:*recipes* #:add-recipe #:find-recipe #:defrecipe
           #:scale-recipe #:recipe-points
           #:make-pantry))

(defpackage :menus
  (:use :cl :recipes :datalog)
  (:import-from :iterate #:iter #:for #:in #:sum #:always)
  (:export #:shopping-list
           #:load-diet-facts #:suitable-recipes
           #:plan-week #:plan-points
           #:print-menu #:print-shopping-list))

(defpackage :kitchen
  (:use :cl :recipes :menus :datalog))
```

Each `:export` list is the package's interface: every name another package may use.  Most of those functions don't exist yet, and that's the point.  You're deciding what the planner's parts are called, and how they fit together, before writing them.  You'll change these lists as you go, but every change should be a decision, not an accident.

`menus` uses `recipes` and `datalog`, since the planner works with recipes and asks Datalog questions.  It doesn't use Iterate.  Iterate exports dozens of symbols, and using the whole package would bring every one of them into `menus`; `:import-from` brings in only the five the planner needs, as you learned in Exercise 1.13.10.  `kitchen` uses all three of the planner's packages, so that everything you need at the REPL is there without a prefix.

The planner needs one more thing from your Datalog: a way to ask a question from code.  `?-` is a macro, built for typing at the REPL, and it quotes its pattern, so a function can't pass it a pattern it has built.  Add an `ask` function to the end of `datalog.lisp`, and change the `defpackage` form at the top of the file to export it, along with `add-fact`, which the planner will use to add facts it has built.

### In the File

```lisp
(defpackage :datalog
  (:use :cl)
  (:export #:deffact #:defrule #:?- #:clear-database
           #:add-fact #:ask))
```

```lisp
(defun ask (pattern)
  "Return a list of bindings, one for each fact that answers PATTERN."
  (query pattern (naive-eval (reverse *rules*) *facts*)))
```

Finally, add `packages` to the components in `meal-planner.asd`, after `datalog`, since it uses the `datalog` package.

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
               (:file "packages")))
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(package-use-list :kitchen)


(find-symbol "ITER" :menus)


(find-symbol "COLLECT" :menus)


(find-symbol "ASK" :kitchen)


(fboundp 'make-pantry)


(let ((list '(rice beans)))
  (list (first list) (length list)))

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
[package kitchen]
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (package-use-list :kitchen)
(#<PACKAGE "COMMON-LISP"> #<PACKAGE "RECIPES"> #<PACKAGE "MENUS">
 #<PACKAGE "DATALOG">)

* (find-symbol "ITER" :menus)
ITERATE:ITER
:INTERNAL

* (find-symbol "COLLECT" :menus)
NIL
NIL

* (find-symbol "ASK" :kitchen)
ASK
:INHERITED

* (fboundp 'make-pantry)
NIL

* (let ((list '(rice beans)))
    (list (first list) (length list)))
(RICE 2)
```

`kitchen` uses four packages, and `find-symbol` shows what that means.  `iter` is present in `menus` because it was imported; `collect` isn't, because it wasn't, even though it's one of Iterate's clause words.  `ask` is inherited in `kitchen` from `datalog`, so you can call it without a prefix.

`(fboundp 'make-pantry)` returns `NIL`.  The symbol `make-pantry` exists, exported from `recipes` and inherited by `kitchen`, but nothing has defined a function on it yet.  An interface can name things before they exist.

The last form is a reminder of why Common Lisp is a Lisp-2, from Exercise 1.8.4.  A variable called `list` doesn't stop you calling the function `list`, because variables and functions live in separate namespaces.  You'll see plenty of variables called `count`, `list` and `last` in Lisp code, and now you know why that's safe.

### Your Own Planner

Write `packages.lisp` for your own planner.  Decide what its three or four parts are, give each its own package, and list the functions you expect each to export, even though you haven't written them yet.  Add `ask` to your `datalog.lisp`, export it with `add-fact`, and load your system.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-02-setup/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-04-ingredients/">Next &raquo;</a><li>
</ul>
