<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Describing the World</li>
</ol>

## Exercise 2.16.9

# Describing the World


A place's description shouldn't be a fixed paragraph, because the place changes: items are taken and dropped, people come and go.  So the engine describes a place from what's in it now: its name and its own description, then the items there, the people other than the player, and the exits.  It also remembers when the player last saw each place, in `*visits*`, and tells them what others have changed there since, from the record of moves that `move` keeps, which is the old engine's goal of telling the player about changes made by others, distinguished from their own.

`arrive` now describes the place in full, and `look` describes it again on request.

Add to the end of `engine.lisp`:

```lisp
(defun changes-since (place turn)
  "Return the moves of things into or out of PLACE, by someone other than the player, since TURN, oldest first."
  (reverse (remove-if-not (lambda (change)
                            (destructuring-bind (when thing from to actor) change
                              (and (> when turn)
                                   (not (eq actor (name *player*)))
                                   (not (eq thing actor))
                                   (or (eq from (name place)) (eq to (name place))))))
                          *changes*)))

(defun describe-place (place)
  "Tell the player what's in PLACE, and what others have changed there since their last visit."
  (say "~:@(~A~)" (substitute #\Space #\- (string (name place))))
  (say "~A" (description place))
  (let ((last (gethash (name place) *visits*)))
    (when last
      (dolist (change (changes-since place last))
        (destructuring-bind (when thing from to actor) change
          (declare (ignore when from))
          (say "Since you were last here, the ~(~A~) ~:[took~;brought~] the ~(~A~)."
               actor (eq to (name place)) thing)))))
  (let ((items (remove-if-not (lambda (thing) (typep thing 'item)) (contents place)))
        (people (remove *player* (remove-if-not (lambda (thing) (typep thing 'person)) (contents place)))))
    (when items
      (say "You see ~{the ~(~A~)~^, ~}." (mapcar #'name items)))
    (when people
      (say "~{The ~(~A~)~^, ~} ~:[is~;are~] here." (mapcar #'name people) (rest people))))
  (when (exits place)
    (say "Exits: ~{~(~A~)~^, ~}." (mapcar #'first (exits place))))
  (setf (gethash (name place) *visits*) *turn*))

(make-command :look '(:l) "Describe where you are."
              (lambda (&rest words)
                (declare (ignore words))
                (describe-place (here))))
```

Replace `arrive` in `engine.lisp` with:

```lisp
(defun arrive ()
  "Describe the place the player has arrived in."
  (describe-place (here)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-instance 'place :name :corridor :description "A dim corridor in the warren." :exits '((:north :workshop)))

(make-instance 'place :name :workshop :description "Benches and tools." :exits '((:south :corridor)))

(make-instance 'item :name :pass-card :location :workshop)

(make-instance 'item :name :thermos :location :corridor)

(make-instance 'person :name :mechanic :location :workshop)

(make-instance 'player :name :technician :location :corridor)

(new-game :technician)

(play-through '("look" "north"))

(move (find-thing :thermos) :mechanic (find-thing :mechanic))

(move (find-thing :mechanic) :corridor (find-thing :mechanic))

(play-through '("take pass-card" "south"))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-instance 'place :name :corridor :description "A dim corridor in the warren." :exits '((:north :workshop)))
#<PLACE CORRIDOR>

* (make-instance 'place :name :workshop :description "Benches and tools." :exits '((:south :corridor)))
#<PLACE WORKSHOP>

* (make-instance 'item :name :pass-card :location :workshop)
#<ITEM PASS-CARD>

* (make-instance 'item :name :thermos :location :corridor)
#<ITEM THERMOS>

* (make-instance 'person :name :mechanic :location :workshop)
#<PERSON MECHANIC>

* (make-instance 'player :name :technician :location :corridor)
#<PLAYER TECHNICIAN>

* (new-game :technician)
#<HASH-TABLE :TEST EQL :COUNT 0 {1203A3AE93}>

* (play-through '("look" "north"))
> look
CORRIDOR
A dim corridor in the warren.
You see the thermos.
Exits: north.
> north
WORKSHOP
Benches and tools.
You see the pass-card.
The mechanic is here.
Exits: south.
NIL

* (move (find-thing :thermos) :mechanic (find-thing :mechanic))
:MECHANIC

* (move (find-thing :mechanic) :corridor (find-thing :mechanic))
:CORRIDOR

* (play-through '("take pass-card" "south"))
> take pass-card
Taken.
> south
CORRIDOR
A dim corridor in the warren.
Since you were last here, the mechanic took the thermos.
The mechanic is here.
Exits: north.
NIL
```

The first look at the corridor showed the thermos; in the workshop, the card and the mechanic.  Then, behind the player's back, the mechanic took the thermos and walked into the corridor.  When the player came back, the corridor's description said what had changed since their last visit, and who changed it, and the mechanic was there; the card the player took didn't count as a change, since the player made it.  The place's name is printed in capitals, with the hyphens of longer names as spaces, as the old games did.

Everything here is computed: no description mentions the thermos or the mechanic, and a script never has to say what a place looks like with or without them.  That's the old engine's goal of a world built dynamically from its contents, and it's why a game's places only need a sentence or two of description each.

### Your Own Game

Give each of your places a short description that's true whatever is in it, since the engine lists the items and people itself.  Then play through your map, and move something behind your back with `move`, to see the change reported.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-08-navigation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-10-script/">Next &raquo;</a><li>
</ul>
