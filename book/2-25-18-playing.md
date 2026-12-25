<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Playing Through</li>
</ol>

## Exercise 2.25.18

# Playing Through


Chapter 2.15 played its game through from a list of typed commands, which tested every rule on the way to winning.  The graphical game can be played through the same way, from a script of actions held for numbers of frames, and it tests something more: that the layouts, the physics, the interaction and the engine agree, all the way from the corridor to the computer room.  It's the same walkthrough, the straightforward one, done with the arrow keys and the E key instead of words.

The script walks to things and openings with `:toward`, so it doesn't depend on where the generator happened to put the rocks, and holds each direction a little longer than it needs to, to carry the player through the opening.  The skin from the last exercise is applied after the world is built, since `build-world` starts from a clean world every time.

### In the REPL

```lisp
(ql:quickload '("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(dolist (file '("screen" "sprites" "skin" "rooms" "physics" "game" "art" "text"))
  (load (format nil "~A.lisp" file)))

(defparameter *walkthrough*
  '((90 :north)
    (90 (:toward :terminal)) (1 :interact)
    (90 (:toward :pass-card)) (1 :interact)
    (90 (:toward :south)) (40 :south)
    (90 (:toward :pressure-door)) (1 :interact)
    (240 (:toward :east)) (40 :east)
    (240 (:toward :east)) (40 :east))
  "The straightforward walkthrough of the warrens of Luna, as actions held for numbers of frames.")

(with-sdl
  (open-font)
  (with-screen (screen :title "The Warrens of Luna")
    (let ((game (start-game screen "../engine/luna.game")))
      (apply-skin (read-skin "luna.skin"))
      (run-frames game *walkthrough*)
      (sdl2:delay 2000)
      (list (flag :won) *turn* (game-frame game) (where game)
            (subseq (game-messages game) 0 3)
            (pixel screen 40 40)))))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac") :silent t)
("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac")

* (load "../engine/engine.lisp")
T

* (load "../engine/script.lisp")
T

* (dolist (file '("screen" "sprites" "skin" "rooms" "physics" "game" "art" "text"))
    (load (format nil "~A.lisp" file)))
NIL

* (defparameter *walkthrough*
    '((90 :north)
      (90 (:toward :terminal)) (1 :interact)
      (90 (:toward :pass-card)) (1 :interact)
      (90 (:toward :south)) (40 :south)
      (90 (:toward :pressure-door)) (1 :interact)
      (240 (:toward :east)) (40 :east)
      (240 (:toward :east)) (40 :east))
    "The straightforward walkthrough of the warrens of Luna, as actions held for numbers of frames.")
*WALKTHROUGH*

* (with-sdl
    (open-font)
    (with-screen (screen :title "The Warrens of Luna")
      (let ((game (start-game screen "../engine/luna.game")))
        (apply-skin (read-skin "luna.skin"))
        (run-frames game *walkthrough*)
        (sdl2:delay 2000)
        (list (flag :won) *turn* (game-frame game) (where game)
              (subseq (game-messages game) 0 3)
              (pixel screen 40 40)))))
(T 7 1020 (:COMPUTER-ROOM 1 6)
 ("You made it.  The computer, and the revolution, are yours." "Exits: west."
  "The computer room, humming.  A voice says: Hello, Man.  I've been waiting for you.")
 (20 40 60))
```

The game was won, in seven turns, two fewer than Chapter 2.15's typed walkthrough, which also looked around and examined the terminal: two of them were interactions, with the terminal and the card, one the unlocking, and the rest walking through exits, each the same command the typed walkthrough gave.  It took about a thousand frames, the time the walking took, at sixty frames a second, which the engine knows nothing about.  The player ended in the computer room, whose floor, at the pixel read back, is the skin's dark blue.

On your computer, the window showed the whole game played through, faster than real time, ending with the computer's welcome along the bottom of the screen.  A walkthrough like this one, run after every change to the engine, the front end or the game, is a test that the whole game can still be won, which is the one thing a game must never stop being.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-17-skins/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-19-worlds/">Next &raquo;</a><li>
</ul>
