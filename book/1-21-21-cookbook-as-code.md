<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-review/">Part One in Review</a></li>
  <li class="active">Printing Your Cookbook as Code</li>
</ol>

## Extra Credit Exercise 1.21.21

# Printing Your Cookbook as Code

This exercise builds on Extra Credit Exercise 1.19.28, so you need its logical blocks, conditional newlines and indentation.  If you skipped it, skip this one too.

In Exercise 1.21.15 you turned a recipe written as code into data.  Now go the other way: turn the data back into code.  If you add a recipe at the REPL, it exists only in your image; if the planner can print every recipe as the `defrecipe` form that would define it, you can save your whole cookbook as a file and load it again.  Save this in a file called `saving.lisp`, and add it to the end of the components in `meal-planner.asd`.

### In the File

```lisp
;;;; saving.lisp -- printing the cookbook as code

(in-package :kitchen)

(defun print-recipe-form (recipe &optional (stream t))
  "Print RECIPE as the DEFRECIPE form that defines it."
  (let ((*print-pretty* t)
        (*print-right-margin* 60))
    (format stream "~&~(~:<~S ~S ~S~1I~:@_~{~S~^ ~:_~}~:>~)~%~%"
            (list 'defrecipe
                  (recipe-name recipe)
                  (list :serves (recipe-serves recipe)
                        :tags (recipe-tags recipe))
                  (recipe-ingredients recipe)))))

(defun save-cookbook (path)
  "Write every recipe in the cookbook to the file PATH, as code."
  (with-open-file (out path :direction :output :if-exists :supersede)
    (format out ";;;; ~A -- saved by SAVE-COOKBOOK~%~%(in-package :kitchen)~%~%"
            (file-namestring path))
    (dolist (recipe (reverse *recipes*))
      (print-recipe-form recipe out)))
  path)
```

### In the REPL

```lisp
(ql:quickload "meal-planner")


(in-package :kitchen)


(print-recipe-form (find-recipe 'lentil-soup))


(print-recipe-form (find-recipe 'fried-rice))


(defparameter *before* (copy-list *recipes*))


(save-cookbook "saved-cookbook.lisp")


(setf *recipes* '())


(load "saved-cookbook.lisp")


(length *recipes*)


(equal *recipes* *before*)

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
[package kitchen]...
("meal-planner")

* (in-package :kitchen)
#<PACKAGE "KITCHEN">

* (print-recipe-form (find-recipe 'lentil-soup))
(defrecipe lentil-soup (:serves 4 :tags (vegetable))
  (lentils 2) (carrots 1) (tomatoes 1))

NIL

* (print-recipe-form (find-recipe 'fried-rice))
(defrecipe fried-rice (:serves 4 :tags (vegetable))
  (rice 3) (eggs 2) (carrots 1) (cabbage 1))

NIL

* (defparameter *before* (copy-list *recipes*))
*BEFORE*

* (save-cookbook "saved-cookbook.lisp")
"saved-cookbook.lisp"

* (setf *recipes* '())
NIL

* (load "saved-cookbook.lisp")
T

* (length *recipes*)
11

* (equal *recipes* *before*)
T
```

`print-recipe-form` builds a list that looks like the `defrecipe` form, then prints it with one `format` call.  `~:<` and `~:>` make a logical block that prints its own parentheses, and the directives inside it take their arguments from the list, as Exercise 1.19.28 showed.  `~1I` sets the block's indentation one column in from where the block's text starts, which is two columns from the parenthesis, the usual indentation for a body.  `~:@_` is a mandatory newline, so the ingredients always start on a new line, and the fill newlines `~:_` between them break only when the next ingredient won't fit, so a long recipe wraps like a paragraph.  `~(` lowercases the whole form, because that's how Lispers write code, and because the reader will turn it back into uppercase symbols anyway.

`save-cookbook` writes an `in-package` form, so the file loads into the right package, then every recipe, oldest first, so loading the file adds them in the order they were first defined.  The last forms throw the cookbook away, load the file, and compare: eleven recipes, `equal` to the ones you started with.  The cookbook went from code to data in Exercise 1.21.15 and back to code here, without losing anything.

This works only because `load` reads and evaluates the file one form at a time.  There are no ingredients defined in the saved file, so there's no `apple-pie` problem; the ingredients are already in the image from `larder.lisp`.  If you wanted to save ingredients too, you'd write them first, as `define-ingredient` forms, and `load` would define each one before the recipes that use it.

### Your Own Planner

Write a function that prints your own planner's data as the code that defines it, in your own notation, and use it to save your data to a file and load it back.  Check that what you load is `equal` to what you saved.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-20-negation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-0-0-overview/">Next &raquo;</a><li>
</ul>
