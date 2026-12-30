<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Playing Through</li>
</ol>

## Exercise 2.16.19

# Playing Through


The game is complete: a script, an engine, characters, events, a goal and saves.  Now play it from beginning to end, as a player would, by the way the author intended, and by the other way the puzzle allows.  A *walkthrough*, the list of commands that wins a game, is also the first test of a game, since a game that can't be won is broken, however good each part of it is.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("look" "north" "examine terminal" "use terminal" "take pass-card" "south"
                "use pass-card on pressure-door" "east" "east"))

(list (flag :won) *turn*)

(build-world (check-script (read-script "luna.game")))

(play-through '("south" "take thermos" "give thermos to guard" "north" "east" "east"))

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

* (play-through '("look" "north" "examine terminal" "use terminal" "take pass-card" "south"
                  "use pass-card on pressure-door" "east" "east"))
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
> examine terminal
A terminal, connected to the Authority's computer.
> use terminal
The terminal prints: HELLO, MAN.  THE GUARD AT THE TUBE STATION LIKES TEA.
> take pass-card
Taken.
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

* (list (flag :won) *turn*)
(T 9)

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (play-through '("south" "take thermos" "give thermos to guard" "north" "east" "east"))
> south
TUBE STATION
The tube station.  The capsules haven't run since the Warden's men took over.
You see the thermos.
The guard is here.
Exits: north.
Somewhere in the warren, a siren starts and stops.
The guard walks north.
> take thermos
Taken.
The guard walks in.
> give thermos to guard
The guard is friendly.
The guard winks, and swipes his own card: the pressure door unlocks.
The guard walks north.
> north
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
The guard is here.
Exits: north, east, south.
The guard walks south.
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

* (list (flag :won) *turn*)
(T 6)
```

The first walkthrough is the straightforward one: the siren sets the scene, the terminal hints at the guard, the card opens the door, and the lock sighs on the way to the computer room.  The second is the kind one: tea for the guard, who opens the door himself, and the game is won in six turns instead of nine.  Along the way, the guard came and went, each time with a line saying so, because his patrol carries on whatever the player does.

Reading a transcript like this is how a game's author finds what the engine can't: a description that's wrong once something has moved, a hint that gives too much away, a puzzle that's solved too easily.  The engine guarantees that the parts fit together; only playing shows whether the game is any fun.

### Your Own Game

Write a walkthrough for your game, the shortest list of commands that wins it, and play it through with `play-through`.  If your game has more than one solution, write a walkthrough for each.  Then give your game to someone else to play, with `play` at the REPL, and watch where they get stuck.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-18-loading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-20-testing/">Next &raquo;</a><li>
</ul>
