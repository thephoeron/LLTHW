<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Testing a Game</li>
</ol>

## Exercise 2.15.20

# Testing a Game


A game has two kinds of tests.  The engine's tests check that its parts work: that the parser finds commands, that taking moves things, that scripts with mistakes are refused.  A game's tests check the game itself, and the most important is the walkthrough: that playing it wins.  FiveAM, from Chapter 1.20, runs both, and because the engine's output goes to `*standard-output*`, a test can play a game into a string, and check what was said.

Create `tests.lisp`:

```lisp
;;;; tests.lisp --- tests for the engine and for the Luna game

(5am:def-suite engine
  :description "Tests for the text adventure engine and the Luna game.")

(5am:in-suite engine)

(defun play-quietly (lines)
  "Build the Luna game, play LINES through it, and return everything it said, as a string."
  (with-output-to-string (*standard-output*)
    (build-world (check-script (read-script "luna.game")))
    (play-through lines)))

(5am:test parser
  (5am:is (eq (find-command :take) (parse "get the pass-card")))
  (5am:is (equal '(:pass-card :pressure-door) (nth-value 1 (parse "use pass-card on the pressure-door"))))
  (5am:is (null (parse "dance"))))

(5am:test taking
  (play-quietly '("north" "take pass-card"))
  (5am:is (eq :technician (location (find-thing :pass-card))))
  (play-quietly '("north" "take terminal"))
  (5am:is (eq :workshop (location (find-thing :terminal)))))

(5am:test checking
  (5am:is (null (script-problems (read-script "luna.game"))))
  (5am:signals error (check-script '((:game "No player")))))

(5am:test winning
  (play-quietly '("north" "take pass-card" "south" "use pass-card on pressure-door" "east" "east"))
  (5am:is-true (flag :won))
  (play-quietly '("south" "take thermos" "give thermos to guard" "north" "east" "east"))
  (5am:is-true (flag :won)))

(5am:test losing
  (5am:is (search "seizes you" (play-quietly '("south" "take thermos" "attack guard"))))
  (5am:is-false (flag :won)))
```

### In the REPL

```lisp
(ql:quickload '("closer-mop" "fiveam") :silent t)

(load "engine.lisp")

(load "script.lisp")

(load "tests.lisp")

(5am:run! 'engine)
```

### What You Should See

```lisp
* (ql:quickload '("closer-mop" "fiveam") :silent t)
("closer-mop" "fiveam")

* (load "engine.lisp")
T

* (load "script.lisp")
T

* (load "tests.lisp")
T

* (5am:run! 'engine)

Running test suite ENGINE
 Running test PARSER ...
 Running test TAKING ..
 Running test CHECKING ..
 Running test WINNING ..
 Running test LOSING ..
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

Every check passed: the parser, taking a card and failing to take a terminal, a script that's fine and one that isn't, winning both ways, and losing to the guard.  Each test plays the game quietly, into a string, so the output only shows FiveAM's report, and `losing` searches the string for the line that ends the game.

The `winning` test is the one to keep running.  Whenever the engine or the script changes, it checks that the game can still be won, which is the bug that matters most to a player, and the hardest to notice by reading code.  With tests like these, the engine is ready for the Extra Credit, and for the next game you write on it.

### Your Own Game

Write tests for your own game: at least one walkthrough test for each way to win, and one test for each way to lose.  Run them, and keep them running, whenever you change your script.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-19-playing-through/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-21-mud/">Next &raquo;</a><li>
</ul>
