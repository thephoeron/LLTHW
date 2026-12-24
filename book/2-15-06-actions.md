<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Actions as Generic Functions</li>
</ol>

## Exercise 2.15.6

# Actions as Generic Functions


What happens when the player takes something depends on what it is: an item is taken, a bench won't move, and a person can't be taken at all.  In Chapter 1.15, a command's function had to check all of that itself.  Here, each action is a generic function of the person doing it and the things involved, with methods on their classes, from Chapter 2.5, so the engine supplies sensible behaviour for its own classes, and a game adds methods for its own.  `use` takes two things, the thing used and what it's used on, and chooses its method by the classes of both, which Exercise 2.15.8 uses to unlock doors with keys.

The game's state also starts here: `*player*`, the turn count, and a record of every move of every thing, with who moved it, which Exercise 2.15.9 uses to tell the player what changed.  `say` prints a line for the player, and the first commands, `examine`, `take`, `drop` and `inventory`, call the actions on things the player can reach.

Add to the end of `engine.lisp`:

```lisp
(defvar *player* nil
  "The player's character.")

(defvar *turn* 0
  "How many commands the player has given.")

(defvar *changes* '()
  "Every move of a thing, newest first, as (turn thing from to actor) lists.")

(defun say (control &rest arguments)
  "Print a line made from CONTROL and ARGUMENTS for the player."
  (format t "~&~?~%" control arguments))

(defun here ()
  "Return the place the player is in."
  (find-thing (location *player*)))

(defun move (thing destination actor)
  "Move THING to the place or person called DESTINATION, recording that ACTOR moved it."
  (push (list *turn* (name thing) (location thing) destination (name actor)) *changes*)
  (setf (location thing) destination))

(defun reachable (name)
  "Return the thing called NAME if the player can reach it, here or carried, or NIL."
  (let ((thing (find-thing name)))
    (and thing (member (location thing) (list (location *player*) (name *player*))) thing)))

(defun thing-or-complain (word)
  "Return the thing called WORD that the player can reach, or say there's none and return NIL."
  (or (and word (reachable word))
      (progn (say "You don't see ~:[that~;the ~(~:*~A~)~] here." word)
             nil)))

(defgeneric take (actor thing)
  (:documentation "Have ACTOR take THING."))

(defmethod take ((actor person) (thing thing))
  (say "You can't take that."))

(defmethod take ((actor person) (thing item))
  (if (portable-p thing)
      (progn (move thing (name actor) actor) (say "Taken."))
      (say "It won't move.")))

(defgeneric drop (actor thing)
  (:documentation "Have ACTOR drop THING where they are."))

(defmethod drop ((actor person) (thing thing))
  (if (eq (location thing) (name actor))
      (progn (move thing (location actor) actor) (say "Dropped."))
      (say "You don't have that.")))

(defgeneric use (actor thing target)
  (:documentation "Have ACTOR use THING, on TARGET if it's not NIL."))

(defmethod use ((actor person) thing target)
  (say "Nothing happens."))

(make-command :examine '(:x :read) "Look closely at something."
              (lambda (&optional word &rest more)
                (declare (ignore more))
                (let ((thing (thing-or-complain word)))
                  (when thing (say "~A" (description thing))))))

(make-command :take '(:get) "Pick something up."
              (lambda (&optional word &rest more)
                (declare (ignore more))
                (let ((thing (thing-or-complain word)))
                  (when thing (take *player* thing)))))

(make-command :drop '() "Put something down."
              (lambda (&optional word &rest more)
                (declare (ignore more))
                (let ((thing (thing-or-complain word)))
                  (when thing (drop *player* thing)))))

(make-command :inventory '(:i) "List what you're carrying."
              (lambda (&rest words)
                (declare (ignore words))
                (let ((carried (contents *player*)))
                  (if carried
                      (say "You have ~{the ~(~A~)~^, ~}." (mapcar #'name carried))
                      (say "You aren't carrying anything.")))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-instance 'place :name :workshop :description "Benches and tools.")

(make-instance 'item :name :pass-card :description "An Authority pass card, a little bent." :location :workshop)

(make-instance 'item :name :bench :description "A heavy bench." :location :workshop :portable nil)

(make-instance 'person :name :mechanic :location :workshop)

(setf *player* (make-instance 'player :name :technician :location :workshop))

(funcall (find-command :examine) :pass-card)

(funcall (find-command :take) :pass-card)

(funcall (find-command :take) :bench)

(funcall (find-command :get) :mechanic)

(funcall (find-command :i))

(funcall (find-command :take) :thermos)

*changes*
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-instance 'place :name :workshop :description "Benches and tools.")
#<PLACE WORKSHOP>

* (make-instance 'item :name :pass-card :description "An Authority pass card, a little bent." :location :workshop)
#<ITEM PASS-CARD>

* (make-instance 'item :name :bench :description "A heavy bench." :location :workshop :portable nil)
#<ITEM BENCH>

* (make-instance 'person :name :mechanic :location :workshop)
#<PERSON MECHANIC>

* (setf *player* (make-instance 'player :name :technician :location :workshop))
#<PLAYER TECHNICIAN>

* (funcall (find-command :examine) :pass-card)
An Authority pass card, a little bent.
NIL

* (funcall (find-command :take) :pass-card)
Taken.
NIL

* (funcall (find-command :take) :bench)
It won't move.
NIL

* (funcall (find-command :get) :mechanic)
You can't take that.
NIL

* (funcall (find-command :i))
You have the pass-card.
NIL

* (funcall (find-command :take) :thermos)
You don't see the thermos here.
NIL

* *changes*
((0 :PASS-CARD :WORKSHOP :TECHNICIAN :TECHNICIAN))
```

Each `take` found a different method: the card, a portable item, was taken; the bench, an item that isn't portable, wouldn't move; and the mechanic, a person, fell through to the most general method, on `thing`.  The thermos isn't anywhere the player can reach, so the command complained before any action was called.  The one move was recorded, on turn 0, with the card going from the workshop to the technician, moved by the technician.

The commands call the actions on `*player*`, but the actions themselves take any person as their actor, which is what will let other characters take, drop and use things too, with the same methods, in Exercise 2.15.15.

### Your Own Game

Think about which of your game's things need their own behaviour for these actions, such as an item that's too hot to take, or something that does a trick when used.  Each will be a subclass with a method on `take`, `drop` or `use`; note them for when you write your script.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-05-parser/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-07-world/">Next &raquo;</a><li>
</ul>
