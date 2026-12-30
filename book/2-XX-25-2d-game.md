<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.25 has been written as one file per exercise, starting at <code>2-25-00-2d-game.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Extra Credit: Write a 2D Game</li>
</ol>

## Chapter 2.25 --- Extra Credit

# Write a 2D Game

> "Going to dance at my wake?"

> "I don't dance," the lawyer answered, "but you tempt me to learn."
> <footer>Robert A. Heinlein, <em>I Will Fear No Evil</em></footer>

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged.  The game reuses the warrens of Luna from Chapter 2.16, with its names. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  Library choice: cl-sdl2 (Quicklisp system sdl2, with sdl2-ttf and sdl2-mixer, all in the 2026-11-29 dist) instead of lispbuilder-sdl, which binds SDL 1.2 and is unmaintained.  The SDL2 shared libraries come from the operating system.  This chapter is Extra Credit; it builds on Chapter 2.16, which is not, and on no other Extra Credit chapter.  Exercises 2.25.1 to 2.25.18 are regular within it; 2.25.19 and 2.25.20 are Extra Credit, and build only on this chapter. -->

Hopefully you've had a lot of fun writing and playing your own text adventures, and the game engine you built for them in Chapter 2.16; but in today's gaming world, you may be hard-pressed to get your friends excited about working at the command line to try your new game.  So now it's time to make a paradigm shift and start thinking about graphics, sound and real-time input.

We already have a game engine to work with, and Chapter 2.16 built it to grow: its rooms, items and characters are objects, its games are plain-text scripts, and nothing in it assumes the player is typing.  What it needs is a second front end, one that draws the world instead of describing it, and that turns the arrow keys into the engine's own commands.  We also have to decide what we mean by a 2D game, since there are so many varieties to choose from---room-based graphical adventures, like the old Sierra classics; side-scrollers, like the old Nintendo games; rogue-likes; the list goes on.  Ours is the simplest that fits the engine: a top-down view of one room at a time, one screen per place, which is how many of the earliest graphical adventures worked, and the same game script plays in both front ends, unchanged.

To draw, play sounds and read the keyboard, we will be using cl-sdl2, the Common Lisp bindings to SDL2, the Simple DirectMedia Layer, a C library that a great many cross-platform games and emulators are built on, with its companions SDL2_ttf for fonts and SDL2_mixer for sound.  The `lispbuilder-sdl` library this chapter was first planned around binds the older SDL 1.2, which SDL's own developers have long since replaced.  Working through a C library from Lisp brings its own lessons, about foreign memory, floating-point traps and threads, which Chapters 2.27 and 2.28 come back to in depth.  We will also be generating our graphics and our sounds in Lisp, procedurally, so that the game needs no image or sound files at all: sprites are drawn as strings of characters, rooms are laid out from their names by a seeded random number generator, and sound effects are computed as octets, as Chapter 1.25 taught you to.  The chapter's language is a `sprite` form that turns pixel art written as text into a picture, checked at macroexpansion time.

<div class="alert alert-info">
  <p><strong>Before you begin:</strong> This chapter builds on Chapter 2.16, <em>An Improved Text Adventure Engine</em>, and loads that chapter's engine from your <code>engine</code> folder.  It depends on no other Extra Credit chapter.  You'll need the SDL2, SDL2_ttf and SDL2_mixer libraries installed through your operating system, as the first exercise describes.</p>
</div>

This chapter will cover:

* Graphics in Common Lisp, and binding to SDL2 with cl-sdl2
* Floating-point traps, threads and foreign memory when working through a C library
* A screen to draw on: surfaces, renderers, windows, and drawing boxes, lines and pixels
* Frames, and freeing what C allocated
* Sprites written as text, with a small DSL checked at macroexpansion time
* Procedural content: rooms laid out from their names with a seeded ISAAC generator, from cl-isaac
* Game physics: bodies, velocities and collisions with walls
* Driving the Chapter 2.16 engine from a graphical front end
* The game loop, with a fixed time step
* Fonts with SDL2_ttf, and the engine's messages on the screen
* Sound effects computed as octets, and played with SDL2_mixer
* Keyboard input
* Keeping game scripts tidy, with the presentation in a separate skin file

## Exercise 2.25.1

**Graphics in Lisp**

Libraries for graphics and games, installing SDL2, and starting it from Lisp.

## Exercise 2.25.2

**The Screen**

A surface to draw on, a renderer that draws on it, and a window to show it in.

## Exercise 2.25.3

**Drawing**

Clearing, boxes, lines, and reading pixels back.

## Exercise 2.25.4

**Frames and Foreign Memory**

Drawing frame after frame, timing them, and who frees what.

## Exercise 2.25.5

**Sprites**

Pixel art written as strings, turned into pictures at macroexpansion time.

## Exercise 2.25.6

**Checking Sprites at Macroexpansion Time**

Ragged rows, unknown characters and colours, caught before the game runs.

## Exercise 2.25.7

**The Game's Art**

Sprites for the player, people, items, gadgets and doors.

## Exercise 2.25.8

**Procedural Rooms**

Laying out a room from a place's name, the same every time, with cl-isaac.

## Exercise 2.25.9

**Placing Things**

Putting the engine's items and people on free tiles.

## Exercise 2.25.10

**Game Physics**

Bodies that move, and stop at walls.

## Exercise 2.25.11

**The Engine Underneath**

Driving the Chapter 2.16 engine, and catching what it says.

## Exercise 2.25.12

**Interacting**

Taking, using, unlocking and talking, from where the player stands.

## Exercise 2.25.13

**The Game Loop**

Updating with a fixed time step, and drawing every frame.

## Exercise 2.25.14

**Fonts**

The engine's messages, rendered with SDL2_ttf.

## Exercise 2.25.15

**Sound Effects**

Square waves as octets, written as WAV files, played with SDL2_mixer.

## Exercise 2.25.16

**Input**

The keyboard, in a real event loop.

## Exercise 2.25.17

**Tidy Game Scripts**

Colours and art in a skin file, so the game script stays as it was.

## Exercise 2.25.18

**Playing Through**

Winning the game from a script of key presses.

## Extra Credit Exercise 2.25.19

**Rooms and Worlds**

Your own game, from Chapter 2.16, in the same front end.

## Extra Credit Exercise 2.25.20

**Screenshots**

Saving a frame as a BMP file, with the octets of Chapter 1.25.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-20-purify/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-26-tree-shaker/">Next &raquo;</a><li>
</ul>
