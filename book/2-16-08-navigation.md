<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Navigation</li>
</ol>

## Exercise 2.16.8

# Navigation


Places have exits, each a direction and the name of the place it leads to, and the player moves with `go north`, or just `north`, or `n`.  An exit can also go through a *door*, a kind of item that may be locked, and names the item that unlocks it; a locked door blocks the exit until the player uses its key on it.  Unlocking is a method on `use`, specialized on two classes at once, an `item` used on a `door`, which is the kind of choice that generic functions with methods on several arguments make easy.

`go-to` moves any person, not just the player, so that characters can walk too, and reports to the player only when it's the player who's blocked.  Moving into a place calls `arrive`, which says where the player has arrived; the next exercise replaces it with a full description.

Add to the end of `engine.lisp`:

```lisp
(defclass door (item)
  ((locked :initarg :locked :initform nil :accessor locked-p :documentation "True if it's locked.")
   (key :initarg :key :initform nil :reader door-key :documentation "The name of the item that unlocks it."))
  (:default-initargs :portable nil)
  (:documentation "A door between two places, which may be locked."))

(defun exit-to (place direction)
  "Return the exit from PLACE in DIRECTION, a list of the direction, the destination and any door, or NIL."
  (find direction (exits place) :key #'first))

(defun go-to (actor direction)
  "Move ACTOR through the exit in DIRECTION, if there is one and it isn't locked; return true if ACTOR moved."
  (destructuring-bind (&optional exit destination door-name) (exit-to (find-thing (location actor)) direction)
    (declare (ignore exit))
    (let ((door (and door-name (find-thing door-name))))
      (cond ((null destination)
             (when (eq actor *player*) (say "You can't go that way."))
             nil)
            ((and door (locked-p door))
             (when (eq actor *player*) (say "The ~(~A~) is locked." (name door)))
             nil)
            (t (move actor destination actor)
               t)))))

(defmethod use ((actor person) (key item) (door door))
  (if (eq (door-key door) (name key))
      (progn (setf (locked-p door) (not (locked-p door)))
             (say "You ~:[lock~;unlock~] the ~(~A~)." (not (locked-p door)) (name door)))
      (call-next-method)))

(defun arrive ()
  "Tell the player where they've arrived."
  (say "You're in the ~(~A~)." (name (here))))

(make-command :go '(:walk) "Go in a direction."
              (lambda (&optional direction &rest more)
                (declare (ignore more))
                (when (go-to *player* direction) (arrive))))

(dolist (direction '(:north :south :east :west :up :down))
  (let ((direction direction))
    (make-command direction (list (intern (subseq (string direction) 0 1) :keyword))
                  (format nil "Go ~(~A~)." direction)
                  (lambda (&rest words)
                    (declare (ignore words))
                    (when (go-to *player* direction) (arrive))))))

(make-command :use '(:unlock) "Use something, on something else if you like."
              (lambda (&optional word target &rest more)
                (declare (ignore more))
                (let ((thing (thing-or-complain word)))
                  (when thing
                    (use *player* thing (and target (thing-or-complain target)))))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-instance 'place :name :corridor :exits '((:north :workshop) (:east :pressure-lock :pressure-door)))

(make-instance 'place :name :workshop :exits '((:south :corridor)))

(make-instance 'place :name :pressure-lock :exits '((:west :corridor :pressure-door)))

(make-instance 'door :name :pressure-door :location :corridor :locked t :key :pass-card)

(make-instance 'item :name :pass-card :location :workshop)

(make-instance 'item :name :spanner :location :workshop)

(make-instance 'player :name :technician :location :corridor)

(new-game :technician)

(play-through '("east" "n" "take pass-card" "take spanner" "s" "use spanner on pressure-door"
                "use pass-card on pressure-door" "go east" "west" "up"))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-instance 'place :name :corridor :exits '((:north :workshop) (:east :pressure-lock :pressure-door)))
#<PLACE CORRIDOR>

* (make-instance 'place :name :workshop :exits '((:south :corridor)))
#<PLACE WORKSHOP>

* (make-instance 'place :name :pressure-lock :exits '((:west :corridor :pressure-door)))
#<PLACE PRESSURE-LOCK>

* (make-instance 'door :name :pressure-door :location :corridor :locked t :key :pass-card)
#<DOOR PRESSURE-DOOR>

* (make-instance 'item :name :pass-card :location :workshop)
#<ITEM PASS-CARD>

* (make-instance 'item :name :spanner :location :workshop)
#<ITEM SPANNER>

* (make-instance 'player :name :technician :location :corridor)
#<PLAYER TECHNICIAN>

* (new-game :technician)
#<HASH-TABLE :TEST EQL :COUNT 0 {1202849473}>

* (play-through '("east" "n" "take pass-card" "take spanner" "s" "use spanner on pressure-door"
                  "use pass-card on pressure-door" "go east" "west" "up"))
> east
The pressure-door is locked.
> n
You're in the workshop.
> take pass-card
Taken.
> take spanner
Taken.
> s
You're in the corridor.
> use spanner on pressure-door
Nothing happens.
> use pass-card on pressure-door
You unlock the pressure-door.
> go east
You're in the pressure-lock.
> west
You're in the corridor.
> up
You can't go that way.
NIL
```

The pressure door blocked the way east until the technician fetched the pass card and used it on the door.  The spanner wasn't the door's key, so `use` with the spanner and the door found the door method, which saw the wrong key and called the next method, the default, where nothing happens.  With the door unlocked, the exit east worked both ways, through the same door, and the exit up didn't exist.

Each direction is a command of its own, made in a loop, with its first letter as a synonym; the `let` inside the loop gives each command's closure its own direction, as in Exercise 1.10.8.  The door is an item, so it sits in a place, and can be examined, but it isn't portable, by its `:default-initargs`.

### Your Own Game

Make your game's map at the REPL, its places and the exits between them, with any locked doors and their keys, and walk around it with `play-through`.  Check that every exit leads where you meant, and that there's a way back from everywhere you can go, unless you mean there not to be.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-07-world/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-09-describing/">Next &raquo;</a><li>
</ul>
