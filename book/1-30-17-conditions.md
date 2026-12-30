<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Conditions of Your Own</li>
</ol>

## Exercise 1.30.17

# Conditions of Your Own

When the pantry can't do what it's asked, it calls `error` with a message, and that's all anyone can learn from what went wrong: a string.  Code that wants to tell "never stocked" from "not enough" would have to read the message, and the only thing a person in the debugger can do is give up.  In Chapter 1.19 you learned to do better on both counts, with conditions of your own, which carry the facts as slots, and restarts of your own, which offer ways to carry on.

Replace everything in `pantry.lisp` with this version.  The two conditions report the same messages as before, and `cook` is new: it takes what a recipe needs from a pantry, and when the pantry is short of something, it offers two restarts.

### In the File

```lisp
;;;; pantry.lisp -- a pantry made of closures

(in-package :recipes)

(define-condition pantry-error (error)
  ((ingredient :initarg :ingredient :reader pantry-error-ingredient))
  (:documentation "Something a pantry can't do with an INGREDIENT."))

(define-condition not-stocked (pantry-error)
  ()
  (:documentation "The pantry has never had the ingredient.")
  (:report (lambda (condition stream)
             (format stream "There's no ~(~A~) in the pantry."
                     (pantry-error-ingredient condition)))))

(define-condition not-enough (pantry-error)
  ((have :initarg :have :reader not-enough-have)
   (wanted :initarg :wanted :reader not-enough-wanted))
  (:documentation "The pantry has less of the ingredient than was wanted.")
  (:report (lambda (condition stream)
             (format stream "The pantry has only ~A ~(~A~), not ~A."
                     (not-enough-have condition)
                     (pantry-error-ingredient condition)
                     (not-enough-wanted condition)))))

(defun make-pantry (&rest stock)
  "Make a pantry holding STOCK, given as ingredients and amounts in turn.
The pantry is a function: call it with :HAVE, :EMPTY-P, :STOCK, :TAKE or
:CONTENTS, and an ingredient and an amount where they're needed."
  (let ((shelves (make-hash-table)))
    (loop for (ingredient amount) on stock by #'cddr
          do (setf (gethash ingredient shelves) amount))
    (lambda (message &optional ingredient (amount 0))
      (ecase message
        (:have (values (gethash ingredient shelves 0)))
        (:empty-p (zerop (gethash ingredient shelves 0)))
        (:stock (incf (gethash ingredient shelves 0) amount))
        (:take (multiple-value-bind (have found) (gethash ingredient shelves)
                 (cond ((not found)
                        (error 'not-stocked :ingredient ingredient))
                       ((< have amount)
                        (error 'not-enough :ingredient ingredient
                                           :have have :wanted amount))
                       (t (decf (gethash ingredient shelves) amount)))))
        (:contents (loop for ingredient being the hash-keys of shelves
                           using (hash-value amount)
                         collect (cons ingredient amount)))))))

(defun cook (recipe servings pantry)
  "Take what RECIPE needs for SERVINGS people from PANTRY, and return the
recipe's name.  When the pantry is short of something, offer the
restarts USE-WHAT-THERE-IS and DO-WITHOUT."
  (loop for (ingredient amount)
          in (recipe-ingredients (scale-recipe recipe servings))
        do (restart-case (funcall pantry :take ingredient amount)
             (use-what-there-is ()
               :report "Use whatever the pantry has left."
               (unless (funcall pantry :empty-p ingredient)
                 (funcall pantry :take ingredient
                          (funcall pantry :have ingredient))))
             (do-without ()
               :report "Leave the ingredient out."
               nil)))
  (recipe-name recipe))
```

The conditions, their reader and the restarts are all part of the interface, because code outside `recipes` has to name them to handle them or to choose them.  Add them to the export list of `recipes` in `packages.lisp`.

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
           #:use-what-there-is #:do-without))
```

Save both files, and reload the system in your image.  Then cook some lentil soup from a pantry that's short of lentils.  When the debugger offers you its restarts, choose `use-what-there-is` by name.

### In the REPL

```lisp
(ql:quickload "meal-planner")

(defparameter *larder* (make-pantry 'lentils 1 'carrots 2 'tomatoes 1))

(cook (find-recipe 'lentil-soup) 4 *larder*)
use-what-there-is

(funcall *larder* :contents)

(handler-bind ((pantry-error (lambda (condition)
                               (declare (ignore condition))
                               (invoke-restart 'do-without))))
  (cook (find-recipe 'tomato-soup) 4 (make-pantry 'tomatoes 3 'rice 1/2)))

(handler-case (funcall *larder* :take 'sugar 1)
  (pantry-error (condition)
    (list (type-of condition) (pantry-error-ingredient condition))))

(funcall *pantry* :have 'eggs)
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package recipes].................................
[package menus]...................................
[package kitchen].
("meal-planner")

* (defparameter *larder* (make-pantry 'lentils 1 'carrots 2 'tomatoes 1))
*LARDER*

* (cook (find-recipe 'lentil-soup) 4 *larder*)

debugger invoked on a NOT-ENOUGH in thread
#<THREAD tid=14222 "main thread" RUNNING {1200038003}>:
  The pantry has only 1 lentils, not 2.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [USE-WHAT-THERE-IS] Use whatever the pantry has left.
  1: [DO-WITHOUT       ] Leave the ingredient out.
  2: [ABORT            ] Exit debugger, returning to top level.

((LAMBDA (RECIPES::MESSAGE &OPTIONAL RECIPES::INGREDIENT RECIPES::AMOUNT) :IN MAKE-PANTRY) :TAKE LENTILS 2)
   source: (ERROR 'NOT-ENOUGH :INGREDIENT INGREDIENT :HAVE HAVE :WANTED AMOUNT)
0] use-what-there-is
LENTIL-SOUP

* (funcall *larder* :contents)
((LENTILS . 0) (CARROTS . 1) (TOMATOES . 0))

* (handler-bind ((pantry-error (lambda (condition)
                                 (declare (ignore condition))
                                 (invoke-restart 'do-without))))
    (cook (find-recipe 'tomato-soup) 4 (make-pantry 'tomatoes 3 'rice 1/2)))
TOMATO-SOUP

* (handler-case (funcall *larder* :take 'sugar 1)
    (pantry-error (condition)
      (list (type-of condition) (pantry-error-ingredient condition))))
(NOT-STOCKED SUGAR)

* (funcall *pantry* :have 'eggs)
8
```

`cook` asks the pantry for 2 cups of lentils, and the pantry has only 1, so it signals `not-enough`.  Nothing handles it, so you land in the debugger, and the debugger shows you the condition's report, the message you saw before, and then the restarts.  The first two are `cook`'s own, with the descriptions from their `:report` options, as you learned in Exercise 1.19.12.  Choosing `use-what-there-is` takes the one cup that's left, and `cook` carries on with the carrots and the tomatoes, which the pantry has, and returns the recipe's name.  The pantry's contents show the cost: no lentils left, and one cup of carrots.

The same choice can be made by code, as in Exercise 1.19.11.  The second example cooks tomato soup from a pantry that has never had carrots, so the pantry signals `not-stocked`, not `not-enough`.  The handler is for `pantry-error`, the parent of both, so it sees the condition anyway, and chooses `do-without`, and the soup is made without carrots.  A handler for `not-enough` alone would have let it through to the debugger.

That's why the family is worth defining, as in Exercise 1.19.15: a handler chooses how much it cares about by the type it names.  In the third example, `handler-case` catches `pantry-error` too, and the condition it catches knows its own type and its ingredient, without anyone reading a message.

The last form checks that none of this touched `*pantry*`, which still has its eight eggs.  Every example cooked from a pantry of its own, so the image you've been growing is as it was.

### Your Own Planner

Find the errors your planner signals with a message string, and turn the important ones into conditions of your own, with slots for the facts a handler would need.  Then find one place where something can go wrong part way through a job, and offer restarts there, so that a person in the debugger, or a handler in code, can choose how to carry on.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-16-fixing-bugs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-18-testing/">Next &raquo;</a><li>
</ul>
