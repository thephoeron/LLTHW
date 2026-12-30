<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Loading Saved Games</li>
</ol>

## Exercise 2.16.18

# Loading Saved Games


Loading a game is saving in reverse: build the world from the script, as at the start of a game, then set everything the save records.  `restore-state` checks the version first, and refuses a save of a version it doesn't know, which is where a later engine would convert an old save, as Exercise 2.13.19 recommended; and it refuses a save that mentions a thing the script doesn't have, which happens when a script has changed since the game was saved.  The save is read as the script is, with `read-keyword-data`, which keeps `*read-eval*` off, makes every symbol a keyword, and leaves `nil` meaning `nil`, since a saved game is data from outside the program too, and full of `nil`s for things that are nowhere and doors that aren't locked.

Add to the end of `engine.lisp`:

```lisp
(defun restore-state (state)
  "Set the world built from a game's script to STATE, as GAME-STATE returns it, and return STATE."
  (unless (eql (getf state :version) *save-version*)
    (error "This saved game is version ~S, and this engine reads version ~S." (getf state :version) *save-version*))
  (setf *turn* (getf state :turn))
  (dolist (entry (getf state :things))
    (destructuring-bind (name location &key (locked nil locked-p) attitude route friendly) entry
      (let ((thing (or (find-thing name)
                       (error "The saved game mentions ~(~A~), which the script doesn't have." name))))
        (setf (location thing) location)
        (when locked-p
          (setf (locked-p thing) locked))
        (when (typep thing 'npc)
          (setf (attitude thing) attitude
                (route thing) route
                (friendly thing) friendly)))))
  (clrhash *flags*)
  (loop for (name value) in (getf state :flags) do (setf (flag name) value))
  (clrhash *visits*)
  (loop for (place turn) in (getf state :visits) do (setf (gethash place *visits*) turn))
  state)

(defun load-game (path)
  "Restore the game saved at PATH into the world built from its script, and describe where the player is."
  (with-open-file (in path)
    (restore-state (read-keyword-data in)))
  (describe-place (here)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("north" "take pass-card" "save checkpoint" "south" "wait" "attack guard"))

(flag :over)

(build-world (check-script (read-script "luna.game")))

(load-game "checkpoint.game")

(play-through '("inventory" "south" "use pass-card on pressure-door" "east" "east"))

(flag :won)

(restore-state '(:version 2 :turn 0))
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

* (play-through '("north" "take pass-card" "save checkpoint" "south" "wait" "attack guard"))
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
Somewhere in the warren, a siren starts and stops.
> take pass-card
Taken.
> save checkpoint
Saved.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
The guard is here.
Exits: north, east, south.
The guard walks south.
> wait
Time passes.
The guard walks in.
> attack guard
The guard is hostile.
The guard seizes you.  Your game is over.
NIL

* (flag :over)
T
T

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (load-game "checkpoint.game")
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the terminal.
Exits: south.
3

* (play-through '("inventory" "south" "use pass-card on pressure-door" "east" "east"))
> inventory
You have the pass-card.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
The guard is here.
Exits: north, east, south.
The guard walks south.
> use pass-card on pressure-door
You unlock the pressure-door.
The guard walks in.
> east
PRESSURE LOCK
A pressure lock between the warren and the Authority's complex.
Exits: west, east.
The lock cycles behind you with a sigh.
> east
COMPUTER ROOM
The computer room, humming.  A voice says: Hello, Man.  I've been waiting for you.
Exits: west.
You made it.  The computer, and the revolution, are yours.
NIL

* (flag :won)
T
T

* (restore-state '(:version 2 :turn 0))
;; Error (SIMPLE-ERROR): This saved game is version 2, and this engine reads version 1.
```

The first game ended badly, with the guard provoked; the second started from the same script, loaded the checkpoint, and carried on from the workshop, with the card in the technician's pocket, the guard partway through his patrol, and the turn count where it was, and this time the player won.  A save from a version 2 engine was refused with a message that says why.

Loading builds the world from the script first, so the save only has to change what's different, and everything the script defines but the save doesn't mention, such as the descriptions, comes from the script.  That makes saves small, and it makes a script fix, such as a better description, show up in old saved games too.

### Your Own Game

Save your game at an interesting moment, play on into trouble, and load the save to try again.  Then change a description in your script, load the save again, and check that the new description appears.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-17-saving/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-19-playing-through/">Next &raquo;</a><li>
</ul>
