<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Winning and Losing</li>
</ol>

## Exercise 1.15.11

# Winning and Losing

A game needs an ending.  `game-over`, which the game loop calls after every turn, has been a stub since Exercise 1.15.2; now it checks whether the player has lost all their health or completed the mission, prints the ending, and returns `:lost` or `:won`, which ends the loop.  The flare's use completes the mission, but only on the ridge, with Lind.  Replace the flare's use in Commands and `game-over` in The Game Loop.

### In the File

```lisp
;;; Commands

(setf (gethash "flare" *item-uses*)
      (lambda ()
        (cond ((not (eq (getf *player* :location) :ridge))
               (say "The sky is hidden here.  You need somewhere open.~%"))
              ((not (eq (funcall (find-person "Lind") :place) :player))
               (say "Not yet.  The shuttle won't wait for you if Lind isn't with you.~%"))
              (t
               (setf (getf *player* :rescued) t)
               (say "The flare bursts red overhead, and the shuttle drops out of the clouds.~%")))))

;;; The Game Loop

(defun game-over ()
  (cond ((<= (getf *player* :health) 0)
         (say "The bugs close in.  Your mission ends here.~%")
         :lost)
        ((getf *player* :rescued)
         (say "The shuttle lifts you and Lind into the sky.  Mission complete!~%")
         :won)))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (in-package :drop)
#<PACKAGE "DROP">

* (play)

+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+

Kerrow was a quiet mining world, until the bugs came up out of
the ground.  Two hours ago, Corporal Tamsin Lind's suit beacon went
silent near a hive entrance, and Sergeant Ruth Okafor volunteered the
two of you to bring her back.  Find Lind, patch her up, and get her to
the ridge, where a flare will bring the shuttle down.  And watch out
for bugs.

What's your name, trooper? Morrow
Good luck, Morrow.

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
> look

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
You see: medkit.
Here: Okafor.
> take medkit
You take the medkit.
> talk okafor
Okafor says, "Lind's beacon went quiet near a tunnel, east of here."
> go east

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
> take flare
You take the flare.
> go east

== Tunnel Mouth ==
A ragged hole in the canyon floor breathes warm, sour air.
Lind's beacon last called from somewhere below.
Exits: west, down.
1 bug here!  You take 1 hit.
> fire
Your rifle roars, and the bug crumples.
> go down

== Tunnels ==
Narrow passages, slick with resin, branch off into the dark.
Your suit lamp barely reaches the walls.
Exits: up, east.
> go east

== Hive Chamber ==
A vaulted chamber walled with waxy cells.  The floor is
scored where something heavy was dragged in.
Exits: west.
1 bug here!  You take 1 hit.
> fire
Your rifle roars, and the bug crumples.
> talk lind
Lind says, "You came.  My leg's torn up... tell me you brought a medkit."
> use medkit
You seal Lind's wound.  She gets to her feet, leaning on you.
> talk lind
Lind says, "Thanks.  Now get us out of here."
> go west

== Tunnels ==
Narrow passages, slick with resin, branch off into the dark.
Your suit lamp barely reaches the walls.
Exits: up, east.
> go up

== Tunnel Mouth ==
A ragged hole in the canyon floor breathes warm, sour air.
Lind's beacon last called from somewhere below.
Exits: west, down.
> go west

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
> go west

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
> go north

== The Ridge ==
A bare spine of rock above the plain, with a clear view of
the sky.  If the shuttle comes down anywhere, it'll be here.
Exits: south.
> use flare
The flare bursts red overhead, and the shuttle drops out of the clouds.
The shuttle lifts you and Lind into the sky.  Mission complete!
:WON

* (load "drop.lisp")
T

* (play)

+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+

Kerrow was a quiet mining world, until the bugs came up out of
the ground.  Two hours ago, Corporal Tamsin Lind's suit beacon went
silent near a hive entrance, and Sergeant Ruth Okafor volunteered the
two of you to bring her back.  Find Lind, patch her up, and get her to
the ridge, where a flare will bring the shuttle down.  And watch out
for bugs.

What's your name, trooper? Morrow
Good luck, Morrow.

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
> go east

== Dry Canyon ==
Steep red walls close in on either side.  The ground is
churned with the tracks of many legs.
Exits: west, east.
> go east

== Tunnel Mouth ==
A ragged hole in the canyon floor breathes warm, sour air.
Lind's beacon last called from somewhere below.
Exits: west, down.
> go down

== Tunnels ==
Narrow passages, slick with resin, branch off into the dark.
Your suit lamp barely reaches the walls.
Exits: up, east.
2 bugs here!  You take 2 hits.
> look

== Tunnels ==
Narrow passages, slick with resin, branch off into the dark.
Your suit lamp barely reaches the walls.
Exits: up, east.
2 bugs here!  You take 2 hits.
The bugs close in.  Your mission ends here.
:LOST
```

The new flare use rules out two problems, one `cond` clause each: that the player isn't on the ridge, and that Lind isn't travelling with them.  Only then does it set `:rescued` in the player's plist.  `getf` returns `NIL` for a property that isn't there, so `:rescued` doesn't need to be in `*player*` from the start.

`game-over` returns `:lost` when the player's health has run out, `:won` when they've been rescued, and `NIL` otherwise, because a `cond` with no true clause returns `NIL`.  A `cond` clause can hold as many forms as you like, so there's no need for `progn`.  The order of the clauses matters: a player who fires the flare and loses their last point of health on the same turn has lost.  The game loop returns whatever it returns, the moment it isn't `NIL`.  Because the loop asks after every turn, an ending can come from anywhere in the game---a bug's attack, or a flare---without any of those parts knowing about the loop.

The first game in the transcript is a complete playthrough.  The bug from the tunnels climbs out to meet the player at the tunnel mouth, the second bug waits in the hive chamber, and the player shoots both, rescues Lind, and walks her back to the ridge, with one point of health to spare.  Then the file is loaded again, which resets every variable, and the second game goes badly: by the time the player reaches the tunnels, both bugs are there.  Notice that `look` takes a turn, like any other command, so the bugs attack again, and the game is lost.

Play the game yourself a few times.  Try different routes, and see whether you can win with more health to spare.

### Your Own Game

Decide how your own game is won and how it's lost, and write your `game-over`.  Then play your game from beginning to end, both ways---and ask someone else to play it, too, since nobody tests a game as well as a player who didn't write it.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-10-enemies/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-12-running/">Next &raquo;</a><li>
</ul>
