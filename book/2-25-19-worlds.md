<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Rooms and Worlds</li>
</ol>

## Extra Credit Exercise 2.25.19

# Rooms and Worlds


The front end was written for the warrens of Luna, and never mentions them.  Everything it knows about a game, it asks the engine, and everything about how a game looks, it invents from names or reads from a skin, so any game script Chapter 2.15's engine can play, this front end can play on the screen, yours included.  That's the abstraction the old outline of this chapter asked for, rooms and worlds the engine defines and the front end only shows, and it was decided in Chapter 2.15, by making the engine's concepts objects and its games data.

To see it, here's a different game, as small as a game can be, in the engine's script language: two places, an item, a gadget that needs the item, and a goal.  It plays at the keyboard with Chapter 2.15's `play`, and on the screen with no changes to anything in this chapter.  Try it with your own game from Chapter 2.15, too, and give it a skin.

Create `garden.game`:

```lisp
;;;; garden.game --- a very small game, to try the front end on

(game "The Garden" :player gardener)

(place shed "A garden shed, smelling of earth and oil."
  :exits ((east garden)))

(place garden "A walled garden, overgrown, with a gate in the north wall."
  :exits ((west shed) (north lane)))

(place lane "A lane outside the garden, leading home."
  :exits ((south garden)))

(item shears "A pair of garden shears, sharp." :in shed)

(gadget brambles "Brambles, thick enough to stop anyone reaching the gate." :in garden
  :requires cut :effects (:say "The brambles fall away from the gate."))

(person gardener "That's you." :in shed)

(win :at lane :say "You're through the gate, and on your way home.")
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "sdl2-ttf" "float-features" "closer-mop" "cl-isaac") :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(dolist (file '("screen" "sprites" "skin" "rooms" "physics" "game" "art" "text"))
  (load (format nil "~A.lisp" file)))

(with-sdl
  (open-font)
  (with-screen (screen :title "The Garden")
    (let ((game (start-game screen "garden.game")))
      (list (where game)
            (layout-spots (game-layout game))
            (progn (run-frames game '((90 (:toward :shears)) (1 :interact) (90 (:toward :east)) (40 :east)
                                      (90 (:toward :north)) (40 :north)))
                   (where game))
            (flag :won)
            (first (game-messages game))))))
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

* (with-sdl
    (open-font)
    (with-screen (screen :title "The Garden")
      (let ((game (start-game screen "garden.game")))
        (list (where game)
              (layout-spots (game-layout game))
              (progn (run-frames game '((90 (:toward :shears)) (1 :interact) (90 (:toward :east)) (40 :east)
                                        (90 (:toward :north)) (40 :north)))
                     (where game))
              (flag :won)
              (first (game-messages game))))))
((:SHED 9 6) ((:SHEARS 15 8)) (:LANE 9 11) T
 "You're through the gate, and on your way home.")
```

The garden game started in the shed, with the shears on their spot, and the walkthrough took the shears, walked east into the garden and north through the gate, and won, without a line of the front end changing.  The brambles never needed cutting, since the script's gadget only needed the flag `cut` to work, and nothing in the garden stood between the player and the gate: the engine's rules, not the front end, decide what blocks the way, and this game's rules let the player straight through, which is a bug in the game, and a good one to find with a walkthrough.

Fix it in the script, so the gate can't be reached until the brambles are gone, with a locked door on the north exit whose key is the shears, and run the walkthrough again; then make it a better game.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-18-playing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-20-screenshots/">Next &raquo;</a><li>
</ul>
