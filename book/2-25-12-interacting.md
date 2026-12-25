<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Interacting</li>
</ol>

## Exercise 2.25.12

# Interacting


At the keyboard, the player of Chapter 2.15's game typed what to do and what to do it to.  In a graphical game, the player walks up to something and presses one key, and the game works out the obvious command: take an item, use a gadget, unlock a door with its key if the player carries it, talk to a person.  It's the same idea as the "use" button of most graphical adventures, and it's a choice of interface, not of rules: every one of these turns into a line for the engine, which decides, by its own rules, whether it works.

`nearest-thing` finds what the player is standing next to: a thing whose spot is within one tile of the tile under the middle of the player's body.  `interact` chooses the command by the thing's class, with `typecase`, most specific first, as `art-for` chose a sprite.  Giving is the one action that needs two things, so it gets a key of its own, and gives the first thing the player carries to the person next to them.

Add to the end of `game.lisp`:

```lisp
(defun nearest-thing (game)
  "Return the thing in the player's room that the player is standing next to, or NIL."
  (let* ((body (game-body game))
         (column (floor (+ (body-x body) 6) *tile*))
         (row (floor (+ (body-y body) 6) *tile*)))
    (loop for (name spot-column spot-row) in (layout-spots (game-layout game))
          when (and (<= (abs (- column spot-column)) 1) (<= (abs (- row spot-row)) 1))
            return (find-thing name))))

(defun interact (game)
  "Do the obvious thing with the thing next to the player: take it, use it, unlock it or talk to it."
  (let ((thing (nearest-thing game)))
    (when thing
      (command game
               (typecase thing
                 (door (let ((key (find (door-key thing) (contents *player*) :key #'name)))
                         (if key
                             (format nil "use ~(~A~) on ~(~A~)" (name key) (name thing))
                             (format nil "examine ~(~A~)" (name thing)))))
                 (gadget (format nil "use ~(~A~)" (name thing)))
                 (npc (format nil "talk to ~(~A~)" (name thing)))
                 (item (format nil "take ~(~A~)" (name thing)))
                 (t (format nil "examine ~(~A~)" (name thing))))))))

(defun give (game)
  "Give the first thing the player carries to the person next to them."
  (let ((person (nearest-thing game))
        (thing (first (contents *player*))))
    (when (and (typep person 'npc) thing)
      (command game (format nil "give ~(~A~) to ~(~A~)" (name thing) (name person))))))

```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features" "closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(load "screen.lisp")

(load "rooms.lisp")

(load "physics.lisp")

(load "game.lisp")

(defun stand-at (game name)
  "Put the player's body on the spot of the thing called NAME in GAME's room."
  (destructuring-bind (column row) (rest (assoc name (layout-spots (game-layout game))))
    (setf (body-x (game-body game)) (+ (* column *tile*) 2)
          (body-y (game-body game)) (+ (* row *tile*) 2))))

(with-sdl
  (with-screen (screen :window nil)
    (let ((game (start-game screen "../engine/luna.game")))
      (command game "north")
      (enter-room game :north)
      (list (nearest-thing game)
            (progn (stand-at game :terminal) (interact game))
            (progn (stand-at game :pass-card) (nearest-thing game))
            (interact game)
            (mapcar #'name (contents *player*))
            (layout-spots (game-layout game))))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features" "closer-mop" "cl-isaac") :silent t)
("sdl2" "float-features" "closer-mop" "cl-isaac")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (load "screen.lisp")
T

* (load "rooms.lisp")
T

* (load "physics.lisp")
T

* (load "game.lisp")
T

* (defun stand-at (game name)
    "Put the player's body on the spot of the thing called NAME in GAME's room."
    (destructuring-bind (column row) (rest (assoc name (layout-spots (game-layout game))))
      (setf (body-x (game-body game)) (+ (* column *tile*) 2)
            (body-y (game-body game)) (+ (* row *tile*) 2))))
STAND-AT

* (with-sdl
    (with-screen (screen :window nil)
      (let ((game (start-game screen "../engine/luna.game")))
        (command game "north")
        (enter-room game :north)
        (list (nearest-thing game)
              (progn (stand-at game :terminal) (interact game))
              (progn (stand-at game :pass-card) (nearest-thing game))
              (interact game)
              (mapcar #'name (contents *player*))
              (layout-spots (game-layout game))))))
(NIL
 ("The terminal prints: HELLO, MAN.  THE GUARD AT THE TUBE STATION LIKES TEA.")
 #<ITEM PASS-CARD> ("Taken.") (:PASS-CARD) ((:TERMINAL 17 6)))
```

Standing at the entrance, the player was next to nothing.  At the terminal, `interact` chose `use terminal`, and the engine printed the terminal's message; at the pass card, it chose `take pass-card`, the engine said `Taken.`, and the card is in the player's contents, and gone from the room's spots.

`stand-at` put the body straight onto a spot, which a game would never do, and which is the right way to test interaction separately from walking.  The next exercise puts the two together, with a loop that walks, and presses keys, frame by frame.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-11-engine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-13-loop/">Next &raquo;</a><li>
</ul>
