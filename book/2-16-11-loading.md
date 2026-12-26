<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Loading a Script</li>
</ol>

## Exercise 2.16.11

# Loading a Script


Reading a script and building its world are two steps, in a new file, `script.lisp`, which builds on `engine.lisp`.  `read-script` reads every form of a script, as the last exercise's REPL did.  `build-world` clears the world, makes an instance of the right class for each form, with the form's options as initargs, and starts a new game as the script's player.  Forms the engine doesn't handle yet, events and the goal, are skipped for now, and Exercise 2.16.14 adds them.

Each kind of form is destructured with `destructuring-bind`, from Chapter 1.9, using a lambda list with `&key`, so a script's options are checked as they're taken apart: an option that a form doesn't accept is an error, at the moment the world is built.

Reading needs care with one symbol.  In the keyword package, `nil` is read as `:nil`, a keyword like any other, and so true, which would make `:portable nil` mean the opposite of what it says.  `read-keyword-data`, which saved games will use too, so it goes in `engine.lisp`, reads a form safely, as keywords, and then turns `:nil` back into `nil`, everywhere in the form.

Add to the end of `engine.lisp`:

```lisp
(defun denil (tree)
  "Return TREE with the keyword :NIL replaced by NIL everywhere."
  (cond ((eq tree :nil) nil)
        ((consp tree) (cons (denil (car tree)) (denil (cdr tree))))
        (t tree)))

(defun read-keyword-data (stream)
  "Read one form from STREAM as data, with standard syntax, without evaluating anything, with every symbol
a keyword except NIL; return STREAM itself at the end of the file."
  (with-standard-io-syntax
    (let ((*read-eval* nil)
          (*package* (find-package :keyword)))
      (denil (read stream nil stream)))))
```

Create `script.lisp`:

```lisp
;;;; script.lisp --- game scripts: reading, checking and building the world

(defun read-script (path)
  "Return the forms of the game script at PATH, read as data, with every symbol a keyword except NIL."
  (with-open-file (in path)
    (loop for form = (read-keyword-data in)
          until (eq form in)
          collect form)))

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
          (:door (destructuring-bind (name description &key in locked key) arguments
                   (make-instance 'door :name name :description description :location in
                                        :locked locked :key key)))
          (:person (destructuring-bind (name description &key in) arguments
                     (make-instance (if (eq name (getf (rest game) :player)) 'player 'person)
                                    :name name :description description :location in))))))
    (new-game (getf (rest game) :player))
    (first game)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "engine.lisp")

(load "script.lisp")

(defparameter *script* (read-script "luna.game"))

(length *script*)

(build-world *script*)

*player*

(play-through '("look" "east" "north" "take pass-card" "south" "use pass-card on pressure-door" "east" "east"))

(with-input-from-string (in "(item bench \"A bench.\" :portable nil)")
  (read-keyword-data in))

(build-world (list '(:game "Broken") '(:place :nowhere "A place." :doors ())))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "engine.lisp")
T

* (load "script.lisp")
T

* (defparameter *script* (read-script "luna.game"))
*SCRIPT*

* (length *script*)
10

* (build-world *script*)
"The Warrens of Luna"

* *player*
#<PLAYER TECHNICIAN>

* (play-through '("look" "east" "north" "take pass-card" "south" "use pass-card on pressure-door" "east" "east"))
> look
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
> east
The pressure-door is locked.
> north
WORKSHOP
Benches, tools, and a terminal that still talks to the Authority's computer.
You see the pass-card.
Exits: south.
> take pass-card
Taken.
> south
CORRIDOR
A dim corridor in the warren, rock walls sweating in the cold.
You see the pressure-door.
Exits: north, east, south.
> use pass-card on pressure-door
You unlock the pressure-door.
> east
PRESSURE LOCK
A pressure lock between the warren and the Authority's complex.
Exits: west, east.
> east
COMPUTER ROOM
The computer room, humming.  A voice says: Hello, Man.  I've been waiting for you.
Exits: west.
NIL

* (with-input-from-string (in "(item bench \"A bench.\" :portable nil)")
    (read-keyword-data in))
(:ITEM :BENCH "A bench." :PORTABLE NIL)

* (build-world (list '(:game "Broken") '(:place :nowhere "A place." :doors ())))
;; Error (PROGRAM-ERROR): Error while parsing arguments to DESTRUCTURING-BIND: unknown keyword: :DOORS; expected one of :EXITS
```

The script's ten forms built a world, and returned its title, and the game played as the REPL-built worlds did, from the corridor, through the locked door, to the computer room, where, so far, nothing happens.  `read-keyword-data` read `nil` as `nil`, not `:nil`, so a bench marked not portable is one.  A form with an option the engine doesn't know, `:doors` for a place, was an error from `destructuring-bind`, while the world was being built.

That error is a start, but it came late, part way through building a world, and the message is about a lambda list, not about the script.  A script is data from outside the program, and Exercise 2.13.2 said what to do with such data: validate it, all of it, before using any of it, and report every problem in the script's own terms.  That's the next exercise.

### Your Own Game

Load your own script with `read-script` and `build-world`, and play through it with `play-through`.  Fix anything that stops it building, and any exits that go the wrong way.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-10-script/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-12-checking/">Next &raquo;</a><li>
</ul>
