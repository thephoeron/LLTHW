<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Puzzles and Conditions</li>
</ol>

## Exercise 2.15.13

# Puzzles and Conditions


A locked door and its key are the simplest puzzle, and the engine has them already.  Most puzzles need things that do something particular when they're used, such as a terminal that answers, a lever that opens a hatch, or a vending machine that needs a coin.  A *gadget* is an item with *effects*, things that happen when it's used, written in the script as data; and it may require a *flag*, a fact about the game's progress, to be set before it works.  Effects can say something, move a thing, unlock a door, or set a flag, which is how one puzzle can open the way to another.

`do-effects` carries out a list of effects, and it's the engine's small language of consequences, which the events of the next exercise and the characters of Exercise 2.15.16 use too.  The script gains a `gadget` form, so `build-world` and the lists of kinds both change.

Add to the end of `engine.lisp`:

```lisp
(defun do-effects (effects)
  "Carry out EFFECTS, a plist of :SAY text, :MOVE (thing place), :UNLOCK door and :SET flag, ignoring other keys."
  (loop for (effect argument) on effects by #'cddr
        do (case effect
             (:say (say "~A" argument))
             (:move (move (find-thing (first argument)) (second argument) (find-thing (first argument))))
             (:unlock (setf (locked-p (find-thing argument)) nil))
             (:set (setf (flag argument) t)))))

(defclass gadget (item)
  ((effects :initarg :effects :initform '() :reader effects
            :documentation "What happens when it's used, as for DO-EFFECTS.")
   (requires :initarg :requires :initform nil :reader requires
             :documentation "The name of a flag that must be set for it to work, or NIL."))
  (:default-initargs :portable nil)
  (:documentation "An item that does something when it's used."))

(defmethod use ((actor person) (gadget gadget) target)
  (if (or (null (requires gadget)) (flag (requires gadget)))
      (do-effects (effects gadget))
      (call-next-method)))
```

Replace `*script-kinds*` in `script.lisp` with:

```lisp
(defparameter *script-kinds* '(:game :place :item :gadget :door :person :event :win)
  "The kinds of form a game script may contain.")
```

Replace `*thing-kinds*` in `script.lisp` with:

```lisp
(defparameter *thing-kinds* '(:place :item :gadget :door :person)
  "The kinds of form in a game script that define things.")
```

Replace `build-world` in `script.lisp` with:

```lisp
(defun build-world (forms)
  "Build the world described by the game script FORMS, start a new game in it, and return the game's title."
  (clear-world)
  (let ((game (rest (find :game forms :key #'first))))
    (dolist (form forms)
      (destructuring-bind (kind &rest arguments) form
        (ecase kind
          ((:game :event :win))
          (:place (destructuring-bind (name description &key exits) arguments
                    (make-instance 'place :name name :description description :exits exits)))
          (:item (destructuring-bind (name description &key in (portable t)) arguments
                   (make-instance 'item :name name :description description :location in :portable portable)))
          (:gadget (destructuring-bind (name description &key in effects requires) arguments
                     (make-instance 'gadget :name name :description description :location in
                                            :effects effects :requires requires)))
          (:door (destructuring-bind (name description &key in locked key) arguments
                   (make-instance 'door :name name :description description :location in
                                        :locked locked :key key)))
          (:person (destructuring-bind (name description &key in) arguments
                     (make-instance (if (eq name (getf (rest game) :player)) 'player 'person)
                                    :name name :description description :location in))))))
    (new-game (getf (rest game) :player))
    (first game)))
```

Add to the end of `luna.game`:

```lisp
(gadget terminal "A terminal, connected to the Authority's computer." :in workshop
  :effects (:say "The terminal prints: HELLO, MAN.  THE GUARD AT THE TUBE STATION LIKES TEA." :set warned))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(build-world (check-script (read-script "luna.game")))

(play-through '("north" "take terminal" "use terminal"))

(flag :warned)

(make-instance 'gadget :name :lever :location :workshop :requires :warned
                       :effects '(:say "A hatch opens in the floor." :move (:thermos :workshop)))

(play-through '("use lever" "look"))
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

* (play-through '("north" "take terminal" "use terminal"))
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card, the terminal.
Exits: south.
> take terminal
It won't move.
> use terminal
The terminal prints: HELLO, MAN.  THE GUARD AT THE TUBE STATION LIKES TEA.
NIL

* (flag :warned)
T
T

* (make-instance 'gadget :name :lever :location :workshop :requires :warned
                         :effects '(:say "A hatch opens in the floor." :move (:thermos :workshop)))
#<GADGET LEVER>

* (play-through '("use lever" "look"))
> use lever
A hatch opens in the floor.
> look
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the lever, the pass-card, the terminal, the thermos.
Exits: south.
NIL
```

The terminal couldn't be taken, since gadgets aren't portable by default, but using it gave the player a hint and set the `warned` flag.  The lever, made at the REPL, requires that flag, so it worked, and its effects moved the thermos into the workshop, which `look` then showed.  Before the flag was set, using the lever would have fallen through to the default `use` method, and nothing would have happened.

Effects are data, and `do-effects` interprets them, which keeps puzzles in the script, where the game's author can write them, rather than in methods, which only a programmer can.  A game that needs a gadget the effects can't describe can still define a subclass of `gadget` with its own `use` method, which is the flexibility of first-class concepts again.

### Your Own Game

Add at least one gadget to your script, and a puzzle that uses a flag: a gadget that only works after something else has happened.  Play through it, in both orders, to check that it only works when it should.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-12-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-14-events/">Next &raquo;</a><li>
</ul>
