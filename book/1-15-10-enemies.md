<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Quick and Dirty AI Enemies</li>
</ol>

## Exercise 1.15.10

# Quick and Dirty AI Enemies

A game is more exciting with enemies that hunt the player.  Real game AI is a large subject, but simple rules can feel surprisingly alive: here, every third turn, each bug that's next to the player moves into the player's location, and every turn, each bug in the player's location attacks.  Firing the rifle kills one bug.  Add the variables to Variables, a new section, Bugs, just before Commands, the `fire` command to the end of Commands, and replace `end-turn`.

### In the File

```lisp
;;; Variables

(defparameter *bugs* (list :tunnels :chamber))

(defparameter *turn* 0)

;;; Bugs

(defun neighbours (place)
  (mapcar #'cdr (location-info place :exits)))

(defun move-bug (place)
  (let ((target (getf *player* :location)))
    (if (member target (neighbours place))
        target
        place)))

(defun bug-attacks ()
  (let ((attackers (count (getf *player* :location) *bugs*)))
    (when (plusp attackers)
      (say "~D bug~:P here!  You take ~:*~D hit~:P.~%" attackers)
      (decf (getf *player* :health) attackers))))

;;; Commands

(define-command fire ()
  (let ((here (getf *player* :location)))
    (if (and (carrying-p "rifle") (member here *bugs*))
        (progn
          (setf *bugs* (remove here *bugs* :count 1))
          (say "Your rifle roars, and the bug crumples.~%"))
        (say "You fire into the empty air.~%"))))

;;; The Game Loop

(defun end-turn ()
  (incf *turn*)
  (when (zerop (mod *turn* 3))
    (setf *bugs* (mapcar #'move-bug *bugs*)))
  (bug-attacks))
```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (in-package :drop)
#<PACKAGE "DROP">

* (neighbours :tunnels)
(:TUNNEL-MOUTH :CHAMBER)

* (move-bug :tunnels)
:TUNNELS

* (setf (getf *player* :location) :tunnel-mouth)
:TUNNEL-MOUTH

* (move-bug :tunnels)
:TUNNEL-MOUTH

* (end-turn)
NIL

* (end-turn)
NIL

* (end-turn)
1 bug here!  You take 1 hit.
2

* *bugs*
(:TUNNEL-MOUTH :CHAMBER)

* (do-command '("fire"))
Your rifle roars, and the bug crumples.
NIL

* (do-command '("fire"))
You fire into the empty air.
NIL

* (do-command '("status"))
Trooper: health 2 of 3.
NIL
```

`*bugs*` is a list of the places where bugs are, one element per bug, so two bugs in the same place appear twice.  `neighbours` lists the places a place's exits lead to.  `move-bug` is the whole AI: if the player is next door, the bug moves in; otherwise it stays where it is.  `end-turn`, which the game loop calls after every command, counts the turns, moves every bug with `mapcar` on every third turn, and then lets `bug-attacks` count the bugs in the player's location, with `count` from Chapter 1.3, and take that much health away.  The `~:P` directive makes `bug` plural when there's more than one, and `~:*` backs up to use the number again for `hit`.

In the transcript, the bug in the tunnels stays put while the player is in the landing zone, and moves up once the player is at the tunnel mouth.  The first two calls to `end-turn` do nothing, and on the third, the bugs move and the one from the tunnels attacks.  `end-turn` returns the value of its last form, which is `NIL` when no bug attacks, and the player's new health when one does.  `fire` kills the bug in the player's location with `remove` and `:count 1`, so only one bug dies even if more are there, and a second shot finds nothing.

Every bug follows the same rules, and the rules don't depend on chance, so the game plays the same way every time, which makes it easy to test.  `random`, from Exercise 1.6.16, would make the bugs less predictable, and the game harder to test.

### Your Own Game

Give your own game an enemy, or some other danger that moves or changes on its own each turn.  Start with a rule as simple as `move-bug`, and play your game to see how it feels before making the rule any cleverer.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-09-people/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-11-winning-losing/">Next &raquo;</a><li>
</ul>
