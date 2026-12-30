<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">A Menu with Dates</li>
</ol>

## Exercise 1.30.27

# A Menu with Dates

The menu from Exercise 1.30.22 starts every week on Monday, because `*days*` is a list of names, and it knows nothing about the calendar.  The Lerners want a menu they can pin up for a particular week, with the dates on it, starting on whatever day they shop.  Dates are harder than they look, as you saw in Chapter 1.26, so this is a job for `local-time`, not for arithmetic of your own.

Add `print-dated-menu` to the end of `reports.lisp`.

### In the File

```lisp
(defun print-dated-menu (plan servings start &optional (stream t))
  "Print PLAN for SERVINGS people as a menu that starts on START, a
LOCAL-TIME timestamp, with each day's weekday and date."
  (loop for recipe in plan
        for day = start then (local-time:timestamp+ day 1 :day)
        do (format stream "~&~A~22T~A~40T~5,1F points~%"
                   (local-time:format-timestring
                    nil day :format '(:long-weekday ", " :short-month " " :day))
                   (dish-name recipe)
                   (float (recipe-points recipe servings)))))
```

Add it to the export list of `menus` in `packages.lisp`, after `print-shopping-list`, and add `local-time` to the systems the planner depends on in `meal-planner.asd`.

### In the File

```lisp
(defpackage :menus
  (:use :cl :recipes :datalog)
  (:import-from :iterate #:iter #:for #:in #:sum #:always)
  (:export #:shopping-list
           #:load-diet-facts #:suitable-recipes
           #:plan-week #:plan-points
           #:print-menu #:print-shopping-list #:print-dated-menu))
```

```lisp
(asdf:defsystem "meal-planner"
  :description "A recipe and meal planner: the Term Project of Part One."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("iterate" "cl-ppcre" "local-time")
  :serial t
  :components ((:file "datalog")
               (:file "octets")
               (:file "packages")
               (:file "ingredients")
               (:file "recipes")
               (:file "text")
               (:file "pantry")
               (:file "pantry-file")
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

Save the files, and reload the system in your image.

### In the REPL

```lisp
(ql:quickload "meal-planner")

(print-dated-menu *week* 4 (local-time:parse-timestring "2027-01-04"))

(print-dated-menu *week* 4 (local-time:parse-timestring "2027-02-25"))

(print-dated-menu *week* 4 (local-time:parse-timestring "2028-02-25"))
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package datalog].................................
[package octets]..................................
[package recipes].................................
[package menus]...................................
[package kitchen]...
("meal-planner")

* (print-dated-menu *week* 4 (local-time:parse-timestring "2027-01-04"))
Monday, Jan 4         tomato soup         4.0 points
Tuesday, Jan 5        potato hash         4.0 points
Wednesday, Jan 6      fried rice          5.0 points
Thursday, Jan 7       bacon and eggs     12.0 points
Friday, Jan 8         cabbage rolls       3.0 points
Saturday, Jan 9       lentil soup         3.5 points
Sunday, Jan 10        bean stew           4.7 points
NIL

* (print-dated-menu *week* 4 (local-time:parse-timestring "2027-02-25"))
Thursday, Feb 25      tomato soup         4.0 points
Friday, Feb 26        potato hash         4.0 points
Saturday, Feb 27      fried rice          5.0 points
Sunday, Feb 28        bacon and eggs     12.0 points
Monday, Mar 1         cabbage rolls       3.0 points
Tuesday, Mar 2        lentil soup         3.5 points
Wednesday, Mar 3      bean stew           4.7 points
NIL

* (print-dated-menu *week* 4 (local-time:parse-timestring "2028-02-25"))
Friday, Feb 25        tomato soup         4.0 points
Saturday, Feb 26      potato hash         4.0 points
Sunday, Feb 27        fried rice          5.0 points
Monday, Feb 28        bacon and eggs     12.0 points
Tuesday, Feb 29       cabbage rolls       3.0 points
Wednesday, Mar 1      lentil soup         3.5 points
Thursday, Mar 2       bean stew           4.7 points
NIL
```

The first menu starts on a Monday, so it matches the one from Exercise 1.30.22, with the dates added.  The second starts on a Thursday, at the end of February, and `local-time` takes care of both the weekdays and the change of month.  The third is the same date a year later, so every day of the week has moved on by one, and since 2028 is a leap year, the week runs through February 29 before it reaches March.  None of that is in your code, and it shouldn't be: as you learned in Exercise 1.26.8, the calendar's rules belong to a library that has already got them right.

`timestamp+` adds a day at a time, and `format-timestring` takes a list of the parts to print, so the menu's layout stays in one place, next to `print-menu`'s.  The `~22T` and `~40T` directives line up the columns, as in Exercise 1.30.22.

That's the last piece of the planner.  Now share it, as you shared your game in Exercise 1.15.12: with the people you cook for, or in a repository on GitHub or a similar site, with the README you wrote in Exercise 1.30.10.  If you post it, include `checks.lisp` and the test system, so anyone can see what it promises.

Look back at what you built.  The planner's interface was designed before its code, with packages, keywords, keyword parameters and closures, and it was documented as it grew, which let you change how the pantry keeps its shelves without changing anything that uses it.  The planner grew in a running image, which you looked inside, traced, tested and fixed without stopping, and when the pantry ran short, it offered you restarts instead of giving up.  It ended with languages of its own, for recipes and for meal plans, built from macros, with `loop`, Iterate and `format` doing the rest, and a reader that turns plain text into code.  And it keeps its pantry in a file format of its own, and prints its menu with real dates.  Almost every chapter of Part One is somewhere in the planner, and you used all of them together, the way you'll use them from now on.

Before you start Part Two, gather up the notes you made in each Challenge: the mistakes the checks caught, the bugs you fixed in the debugger, and the decisions you'd make differently next time.  Then take a break.  A week away is not too long.  Let it all settle, and when you come back, read your notes before you begin.  Part Two goes deeper into almost everything you used here, and you'll find you already know where most of it fits.

See you in Part Two!

### Your Own Planner

Give your planner's output real dates, or whatever real-world units it needs, with a library rather than code of your own.  Then share your planner, and write down, for your notes, one thing about Common Lisp you didn't understand when you started Part One and do now.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-26-pantry-file/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-28-negation/">Next &raquo;</a><li>
</ul>
