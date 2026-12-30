<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Code That's Easy to Test</li>
</ol>

## Exercise 1.20.15

# Code That's Easy to Test

`runner-up` was easy to test: you give it a list, and it gives you a number.  Your text adventure from Chapter 1.15 is harder.  It reads what the player types, prints its answers, and keeps the whole state of the game in global variables.  You can still test it, though, because in Lisp, all three of those can be replaced for as long as a test needs.

### In the File

Create `tests.lisp`, in the `drop` folder that you made in Exercise 1.15.12:

```lisp
(defpackage :drop/tests
  (:use :cl)
  (:export #:adventure))

(in-package :drop/tests)

(5am:def-suite adventure
  :description "Tests for Kerrow Drop.")

(5am:in-suite adventure)

(defun call-with-fresh-game (function)
  "Call FUNCTION with the game's variables bound to a small world."
  (let ((drop::*player*
          (list :name "Rico" :health 3 :location :landing-zone))
        (drop::*item-places* (make-hash-table :test 'equalp))
        (drop::*bugs* '())
        (drop::*turn* 0))
    (setf (gethash "medkit" drop::*item-places*) :landing-zone)
    (setf (gethash "flare" drop::*item-places*) :canyon)
    (funcall function)))

(defun reply (&rest words)
  "Do the command in WORDS, and return what the game says."
  (with-output-to-string (out)
    (let ((*query-io* (make-two-way-stream (make-string-input-stream "")
                                           out)))
      (drop::do-command words))))

(5am:test splitting-words
  (5am:is (equal '("go" "north")
                 (drop::split-words "  go   north "))))

(5am:test asking
  (let ((*query-io* (make-two-way-stream
                     (make-string-input-stream (format nil "Carmen~%"))
                     (make-broadcast-stream))))
    (5am:is (string= "Carmen" (drop::ask "What's your name?")))))

(5am:test taking-an-item
  (call-with-fresh-game
   (lambda ()
     (5am:is (string= (format nil "You take the medkit.~%")
                      (reply "take" "medkit")))
     (5am:is-true (drop::carrying-p "medkit")))))

(5am:test taking-an-item-from-far-away
  (call-with-fresh-game
   (lambda ()
     (reply "take" "flare")
     (5am:is-false (drop::carrying-p "flare")))))

(5am:test missing-word
  (call-with-fresh-game
   (lambda ()
     (5am:is (string= (format nil "Try: take <item>~%")
                      (reply "take"))))))
```

### In the REPL

```lisp
(ql:quickload '("drop" "fiveam") :silent t)

(load "~/quicklisp/local-projects/drop/tests.lisp")

(5am:run! 'drop/tests:adventure)
```

### What You Should See

```lisp
* (ql:quickload '("drop" "fiveam") :silent t)
("drop" "fiveam")

* (load "~/quicklisp/local-projects/drop/tests.lisp")
T

* (5am:run! 'drop/tests:adventure)

Running test suite ADVENTURE
 Running test SPLITTING-WORDS .
 Running test ASKING .
 Running test TAKING-AN-ITEM ..
 Running test TAKING-AN-ITEM-FROM-FAR-AWAY .
 Running test MISSING-WORD .
 Did 6 checks.
    Pass: 6 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

*What the player types, and what the game says.*  The game does all of its talking through `*query-io*`, and that's a special variable, so a test can bind it to something else.  `make-two-way-stream` puts two streams together: one to read from, and one to write to.  In `asking`, the player's answer comes from a string, and the question goes to a broadcast stream with nowhere to send it, which throws it away.  `reply` does the reverse, and catches everything the game says in a string.

*The state of the game.*  `call-with-fresh-game` binds the game's variables to a small world made just for the test.  Each test gets its own, so it doesn't matter what the last one did, or in what order they run.  When it's over, the bindings disappear, and your own game is just as you left it.  That's the best argument there is for keeping your state in special variables with good names, and not scattered about.

The tests use two colons, as in `drop::carrying-p`, to reach symbols that the game doesn't export.  In a test, that's fine.  Tests are the one kind of code that's allowed to look behind the curtain.

Now compare the tests with each other.  `splitting-words` is a single line, because `split-words` takes a value and returns a value.  All of the machinery in this file is there for the functions that don't.  When you write a program, put as much of the thinking as you can into functions like `split-words`, and keep the reading and printing in a few small ones around the outside.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-14-regression/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-16-test-system/">Next &raquo;</a><li>
</ul>
