<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Attitudes</li>
</ol>

## Exercise 2.16.16

# Attitudes


A character whose behaviour never changes is a moving obstacle.  The old engine wanted characters that respond to how they're treated, and every person already has an attitude, a number: below zero, hostile; above zero, friendly.  Three commands now change it: talking to a character changes nothing but tells the player how it feels, giving it something raises its attitude by two, and attacking it lowers it by three.  The first time a character becomes friendly, it carries out its `friendly` effects, from the script, which is how a guard can become a way through a puzzle.

`react` is a generic function on the character and the deed, like the actions of Exercise 2.16.6, so a game can give a character its own reactions, such as one that can't be bribed.

Add to the end of `engine.lisp`:

```lisp
(defgeneric react (npc deed)
  (:documentation "Change NPC's attitude to the player for DEED, :TALK, :GIVE or :ATTACK, and say how it responds."))

(defmethod react ((npc npc) deed)
  (let ((was-friendly (> (attitude npc) 0)))
    (incf (attitude npc) (ecase deed (:talk 0) (:give 2) (:attack -3)))
    (say "The ~(~A~) ~A." (name npc)
         (cond ((> (attitude npc) 0) "is friendly")
               ((< (attitude npc) 0) "is hostile")
               (t "doesn't trust you yet")))
    (when (and (> (attitude npc) 0) (not was-friendly) (friendly npc))
      (do-effects (shiftf (friendly npc) '())))))

(make-command :talk '(:greet) "Talk to someone."
              (lambda (&optional word &rest more)
                (declare (ignore more))
                (let ((person (thing-or-complain word)))
                  (when (typep person 'npc) (react person :talk)))))

(make-command :give '() "Give something to someone."
              (lambda (&optional word target &rest more)
                (declare (ignore more))
                (let ((thing (thing-or-complain word))
                      (person (and target (thing-or-complain target))))
                  (when (and thing (typep person 'npc) (eq (location thing) (name *player*)))
                    (move thing (name person) *player*)
                    (react person :give)))))

(make-command :attack '(:hit) "Attack someone."
              (lambda (&optional word &rest more)
                (declare (ignore more))
                (let ((person (thing-or-complain word)))
                  (when (typep person 'npc) (react person :attack)))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("south" "take thermos" "talk guard" "wait" "give thermos to guard" "north" "east" "east"))

(list (flag :won) (attitude (find-thing :guard)) (location (find-thing :thermos)))

(build-world (check-script (read-script "luna.game")))

(play-through '("south" "take thermos" "attack guard" "north"))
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

* (play-through '("south" "take thermos" "talk guard" "wait" "give thermos to guard" "north" "east" "east"))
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
> talk guard
The guard doesn't trust you yet.
The guard walks north.
> wait
Time passes.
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

* (list (flag :won) (attitude (find-thing :guard)) (location (find-thing :thermos)))
(T 2 :GUARD)

* (build-world (check-script (read-script "luna.game")))
"The Warrens of Luna"

* (play-through '("south" "take thermos" "attack guard" "north"))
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
> attack guard
The guard is hostile.
The guard seizes you.  Your game is over.
NIL
```

The guard's patrol takes him away every other turn, so the technician had to time things: the guard was there after the thermos was taken, and again after a turn of waiting.  He didn't trust the technician yet, but a thermos of hot tea made him friendly, and his friendly effects unlocked the pressure door, which gave a second way to the computer room, without the pass card.  The thermos went to the guard, from the player.  In the second game, attacking the guard made him hostile, and he caught the player on his turn, before the player could get away.

Two solutions to one puzzle is what the old engine meant by rewarding curiosity: a player who explores the tube station, and treats the guard kindly, finds a way that a player who only looks for keys doesn't.  The terminal's hint, from Exercise 2.16.13, points to it.

### Your Own Game

Give one of your characters `friendly` effects that help the player, and make sure there's a way to make them friendly.  Try attacking them too, and check that a hostile character is a real danger, but one the player can avoid.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-15-characters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-17-saving/">Next &raquo;</a><li>
</ul>
