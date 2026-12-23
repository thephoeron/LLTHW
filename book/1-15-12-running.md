<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Running Your Game</li>
</ol>

## Exercise 1.15.12

# Running Your Game

The game is finished, but anyone who wants to play it has to know where the file is, and load it first.  You'll fix that by making the game a *system*, as you learned to do in Chapter 1.12, so that any Lisp on your computer can find it by name.

### In the File

In `~/quicklisp/local-projects/`, create a folder named `drop`.  In it, create `drop.asd`:

```lisp
(defsystem "drop"
  :description "Kerrow Drop, a text adventure."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :serial t
  :components ((:file "packages")
               (:file "drop")))
```

Then create `packages.lisp`, and move the game's `defpackage` form into it:

```lisp
(defpackage :drop
  (:use :cl)
  (:export #:play))
```

Finally, move `drop.lisp` into the folder too, and delete the `defpackage` form from it, so that the file starts with `in-package`:

```lisp
(in-package :drop)
```

### What You Should See

In a fresh Lisp session:

```lisp
* (asdf:load-system "drop")
T

* (drop:look)
;; Error (READER-ERROR): The symbol "LOOK" is not external in the DROP package.

* (drop:play)

+--------------------------------------------------+
|   *        .          *          .        *      |
|        .        *          .         *       .  |
|                                                  |
|              K E R R O W   D R O P               |
|                                                  |
|     An original homage to Robert A. Heinlein     |
|                                                  |
|   .      *         .         *        .     *    |
+--------------------------------------------------+

Kerrow was a quiet mining world, until the bugs came up out of
the ground.  Two hours ago, Corporal Tamsin Lind's suit beacon went
silent near a hive entrance, and Sergeant Ruth Okafor volunteered the
two of you to bring her back.  Find Lind, patch her up, and get her to
the ridge, where a flare will bring the shuttle down.  And watch out
for bugs.

What's your name, trooper? Ash
Good luck, Ash.

== Landing Zone ==
A scorched crater, still smoking where your drop capsule came
down.  Sergeant Okafor's capsule lies split open beside yours.
Exits: north, east.
> help
You can: drop, examine, fire, go, help, inventory, look, status, take, talk, use, quit.
> status
Ash: health 3 of 3.
> talk
Try: talk <name>
> quit
:QUIT
```

`asdf:load-system` finds the game wherever you start Lisp from, compiles its files the first time, and only compiles them again when you change them.  You'll see the compiler at work above the `T`, that first time.  `drop:play` starts the game from `CL-USER`, or any other package, because the game exports it.

`(drop:look)` is the counterexample.  `look` is a perfectly good function, but the game doesn't export it, so the reader refuses the single colon.  Everything apart from `play` is the game's own business, and you're free to rename it or rewrite it without breaking anyone else's code.

The `help` command lists everything the player can do, and since your game's commands are all in `*commands*`, the list is always up to date.  `talk` on its own gets a hint, and the game carries on.

The game's state still lives in global variables, so to start over after you've played, load the system again.  ASDF won't bother if nothing has changed since the last time, so tell it to with `(asdf:load-system "drop" :force t)`.

You can also start the game straight from your shell.  With SBCL, `sbcl --eval '(asdf:load-system "drop")' --eval '(drop:play)' --quit` loads the system, plays the game, and exits when it ends.  Each implementation has its own command-line options for doing the same thing, so if you're using a different Lisp, look up its manual; Chapter 1.23 shows how to write a proper command-line program.

Sharing the game is now a matter of sharing the folder.  Anyone with Lisp and Quicklisp can put it in their own `local-projects` folder, load it by name, and play.

As the note at the start of this chapter said, everything in this game is hard-coded: the world, the items and the people are all written into the program.  Chapter 2.15 builds a game engine that reads its world from a file instead, so you can write a new game without changing the code.

### Your Own Game

Make your own game a system, with a package that exports only what a player needs.  Then play it in a fresh Lisp, from beginning to end, and fix anything that doesn't work.  When it's ready, share it: with your friends and family, on social media, or in a repository on GitHub or a similar site.  You've written a game---and it's entirely your own.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-11-winning-losing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-00-map-loop/">Next &raquo;</a><li>
</ul>
