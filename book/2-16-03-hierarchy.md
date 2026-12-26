<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Rooms, Items and Characters</li>
</ol>

## Exercise 2.16.3

# Rooms, Items and Characters


A game needs a few kinds of thing, each with what's special about it.  A *place* has exits, each a direction, the place it leads to, and, as Exercise 2.16.8 adds, perhaps a door.  An *item* may or may not be portable.  A *person* has an attitude to the player, which Exercise 2.16.16 uses.  The *player* is a person too, so that anything a person can do, the player can do, and the other way round, which was one of the old engine's goals: characters that can do anything the player can.

The engine's names for these are `place` and `person`, not `room` and `character`, because `room` and `character` are already symbols of the Common Lisp package, and the Standard forbids defining classes with their names.

Add to the end of `engine.lisp`:

```lisp
(defclass place (thing)
  ((exits :initarg :exits :initform '() :accessor exits
          :documentation "A list of (direction place-name) lists, each with a door's name at the end if there's a door."))
  (:documentation "A place the player can be in."))

(defclass item (thing)
  ((portable :initarg :portable :initform t :reader portable-p
             :documentation "True if the item can be carried."))
  (:documentation "An object in the game world."))

(defclass person (thing)
  ((attitude :initarg :attitude :initform 0 :accessor attitude
             :documentation "How the person feels about the player: below 0 hostile, above 0 friendly."))
  (:documentation "A character in the game world."))

(defclass player (person) ()
  (:documentation "The person the player plays."))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(make-instance 'place :name :workshop :description "Benches and tools." :exits '((:south :corridor)))

(make-instance 'item :name :pass-card :description "An Authority pass card." :location :workshop)

(make-instance 'item :name :bench :description "A heavy bench." :location :workshop :portable nil)

(make-instance 'player :name :technician :location :workshop)

(contents (find-thing :workshop))

(mapcar #'portable-p (list (find-thing :pass-card) (find-thing :bench)))

(typep (find-thing :technician) 'person)

(closer-mop:class-precedence-list (find-class 'player))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (make-instance 'place :name :workshop :description "Benches and tools." :exits '((:south :corridor)))
#<PLACE WORKSHOP>

* (make-instance 'item :name :pass-card :description "An Authority pass card." :location :workshop)
#<ITEM PASS-CARD>

* (make-instance 'item :name :bench :description "A heavy bench." :location :workshop :portable nil)
#<ITEM BENCH>

* (make-instance 'player :name :technician :location :workshop)
#<PLAYER TECHNICIAN>

* (contents (find-thing :workshop))
(#<ITEM BENCH> #<ITEM PASS-CARD> #<PLAYER TECHNICIAN>)

* (mapcar #'portable-p (list (find-thing :pass-card) (find-thing :bench)))
(T NIL)

* (typep (find-thing :technician) 'person)
T

* (closer-mop:class-precedence-list (find-class 'player))
(#<STANDARD-CLASS PLAYER> #<STANDARD-CLASS PERSON>
 #<STANDARD-CLASS THING>
 #<STANDARD-CLASS COMMON-LISP:STANDARD-OBJECT>
 #<SB-PCL::SLOT-CLASS SB-PCL::SLOT-OBJECT> #<SB-PCL:SYSTEM-CLASS COMMON-LISP:T>)
```

The workshop holds the card, the bench and the technician, all things, of different classes.  The bench isn't portable, and the technician is a person, because `player` is a subclass of `person`.  The class precedence list shows the whole hierarchy, from `player` through `person` and `thing` to the classes every CLOS object has, which is where methods on `person`, later, will find the player too.

A class for every kind of thing means that a game can add its own kinds, such as a `vending-machine` subclass of `item`, with methods that say what it does, without changing the engine.  That's the payoff of making the engine's concepts first-class.

### Your Own Game

List the kinds of thing your game needs.  Most games need only places, items and people, but if yours has something special, such as a vehicle, a weapon or a talking computer, note it as a subclass of one of these, to be given methods later.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-02-first-class/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-04-commands/">Next &raquo;</a><li>
</ul>
