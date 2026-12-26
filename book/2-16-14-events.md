<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Events</li>
</ol>

## Exercise 2.16.14

# Events


Some things should happen without the player doing anything: a siren at a set time, a door slamming when the player enters a room, a message when they reach a certain place.  An *event*, in a script, says when it happens, on a certain turn, with `:turn`, or when the player first enters a place, with `:enter`, and what happens, as effects for `do-effects`.  Each event happens once, which the engine records with a flag named after the event's position in the script.  And a game needs a goal: a `win` form names a place, and what to say when the player reaches it, which ends the game.

This is the reactive programming of Chapter 2.12 at its simplest: conditions checked after each turn, and actions when they become true.  The engine runs the events, and checks the goal, from the `*after-turn*` hook of Exercise 2.16.7, which now holds their names.

Add to the end of `engine.lisp`:

```lisp
(defvar *events* '()
  "The game's events, each a plist with :TURN or :ENTER saying when, and effects for DO-EFFECTS.")

(defvar *goal* nil
  "The game's goal: a plist with :AT, the place to reach, and :SAY, what to say then.")

(defun run-events ()
  "Carry out the events whose time has come, each only once."
  (loop for event in *events*
        for number from 1
        do (let ((key (list :event number)))
             (when (and (not (flag key))
                        (or (eql (getf event :turn) *turn*)
                            (and (getf event :enter) (eq (getf event :enter) (location *player*)))))
               (setf (flag key) t)
               (do-effects event)))))

(defun check-goal ()
  "End the game if the player has reached the goal."
  (when (and *goal* (eq (location *player*) (getf *goal* :at)))
    (say "~A" (getf *goal* :say))
    (setf (flag :over) t
          (flag :won) t)))
```

Replace `*after-turn*` in `engine.lisp` with:

```lisp
(defvar *after-turn* '(run-events check-goal)
  "Functions to call, with no arguments, after each of the player's turns.")
```

Replace `build-world` in `script.lisp` with:

```lisp
(defun build-world (forms)
  "Build the world described by the game script FORMS, start a new game in it, and return the game's title."
  (clear-world)
  (setf *events* '()
        *goal* nil)
  (let ((game (rest (find :game forms :key #'first))))
    (dolist (form forms)
      (destructuring-bind (kind &rest arguments) form
        (ecase kind
          (:game)
          (:event (setf *events* (append *events* (list arguments))))
          (:win (setf *goal* arguments))
          (:place (destructuring-bind (name description &key exits) arguments
                    (make-instance 'place :name name :description description :exits exits)))
          (:item (destructuring-bind (name description &key in (portable t)) arguments
                   (make-instance 'item :name name :description description :location in :portable portable)))
          (:gadget (destructuring-bind (name description &key in effects requires) arguments
                     (make-instance 'gadget :name name :description description :location in
                                            :effects effects :requires requires)))
          (:door (destructuring-bind (name description &key in locked key) arguments
                   (make-instance 'door :name name :description description :location in
                                        :locked locked :key key)))
          (:person (destructuring-bind (name description &key in) arguments
                     (make-instance (if (eq name (getf (rest game) :player)) 'player 'person)
                                    :name name :description description :location in))))))
    (new-game (getf (rest game) :player))
    (first game)))
```

Add to the end of `luna.game`:

```lisp
(event :turn 1 :say "Somewhere in the warren, a siren starts and stops.")

(event :enter pressure-lock :say "The lock cycles behind you with a sigh.")

(win :at computer-room :say "You made it.  The computer, and the revolution, are yours.")
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

*after-turn*

(play-through '("look" "north" "take pass-card" "south" "use pass-card on pressure-door"
                "east" "west" "east" "east" "look"))

(list (flag :won) *turn*)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (load "script.lisp")
T

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* *after-turn*
(RUN-EVENTS CHECK-GOAL)

* (play-through '("look" "north" "take pass-card" "south" "use pass-card on pressure-door"
                  "east" "west" "east" "east" "look"))
> look
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
Somewhere in the warren, a siren starts and stops.
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
> take pass-card
Taken.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
> use pass-card on pressure-door
You unlock the pressure-door.
> east
PRESSURE LOCK
A pressure lock between the warren and the Authority's complex.
Exits: west, east.
The lock cycles behind you with a sigh.
> west
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
> east
PRESSURE LOCK
A pressure lock between the warren and the Authority's complex.
Exits: west, east.
> east
COMPUTER ROOM
The computer room, humming.  A voice says: Hello, Man.  I've been waiting for you.
Exits: west.
You made it.  The computer, and the revolution, are yours.
NIL

* (list (flag :won) *turn*)
(T 9)
```

The siren sounded after the first turn, and the pressure lock sighed the first time the player entered it, but not the second, since each event happens once.  Reaching the computer room met the goal, which said its piece and ended the game, so the last `look` never ran; the player won on turn 9.

`*after-turn*` holds the names of the functions, not the functions themselves, so `funcall` looks each one up when it's called, and redefining `run-events` at the REPL changes what happens on the next turn, as Exercise 2.11.5 explained.  The next exercise adds a third name to the list, for the characters.

### Your Own Game

Add events to your script: something on an early turn, to set the scene, and something on entering an important place.  Add a `win` form, and play your game from the start to the goal.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-13-puzzles/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-15-characters/">Next &raquo;</a><li>
</ul>
