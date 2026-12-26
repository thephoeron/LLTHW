<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Recipes from Plain Text</li>
</ol>

## Exercise 1.30.21

# Recipes from Plain Text

`defrecipe` lets you write a recipe as code that reads like a cookbook.  But most recipes aren't written as code at all.  They're written for people, on cards and in books and in letters from Earth, as a title and a list of lines like `1 1/2 cups milk`.  A program that reads that text and turns it into a `defrecipe` form takes code as data one step further: text becomes a form, and the form becomes a recipe.  Reading the text is a job for the regular expressions of Chapter 1.21.

Save this in a file called `text.lisp`.  It reads a title line, such as `Tomato Soup (serves 4): vegetable`, and then one ingredient on each line after it.  A unit on an ingredient line is optional, but when there is one, it has to be the ingredient's own unit, so that "2 pounds flour" is caught rather than read as 2 cups.

### In the File

```lisp
;;;; text.lisp -- recipes from plain text

(in-package :recipes)

(defun symbol-for (words)
  "The symbol in the current package for WORDS: \"lentil soup\" becomes
LENTIL-SOUP."
  (intern (string-upcase (substitute #\- #\Space words))))

(defun unit-keyword (word)
  "The keyword for a unit written as WORD: \"cups\" becomes :CUP."
  (intern (string-upcase (string-right-trim "s" word)) :keyword))

(defun read-amount (text)
  "The number written in TEXT, such as \"2\", \"1/2\" or \"1 1/2\"."
  (ppcre:register-groups-bind ((#'parse-integer whole top bottom))
      ("^(?:(\\d+) )?(?:(\\d+)/)?(\\d+)$" text)
    (if top
        (+ (or whole 0) (/ top bottom))
        bottom)))

(defun read-ingredient-line (line)
  "Turn LINE, such as \"1 1/2 cups milk\", into a list of an ingredient
and an amount.  A unit is optional, but has to be the ingredient's own."
  (or (ppcre:register-groups-bind (amount unit words)
          ("^([\\d /]+?) (?:(cups?|pounds?) )?([a-z ]+)$" line)
        (let ((ingredient (symbol-for words)))
          (when (and unit (not (eq (unit ingredient) (unit-keyword unit))))
            (error "~S isn't measured in ~A." ingredient unit))
          (list ingredient (read-amount amount))))
      (error "Can't read the ingredient line ~S." line)))

(defun read-recipe (text)
  "Turn TEXT, a recipe written out for people, into a DEFRECIPE form.  Its
first line is the name, the number it serves and any tags, as in
\"Tomato Soup (serves 4): vegetable\", and each line after that is an
ingredient."
  (destructuring-bind (title &rest lines)
      (remove "" (ppcre:split "\\n" text) :test #'string=)
    (or (ppcre:register-groups-bind (name serves tags)
            ("^([A-Za-z ]+) \\(serves (\\d+)\\)(?:: ([a-z, ]+))?$" title)
          `(defrecipe ,(symbol-for name)
               (:serves ,(parse-integer serves)
                :tags ,(mapcar #'symbol-for (ppcre:split ", " (or tags ""))))
             ,@(mapcar #'read-ingredient-line lines)))
        (error "Can't read the title line ~S." title))))
```

`read-recipe` is part of the interface, so add it to the export list of `recipes` in `packages.lisp`, at the end.

### In the File

```lisp
(defpackage :recipes
  (:use :cl)
  (:export #:define-ingredient #:ingredient-p #:category #:unit #:points
           #:make-recipe #:recipe-name #:recipe-serves
           #:recipe-ingredients #:recipe-tags
           #:*recipes* #:add-recipe #:find-recipe #:defrecipe
           #:scale-recipe #:recipe-points #:whole-servings
           #:make-pantry #:cook
           #:pantry-error #:pantry-error-ingredient
           #:not-stocked #:not-enough
           #:use-what-there-is #:do-without
           #:read-recipe))
```

Then add CL-PPCRE to the systems the planner depends on, and `text` to its components, after `recipes`.

### In the File

```lisp
(asdf:defsystem "meal-planner"
  :description "A recipe and meal planner: the Term Project of Part One."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("iterate" "cl-ppcre")
  :serial t
  :components ((:file "datalog")
               (:file "packages")
               (:file "ingredients")
               (:file "recipes")
               (:file "text")
               (:file "pantry")
               (:file "shopping")
               (:file "rules")
               (:file "planner")
               (:file "larder")
               (:file "cookbook"))
  :in-order-to ((asdf:test-op (asdf:test-op "meal-planner/tests"))))

(asdf:defsystem "meal-planner/tests"
  :description "Tests for the meal planner."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("meal-planner" "fiveam")
  :components ((:file "tests"))
  :perform (asdf:test-op (operation system)
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :planner
                                                          :meal-planner/tests))
               (error "The tests for the meal planner failed."))))
```

Save the files, and reload the system in your image.

### In the REPL

```lisp
(ql:quickload "meal-planner")

(recipes::read-amount "1 1/2")

(defparameter *card* "Cheese Toast (serves 2): breakfast
2 cups flour
1/2 cup cheese
2 eggs")

(read-recipe *card*)

(eval (read-recipe *card*))

(recipe-points (find-recipe 'cheese-toast))

(recipe-name (find 'cheese-toast (suitable-recipes) :key #'recipe-name))

(load-diet-facts '((bill) (george) (molly dairy) (peggy)))

(read-recipe "Flour Stew (serves 4)
2 pounds flour")

(read-recipe "Mystery Stew (serves 4)
a handful of beans")

(mapcar #'recipe-name (suitable-recipes))
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
..................................................
[package datalog].................................
[package recipes].................................
[package menus]...................................
[package kitchen]...
("meal-planner")

* (recipes::read-amount "1 1/2")
3/2

* (defparameter *card* "Cheese Toast (serves 2): breakfast
2 cups flour
1/2 cup cheese
2 eggs")
*CARD*

* (read-recipe *card*)
(DEFRECIPE CHEESE-TOAST
    (:SERVES 2 :TAGS (BREAKFAST))
  (FLOUR 2)
  (CHEESE 1/2)
  (EGGS 2))

* (eval (read-recipe *card*))
CHEESE-TOAST

* (recipe-points (find-recipe 'cheese-toast))
5

* (recipe-name (find 'cheese-toast (suitable-recipes) :key #'recipe-name))
CHEESE-TOAST

* (load-diet-facts '((bill) (george) (molly dairy) (peggy)))
36

* (read-recipe "Flour Stew (serves 4)
2 pounds flour")
;; Error (SIMPLE-ERROR): FLOUR isn't measured in pounds.

* (read-recipe "Mystery Stew (serves 4)
a handful of beans")
;; Error (SIMPLE-ERROR): Can't read the ingredient line "a handful of beans".

* (mapcar #'recipe-name (suitable-recipes))
(TOMATO-SOUP POTATO-HASH FRIED-RICE BACON-AND-EGGS CHICKEN-AND-RICE
 CABBAGE-ROLLS LENTIL-SOUP BEAN-STEW)
```

`read-amount` matches a whole number, a fraction, or both, with optional groups, and `register-groups-bind` calls `parse-integer` on each group that matched, as in Exercise 1.21.6, so `1 1/2` comes back as the ratio 3/2.  `read-ingredient-line` does the same for a whole line, and turns the ingredient's words into a symbol in the current package, which is `kitchen`, the same package the cookbook's ingredients live in.

`read-recipe` returns a `defrecipe` form, built with backquote, the same as one you'd type, and SBCL prints it laid out like one.  It's just a list, so nothing has happened yet.  `eval` turns it into a recipe: the macro expands, checks every ingredient, and adds the recipe to the cookbook, which is why the next form can find it.  Reading text into code and then evaluating it is the whole idea of this Challenge in two steps.

The two mistakes are caught for different reasons.  Flour is measured in cups, so `2 pounds flour` reads fine but fails the check on its unit.  `a handful of beans` doesn't match the pattern for an ingredient line at all, so `read-ingredient-line` says which line it couldn't read, which is the most useful thing an error about text can tell you.

Cheese toast has cheese in it, but at first `suitable-recipes` lets it through, because the diet facts were made from the cookbook as it was when you loaded them in Exercise 1.30.14, and Datalog has never heard of cheese toast.  Reloading the facts fixes that, and the suitable recipes are the same eight as before.  The rules don't need to know where a recipe came from, but they do need to be told that it exists.

### Your Own Planner

Choose a plain-text form for your own items, the way you'd write them by hand, and write a reader for it with CL-PPCRE that returns your own definition form.  Make the reader's errors say which line it couldn't read, and check that one item read from text works everywhere an item from your code file does.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-20-recipe-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-22-reports/">Next &raquo;</a><li>
</ul>
