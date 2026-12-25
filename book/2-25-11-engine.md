<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">The Engine Underneath</li>
</ol>

## Exercise 2.25.11

# The Engine Underneath


The graphical game doesn't replace Chapter 2.15's engine: it drives it.  Every change to the world still happens through the engine's own commands, `perform` with a line of text, exactly as if the player had typed it, so the rules of the game, its doors and keys, its events, its characters' turns and its winning condition, all stay where they were, and a game script plays the same in both front ends.  The front end only adds what the engine has no idea of: where the player's body is in the room, and what the room looks like.

The engine talks by printing, with `say`, to `*standard-output*`.  `command` binds `*standard-output*` to a string stream around `perform`, catches everything the engine says, and keeps it, line by line, as the game's messages, which the screen will show; then it places the things in the room again, since the command may have moved some.  `enter-room` lays out the player's current place, and puts the player's body just inside the opening they came in by, or in the middle of the room at the start.

Create `game.lisp`:

```lisp
;;;; game.lisp --- the engine's game, played on a screen

(defparameter *speed* 80
  "How fast the player walks, in pixels per second.")

(defparameter *step* 1/60
  "The time each update of the game covers, in seconds.")

(defparameter *opposite* '((:north . :south) (:south . :north) (:east . :west) (:west . :east))
  "Each direction, and the one it's entered from.")

(defclass game ()
  ((screen :initarg :screen :reader game-screen :documentation "The screen it's drawn on.")
   (layout :initform nil :accessor game-layout :documentation "The layout of the room the player is in.")
   (body :initform (make-instance 'body :x 0 :y 0) :reader game-body :documentation "The player's body.")
   (messages :initform '() :accessor game-messages :documentation "What the engine has said, newest first.")
   (frame :initform 0 :accessor game-frame :documentation "The number of frames drawn."))
  (:documentation "A game played on a screen: the engine's world, the room on the screen, and the player in it."))

(defun command (game line)
  "Have the engine perform LINE, keep what it says as messages in GAME, and return them, oldest first."
  (let* ((output (with-output-to-string (*standard-output*) (perform line)))
         (lines (with-input-from-string (in output)
                  (loop for line = (read-line in nil) while line collect line))))
    (dolist (line lines)
      (push line (game-messages game)))
    (place-things (game-layout game) (remove *player* (contents (here))))
    lines))

(defun enter-room (game &optional from)
  "Lay out the room for the player's place in GAME, and put the player at the opening for FROM,
the direction they came in by, or in the middle."
  (let ((room (place-things (lay-out (here)) (remove *player* (contents (here)))))
        (body (game-body game)))
    (setf (game-layout game) room)
    (destructuring-bind (column row) (or (rest (assoc (cdr (assoc from *opposite*)) *openings*)) (list 9 6))
      (setf (body-x body) (+ (* (max 1 (min (- *columns* 2) column)) *tile*) 2)
            (body-y body) (+ (* (max 1 (min (- *rows* 2) row)) *tile*) 2)))
    room))

(defun start-game (screen script-file)
  "Build the world from SCRIPT-FILE, and return a new game on SCREEN in its first room."
  (build-world (check-script (read-script script-file)))
  (let ((game (make-instance 'game :screen screen)))
    (enter-room game)
    game))

(defun where (game)
  "Return the player's place in GAME, and the tile the player is on."
  (let ((body (game-body game)))
    (list (location *player*) (floor (+ (body-x body) 6) *tile*) (floor (+ (body-y body) 6) *tile*))))

```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features" "closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(load "screen.lisp")

(load "rooms.lisp")

(load "physics.lisp")

(load "game.lisp")

(with-sdl
  (with-screen (screen :window nil)
    (let ((game (start-game screen "../engine/luna.game")))
      (list (where game)
            (layout-spots (game-layout game))
            (command game "look")
            (progn (command game "north") (enter-room game :north) (where game))
            (length (game-messages game))))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features" "closer-mop" "cl-isaac") :silent t)
("sdl2" "float-features" "closer-mop" "cl-isaac")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (load "screen.lisp")
T

* (load "rooms.lisp")
T

* (load "physics.lisp")
T

* (load "game.lisp")
T

* (with-sdl
    (with-screen (screen :window nil)
      (let ((game (start-game screen "../engine/luna.game")))
        (list (where game)
              (layout-spots (game-layout game))
              (command game "look")
              (progn (command game "north") (enter-room game :north) (where game))
              (length (game-messages game))))))
((:CORRIDOR 9 6) ((:PRESSURE-DOOR 8 4))
 ("CORRIDOR" "A dim corridor in the warren, rock walls sweating in the cold."
  "You see the pressure-door." "Exits: north, east, south."
  "Somewhere in the warren, a siren starts and stops." "The guard walks in.")
 (:WORKSHOP 9 11) 10)
```

The game started in the corridor, with the player in the middle and the pressure door on its spot.  `look` went to the engine, which described the corridor as it always has, and, since it was the first turn, ran the siren's event and the guard's patrol, which brought him in; `command` caught all of it as lines instead of letting it print.  `north` moved the player into the workshop, through the engine, and `enter-room`, told the player came in going north, put the body at the bottom of the workshop, just inside its south opening, which is where someone walking north from the corridor would appear.  Every line the engine said is in the game's messages.

The engine's turn-based rules and the front end's continuous movement meet at exactly one point: a command.  Walking around a room takes no turns, as far as the engine knows, and passing through an exit, taking an item or talking to someone takes one, as it would at the keyboard.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-10-physics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-12-interacting/">Next &raquo;</a><li>
</ul>
