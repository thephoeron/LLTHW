<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">The Menu and the Shopping List with FORMAT</li>
</ol>

## Exercise 1.30.22

# The Menu and the Shopping List with FORMAT

The planner can make a plan and a shopping list, but it can only show them as lists.  The Lerners want a menu to pin up and a list to take to the shops.  `format` is a language for exactly that, as you learned in Chapter 1.18, and its directives are as much a part of Common Lisp as `loop`.  Save this in a file called `reports.lisp`.

### In the File

```lisp
;;;; reports.lisp -- the menu and the shopping list

(in-package :menus)

(defparameter *days*
  '("Monday" "Tuesday" "Wednesday" "Thursday" "Friday" "Saturday" "Sunday"))

(defun dish-name (recipe)
  "RECIPE's name as words: BEAN-STEW becomes \"bean stew\"."
  (string-downcase (substitute #\Space #\- (symbol-name (recipe-name recipe)))))

(defun print-menu (plan servings &optional (stream t))
  "Print PLAN as a menu for SERVINGS people, a day to a line, with the
ration points for each day and for the week."
  (format stream "~&~:{~10A~A~40T~5,1F points~%~}~40T~5,1F points in all~%"
          (mapcar (lambda (day recipe)
                    (list day (dish-name recipe)
                          (float (recipe-points recipe servings))))
                  *days* plan)
          (float (plan-points plan servings))))

(defun shopping-line (ingredient amount)
  "One line of the shopping list, such as \"  1.50 cups of carrots\"."
  (if (unit ingredient)
      (format nil "~6,2F ~(~A~)~P of ~(~A~)"
              (float amount) (unit ingredient) amount ingredient)
      (format nil "~6D ~(~A~)" (ceiling amount) ingredient)))

(defun print-shopping-list (items &optional (stream t))
  "Print ITEMS, a list of (ingredient . amount), as a shopping list."
  (format stream "~&~:[Nothing to buy: the pantry has it all.~%~;~:*~{~A~%~}~]"
          (loop for (ingredient . amount) in items
                collect (shopping-line ingredient amount))))
```

Add `reports` to the components in `meal-planner.asd`, after `planner`, and reload the system in your image.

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
               (:file "reports")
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

### In the REPL

```lisp
(ql:quickload "meal-planner")

(defparameter *week*
  (plan-week (suitable-recipes) :budget 40
                                :at-least '((breakfast 2) (vegetable 4))))

(print-menu *week* 4)

(print-shopping-list (shopping-list *week* 4 *pantry*))

(print-shopping-list (shopping-list (list (find-recipe 'cabbage-rolls)) 4
                                    (make-pantry 'cabbage 2 'rice 1
                                                 'tomatoes 1)))

(format nil "~6,2F ~(~A~)~:P of ~(~A~)" 1 :pound 'bacon)

(format nil "~6,2F ~(~A~)~P of ~(~A~)" 1.0 :pound 1.0 'bacon)
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package datalog].................................
[package recipes].................................
[package menus]...................................
[package kitchen]...
("meal-planner")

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
  4.33 cups of tomatoes
  1.33 cups of carrots
  1.33 cups of potatoes
     6 eggs
  3.00 cups of cabbage
  1.00 pound of bacon
  2.00 cups of lentils
  2.00 cups of beans
NIL

* (print-shopping-list (shopping-list (list (find-recipe 'cabbage-rolls)) 4
                                      (make-pantry 'cabbage 2 'rice 1
                                                   'tomatoes 1)))
Nothing to buy: the pantry has it all.
NIL

* (format nil "~6,2F ~(~A~)~:P of ~(~A~)" 1 :pound 'bacon)
"  1.00 pounds of bacon"

* (format nil "~6,2F ~(~A~)~P of ~(~A~)" 1.0 :pound 1.0 'bacon)
"  1.00 pounds of bacon"
```

`print-menu` is one `format` call, so read its control string as a small program.  `~:{` iterates over a list of lists, using each sublist as the arguments for one pass, as you learned in Exercise 1.18.20; `mapcar` builds those sublists, a day, a dish and its points, and stops at the shorter of its two lists, so a five-day plan gets five days.  `~10A` pads the day name to ten columns, `~40T` tabs to column forty, and `~5,1F` prints the points with one decimal place, which is why the bean stew's exact 14/3 points shows as 4.7.  Each amount stays exact until this moment.

`print-shopping-list` keeps the logic out of the control string, as Exercise 1.18.27 advised.  Deciding what each line says is `shopping-line`'s job, in ordinary Lisp: measured ingredients get two decimal places and their unit, and counted ones, like eggs, get a whole number, rounded up with `ceiling`, since you can't buy two-thirds of an egg.  That leaves `print-shopping-list` with only one decision, made with `~:[`: if the list is empty, say so; otherwise back up with `~:*` and print every line.  The pantry has everything the cabbage rolls need, so there's nothing to buy.

`~P` pluralizes from its argument: *pound* when the amount is exactly `1`, *pounds* otherwise.  The last two forms are two ways I got that wrong.  First I wrote `~:P`, which backs up to the argument before it, as Exercise 1.18.14 showed.  But the argument before it is the unit, `:pound`, which isn't 1, so every unit came out plural, even for one pound of bacon.  Then I gave `~P` the amount as a float, `1.0`, which isn't the integer `1` either, so `~P` pluralized again.  `shopping-line` passes the exact amount, and the rational `1` is the only amount that's singular.

### Your Own Planner

Write your planner's reports with `format`: one that lays your plan out in columns, and one for whatever your planner says you need.  Decide each line's content in Lisp and keep each control string simple, handle the empty case with `~:[`, and get your plurals right.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-21-recipes-from-text/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-23-loop-and-iterate/">Next &raquo;</a><li>
</ul>
