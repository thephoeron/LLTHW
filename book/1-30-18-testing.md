<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Testing the Planner</li>
</ol>

## Exercise 1.30.18

# Testing the Planner

The capstones' checks compare a few answers you worked out by hand with the planner's, which is a good start, but each one tests a single example.  In Chapter 1.20 you learned to keep tests in a system of their own, and to let FiveAM look for counterexamples with random data.  The planner deserves the same, and in a live image, a test suite is the quickest way to know that a change you just reloaded hasn't broken something you weren't looking at.

Save this in a file called `tests.lisp`, in your `meal-planner` folder.  The first two tests state *properties*, as in Exercise 1.20.17: things that should be true for any number of servings, which `for-all` tries on random ones.  The third test doesn't need random data at all.  `make-combinations` takes a list of items and a size, and for lists of up to six items there are few enough cases to try every one of them, which is a proof by exhaustion, as in Exercise 1.27.3.

### In the File

```lisp
;;;; tests.lisp -- the meal planner's tests

(defpackage :meal-planner/tests
  (:use :cl :recipes :menus))

(in-package :meal-planner/tests)

(5am:def-suite planner
  :description "Tests for the meal planner.")

(5am:in-suite planner)

(5am:test scaling-goes-both-ways
  "Scaling a recipe and scaling it back gives the recipe you started with"
  (5am:for-all ((servings (5am:gen-integer :min 1 :max 20)))
    (dolist (recipe *recipes*)
      (5am:is (equal (recipe-ingredients recipe)
                     (recipe-ingredients
                      (scale-recipe (scale-recipe recipe servings)
                                    (recipe-serves recipe))))))))

(defun stocked-with (items)
  "A pantry holding exactly ITEMS, a list of (ingredient . amount)."
  (apply #'make-pantry (loop for (ingredient . amount) in items
                             append (list ingredient amount))))

(5am:test shopping-fills-the-pantry
  "With what's on the shopping list, there's nothing left to buy"
  (5am:for-all ((servings (5am:gen-integer :min 1 :max 12)))
    (let ((items (shopping-list *recipes* servings (make-pantry))))
      (5am:is (null (shopping-list *recipes* servings (stocked-with items)))))))

(defun factorial (n)
  "The product of the numbers from 1 to N."
  (reduce #'* (loop for i from 1 to n collect i)))

(defun choose (n k)
  "The number of ways to choose K things from N."
  (/ (factorial n) (* (factorial k) (factorial (- n k)))))

(5am:test every-combination-once
  "MAKE-COMBINATIONS gives every combination exactly once"
  (loop for n from 0 to 6
        do (loop for k from 1 to n
                 do (let ((next (menus::make-combinations
                                 (loop for i below n collect i) k)))
                      (let ((all (loop for plan = (funcall next)
                                       while plan collect plan)))
                        (5am:is (= (choose n k) (length all)))
                        (5am:is (= (length all)
                                   (length (remove-duplicates
                                            all :test #'equal)))))))))
```

Then add a test system to `meal-planner.asd`, connected to the planner's own system as you learned in Exercise 1.20.16.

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
               (:file "packages")
               (:file "ingredients")
               (:file "recipes")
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

Save both files, and run the tests in your image.  Then check the diet rules by exhaustion too, for the household you loaded in Exercise 1.30.14.

### In the REPL

```lisp
(asdf:test-system "meal-planner")

(defun dairy-p (recipe)
  "True if RECIPE has an ingredient in the dairy category."
  (some (lambda (item) (eq (category (first item)) 'dairy))
        (recipe-ingredients recipe)))

(notany #'dairy-p (suitable-recipes))

(every #'dairy-p (set-difference *recipes* (suitable-recipes)))

(list (length (suitable-recipes)) (funcall *pantry* :have 'eggs))
```

### What You Should See

```lisp
* (asdf:test-system "meal-planner")

Running test suite PLANNER
 Running test SCALING-GOES-BOTH-WAYS .............................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................................
 Running test SHOPPING-FILLS-THE-PANTRY .....................................................................................................
 Running test EVERY-COMBINATION-ONCE ..........................................
 Did 44 checks.
    Pass: 44 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (defun dairy-p (recipe)
    "True if RECIPE has an ingredient in the dairy category."
    (some (lambda (item) (eq (category (first item)) 'dairy))
          (recipe-ingredients recipe)))
DAIRY-P

* (notany #'dairy-p (suitable-recipes))
T

* (every #'dairy-p (set-difference *recipes* (suitable-recipes)))
T

* (list (length (suitable-recipes)) (funcall *pantry* :have 'eggs))
(8 8)
```

`asdf:test-system` loads the test system, which loads FiveAM, and runs the suite.  Each dot is one run of a test's body.  The first test scales every recipe in the cookbook to a random number of servings and back again, and gets back exactly the amounts it started with, every time, because every amount stays a ratio, as you saw in Exercise 1.30.6.  With floating-point numbers, this test would fail.  The second test makes the shopping list for the whole cookbook, stocks a new pantry with exactly what's on it, and checks that the same plan now needs nothing at all.

The third test runs through every list of up to six items and every size, and checks two things about what `make-combinations` gives back: there are exactly as many combinations as the formula for choosing `k` things from `n` says, and no combination appears twice.  Since it tries every case, the test proves that `make-combinations` is right for those lists, which no number of random examples can do.  It reaches into `menus` with a double colon, because `make-combinations` isn't exported: a test is allowed to know about the parts that the interface hides.

The diet rules get the same treatment, in two directions.  `notany` checks that none of the suitable recipes contains anything dairy, and `every` checks that every recipe the rules left out does, so the rules leave out exactly the recipes they should, for this household and this cookbook.  These are the "for all" and "there exists" of Exercise 1.27.4, written as Lisp functions.  They aren't in the test suite, because they depend on which household you loaded, and a test that depends on your image is a different kind of check, the kind the capstones make.

The last form shows that the tests left your image alone: the same eight suitable recipes, and the same eight eggs.

### Your Own Planner

Write a test system for your planner, with at least one property that `for-all` can try on random data, and one function small enough to test by exhaustion.  Then check your own rules in both directions, as `notany` and `every` did here, for the household or the items you've loaded in your image.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-17-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-19-growing-the-planner/">Next &raquo;</a><li>
</ul>
