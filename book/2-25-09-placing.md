<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Placing Things</li>
</ol>

## Exercise 2.25.9

# Placing Things


The engine says what's in a place; the front end has to say where.  Each thing gets a free tile, a floor tile at least one tile in from the walls, chosen by its name the same way the layout was: the name's seed picks a starting tile from the list of free ones, and if another thing has already taken that tile, the next free one along.  The things come from the engine's `contents`, in alphabetical order, so the same things in the same place always land on the same tiles, and a thing that's taken away leaves the others where they were, unless one of them had been pushed along by it.

A layout's *spots* are an alist of each thing's name and its tile, which is all the drawing and the physics need: the things themselves stay in the engine, and are looked up by name when they're needed.

Add to the end of `rooms.lisp`:

```lisp
(defun free-tiles (room)
  "Return the floor tiles of ROOM, away from the walls, as a list of (column row), in order."
  (loop for row from 2 below (- *rows* 2)
        append (loop for column from 2 below (- *columns* 2)
                     when (eq (aref (layout-tiles room) row column) :floor)
                       collect (list column row))))

(defun place-things (room things)
  "Put each of THINGS on a free tile of ROOM, chosen from its name, and return ROOM."
  (let* ((free (free-tiles room))
         (taken '()))
    (setf (layout-spots room)
          (loop for thing in things
                for start = (mod (name-seed (name thing)) (length free))
                for tile = (loop for index from start
                                 for candidate = (nth (mod index (length free)) free)
                                 unless (member candidate taken :test #'equal)
                                   return candidate)
                do (push tile taken)
                collect (cons (name thing) tile))))
  room)
```

### In the REPL

```lisp
(ql:quickload '("closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(load "rooms.lisp")

(build-world (check-script (read-script "../engine/luna.game")))

(length (free-tiles (lay-out (find-thing :workshop))))

(layout-spots (place-things (lay-out (find-thing :workshop)) (contents (find-thing :workshop))))

(layout-spots (place-things (lay-out (find-thing :tube-station)) (contents (find-thing :tube-station))))

(perform "south")

(layout-spots (place-things (lay-out (here)) (remove *player* (contents (here)))))

(perform "take thermos")

(layout-spots (place-things (lay-out (here)) (remove *player* (contents (here)))))
```

### What You Should See

```lisp
* (ql:quickload '("closer-mop" "cl-isaac") :silent t)
("closer-mop" "cl-isaac")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (load "rooms.lisp")
T

* (build-world (check-script (read-script "../engine/luna.game")))
"The Warrens of Luna"

* (length (free-tiles (lay-out (find-thing :workshop))))
137

* (layout-spots (place-things (lay-out (find-thing :workshop)) (contents (find-thing :workshop))))
((:PASS-CARD 13 2) (:TERMINAL 17 6))

* (layout-spots (place-things (lay-out (find-thing :tube-station)) (contents (find-thing :tube-station))))
((:GUARD 6 8) (:THERMOS 8 8))

* (perform "south")
TUBE STATION
The tube station.  The capsules haven't run since the Warden's men took over.
You see the thermos.
The guard is here.
Exits: north.
Somewhere in the warren, a siren starts and stops.
The guard walks north.
(RUN-EVENTS NPC-TURNS CHECK-GOAL)

* (layout-spots (place-things (lay-out (here)) (remove *player* (contents (here)))))
((:THERMOS 8 8))

* (perform "take thermos")
Taken.
The guard walks in.
(RUN-EVENTS NPC-TURNS CHECK-GOAL)

* (layout-spots (place-things (lay-out (here)) (remove *player* (contents (here)))))
((:GUARD 6 8))
```

The workshop has well over a hundred free tiles, and its two things, the pass card and the terminal, each got one.  The tube station has the thermos and the guard.  After walking south, as the engine's own command, the player is there too, and is left out of the spots, since the player is drawn by the front end where their body is, not on a spot; and the guard walked out north, on his patrol, so only the thermos had a spot.  Taking the thermos, through the engine, took it off the floor, into the player's contents, and the guard walked back in, to the same tile as before.

Nothing in the engine changed for any of this.  The front end asks the engine what's where, with the functions Chapter 2.16 wrote for its own descriptions, and draws its own conclusions.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-08-rooms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-10-physics/">Next &raquo;</a><li>
</ul>
