<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Saving Games</li>
</ol>

## Exercise 2.15.17

# Saving Games


Players need to stop and come back, and to go back to before they were caught.  A saved game holds the *state* of a game in progress, not the game itself: the script already describes the world as it starts, so a save only needs what has changed since, which is where every thing is, which doors are locked, how each character feels and where it is on its route, the flags, the turn, and when the player last saw each place.  That's the persistence of Chapter 2.12, and its lessons apply: store data, not objects, as names and numbers, written as readable text, with a version number, so that a later engine can tell an old save from a new one.

`game-state` collects the state as a plist, sorted so that the same state always prints the same way, and `save-game` prints it with `with-standard-io-syntax`, pretty-printed so that a person can read it.  Every flag's name is a keyword or a list, and every value a keyword, a number or a list, all of which print readably.

Add to the end of `engine.lisp`:

```lisp
(defparameter *save-version* 1
  "The version of the saved game format this engine writes.")

(defun game-state ()
  "Return the state of the game in progress as a plist of readable data."
  (list :version *save-version*
        :turn *turn*
        :things (sort (loop for thing being the hash-values of *things*
                            collect (append (list (name thing) (location thing))
                                            (when (typep thing 'door)
                                              (list :locked (locked-p thing)))
                                            (when (typep thing 'npc)
                                              (list :attitude (attitude thing) :route (route thing)
                                                    :friendly (friendly thing)))))
                      #'string< :key #'first)
        :flags (sort (loop for name being the hash-keys of *flags* using (hash-value value)
                           collect (list name value))
                     #'string< :key (lambda (entry) (princ-to-string (first entry))))
        :visits (sort (loop for place being the hash-keys of *visits* using (hash-value turn)
                            collect (list place turn))
                      #'string< :key #'first)))

(defun save-game (path)
  "Write the game in progress to the file at PATH, as text, and return PATH."
  (with-open-file (out path :direction :output :if-exists :supersede)
    (with-standard-io-syntax
      (let ((*print-pretty* t))
        (print (game-state) out))))
  path)

(make-command :save '() "Save the game, to the file saved.game, or to the name you give."
              (lambda (&optional name &rest more)
                (declare (ignore more))
                (save-game (format nil "~(~A~).game" (or name :saved)))
                (say "Saved.")))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("north" "take pass-card" "save"))

(with-open-file (in "saved.game")
  (loop for line = (read-line in nil) while line collect line))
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

* (play-through '("north" "take pass-card" "save"))
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
Somewhere in the warren, a siren starts and stops.
> take pass-card
Taken.
> save
Saved.
NIL

* (with-open-file (in "saved.game")
    (loop for line = (read-line in nil) while line collect line))
("" "(:VERSION 1 :TURN 3 :THINGS" " ((:COMPUTER-ROOM NIL) (:CORRIDOR NIL)"
 "  (:GUARD :TUBE-STATION :ATTITUDE 0 :ROUTE (:NORTH :SOUTH) :FRIENDLY"
 "   (:SAY \"The guard winks, and swipes his own card: the pressure door unlocks.\""
 "    :UNLOCK :PRESSURE-DOOR))"
 "  (:PASS-CARD :TECHNICIAN) (:PRESSURE-DOOR :CORRIDOR :LOCKED :T)"
 "  (:PRESSURE-LOCK NIL) (:TECHNICIAN :WORKSHOP) (:TERMINAL :WORKSHOP)"
 "  (:THERMOS :TUBE-STATION) (:TUBE-STATION NIL) (:WORKSHOP NIL))"
 " :FLAGS (((:EVENT 1) T)) :VISITS ((:WORKSHOP 1))) ")
```

The saved game is a plist, as a person can read it: the version, the turn, then every thing's name and location, with a door's lock and a character's attitude, route and unused friendly effects; then the flags, here the first event, which has happened, and the turn on which the player last saw the workshop.  The pass card is with the technician, and the guard is at the tube station, part way through his route, which starts with `north`, his next step.

Nothing in the file is an object; everything is a keyword, a number, a string or a list of them, so it can be read back by any Lisp, and edited by hand if need be.  The `save` command takes an optional name, so a player can keep several saves; `(format nil "~(~A~).game" ...)` makes the file name from it.

### Your Own Game

Play part of your game, save it, and read the file.  Check that everything that has changed is in it, and that nothing in it would mean something different if the script changed slightly, such as the position of a thing in a list; names are what make a save survive small changes to its script.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-16-attitudes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-18-loading/">Next &raquo;</a><li>
</ul>
