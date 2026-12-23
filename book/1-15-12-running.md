<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-text-adventure/">A Simple Text Adventure</a></li>
  <li class="active">Running Your Game</li>
</ol>

## Exercise 1.15.12

# Running Your Game

The game is finished, but so far you've only run it from the REPL.  The simplest way to start it is the way you've been testing it: start a fresh Lisp, load the file, and call `play`.  This exercise adds no code; instead, it looks at the ways you can start your game, and at where to go next to package it properly.

### In the File

```lisp

```

### What You Should See

```lisp
* (load "drop.lisp")
T

* (play)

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
You can: go, look, examine, status, help, take, drop, inventory, use, talk, fire, quit.
> status
Ash: health 3 of 3.
> quit
:QUIT
```

In a fresh REPL, `(load "drop.lisp")` loads the whole game and `(play)` starts it.  The `help` command lists everything the player can do, and since your game's commands are all in `*commands*`, the list is always up to date.

You can also start the game straight from your shell.  With SBCL, `sbcl --load drop.lisp --eval "(play)" --quit` loads the file, plays the game, and exits when it ends.  Each implementation has its own command-line options for doing the same thing, so if you're using a different Lisp, look up its manual; Chapter 1.23 shows how to write a proper command-line program.

In SBCL, loading the source file compiles each definition as it's loaded, every time you load it.  To share your game, you'll want more than that: a *system* that knows which files make up the program and how to build them, and a *package* to keep the game's names from clashing with anyone else's---`look`, `say` and `play` are names that other programs are likely to use too.  You learned to write both in Chapter 1.12.  For now, though, a single file is easy to share: send it to a friend who has a Lisp installed, and tell them to load it and type `(play)`.

As the note at the start of this chapter said, everything in this game is hard-coded: the world, the items and the people are all written into the program.  Chapter 2.15 builds a game engine that reads its world from a file instead, so you can write a new game without changing the code.

### Your Own Game

Play your own game in a fresh Lisp, from beginning to end, and fix anything that doesn't work.  When it's ready, share it: with your friends and family, on social media, or in a repository on GitHub or a similar site.  You've written a game---and it's entirely your own.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-11-winning-losing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-00-map-loop/">Next &raquo;</a><li>
</ul>
