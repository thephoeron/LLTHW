<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Characters as Agents</li>
</ol>

## Exercise 2.15.15

# Characters as Agents


The engine's people have stood still so far.  A *non-player character*, or NPC, should act on its own, which is what the agents of Chapter 2.14 do: each turn, it perceives the world, decides, and acts.  An `npc` is a person with a *behaviour*, `:patrol`, walking a fixed route of directions, over and over, or `:follow`, following the player, and the engine gives each one a turn after the player's, through `npc-turn`, a generic function, so that a game can define characters with behaviours of their own, as subclasses with methods.

A character's decision depends on what it perceives, here whether the player is in the same place, and on its *attitude* to the player, which Exercise 2.15.3 gave every person: a hostile character that finds the player catches them, which ends the game, a friendly one that follows keeps them company, and otherwise each does what its behaviour says.  NPCs move with `go-to` and `move`, as the player does, so doors stop them too, and their moves are recorded as changes the player can be told about.

Add to the end of `engine.lisp`:

```lisp
(defclass npc (person)
  ((behaviour :initarg :behaviour :initform nil :accessor behaviour
              :documentation "What the character does on its own: :PATROL, :FOLLOW, or NIL to stay put.")
   (route :initarg :route :initform '() :accessor route
          :documentation "For a patrol, the directions it walks, over and over.")
   (friendly :initarg :friendly :initform '() :accessor friendly
             :documentation "Effects, as for DO-EFFECTS, for the first time the character becomes friendly."))
  (:documentation "A character that decides what to do for itself, each turn."))

(defgeneric npc-turn (npc)
  (:documentation "Have NPC perceive, decide and act, for one turn."))

(defmethod npc-turn ((npc npc))
  (let* ((sees-player (eq (location npc) (location *player*)))
         (action (cond ((and sees-player (< (attitude npc) 0)) :catch)
                       ((and sees-player (eq (behaviour npc) :follow)) nil)
                       (t (behaviour npc)))))
    (case action
      (:catch (say "The ~(~A~) seizes you.  Your game is over." (name npc))
              (setf (flag :over) t))
      (:follow (when (> (attitude npc) 0)
                 (move npc (location *player*) npc)
                 (say "The ~(~A~) follows you." (name npc))))
      (:patrol (let ((direction (first (route npc)))
                     (was-here sees-player))
                 (setf (route npc) (append (rest (route npc)) (list direction)))
                 (when (go-to npc direction)
                   (cond (was-here (say "The ~(~A~) walks ~(~A~)." (name npc) direction))
                         ((eq (location npc) (location *player*)) (say "The ~(~A~) walks in." (name npc))))))))))

(defun npc-turns ()
  "Give every non-player character a turn, in alphabetical order, until the game is over."
  (dolist (npc (sort (loop for thing being the hash-values of *things*
                           when (typep thing 'npc) collect thing)
                     #'string< :key #'name))
    (unless (flag :over)
      (npc-turn npc))))
```

Replace `*after-turn*` in `engine.lisp` with:

```lisp
(defvar *after-turn* '(run-events npc-turns check-goal)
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
          (:person (destructuring-bind (name description &key in (attitude 0) behaviour route friendly) arguments
                     (if (eq name (getf (rest game) :player))
                         (make-instance 'player :name name :description description :location in)
                         (make-instance 'npc :name name :description description :location in
                                             :attitude attitude :behaviour behaviour :route route
                                             :friendly friendly)))))))
    (new-game (getf (rest game) :player))
    (first game)))
```

Add to the end of `luna.game`:

```lisp
(person guard "One of the Warden's men, bored and cold." :in tube-station
  :behaviour patrol :route (north south)
  :friendly (:say "The guard winks, and swipes his own card: the pressure door unlocks." :unlock pressure-door))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("look" "north" "south" "wait"))

(setf (attitude (find-thing :guard)) -1)

(play-through '("wait" "wait" "wait"))

(flag :over)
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

* (play-through '("look" "north" "south" "wait"))
> look
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
Somewhere in the warren, a siren starts and stops.
The guard walks in.
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
The guard walks in.
> wait
Time passes.
The guard walks south.
NIL

* (setf (attitude (find-thing :guard)) -1)
-1

* (play-through '("wait" "wait" "wait"))
> wait
Time passes.
The guard walks in.
> wait
Time passes.
The guard seizes you.  Your game is over.
NIL

* (flag :over)
T
T
```

The guard patrolled between the tube station and the corridor, a step each turn, and the player was told when he walked in and when he walked away; when the player came back to the corridor, the guard's comings and goings weren't reported as changes, because a person walking about isn't a change to a place.  Made hostile at the REPL, the guard caught the player the next time they were in the same place, and the game was over.

The guard's script gives his behaviour and route as data, and his `friendly` effects, which the next exercise uses.  The decision in `npc-turn` is a small reactive agent, in Chapter 2.14's terms, with condition-action rules in a `cond`; a game that needs a cleverer character can subclass `npc`, and give `npc-turn` a method with plans and beliefs, without changing the engine.

### Your Own Game

Give your game at least one character who acts: a patrol through a few places, or a companion who follows the player.  Play through, and check that the character goes where you expect, and is stopped by locked doors.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-14-events/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-16-attitudes/">Next &raquo;</a><li>
</ul>
