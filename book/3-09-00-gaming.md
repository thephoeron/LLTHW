<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Game Development</li>
</ol>

## Chapter 3.9

# Game Development

> "For modern man one of the most troubling aspects of eternity lies in getting used to the slippery quality of time."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). Screenshots follow STYLE.md, Section 5 (decided on 2026-12-25): each stage of a game as it grows, 2D and 3D alike. The 2D game was added on 2026-12-25, as asked for by the Phoeron, so the chapter has two Projects, which share one Case Study. Approved by the Phoeron the same day. That approval was given before Claude pointed out that Chapter 2.25, Write a 2D Game, already teaches a window, drawing, a fixed time step, input and sound, with cl-sdl2. It's an Extra Credit chapter, so nothing here may depend on it, and some overlap is needed; Stages 1 to 3 are to be kept short when drafting. Still to be decided by the Phoeron: whether Dishes should use cl-sdl2 as well, for one 2D library in the book instead of two.

Checked on 2026-12-25. Trial isn't abandoned: its repository on GitHub was archived in May of 2026 because the project moved to Codeberg, and Ultralisp's copy of it is from December 8. Version 1.2.1 of it loads in SBCL 2.6.11, and draws the spinning cube from its own guide, with OpenGL 3.3 in software. Its guide asks for SBCL, and for the Shirakumo dist in place of Quicklisp's own; that dist couldn't be reached from here, so the pieces came from Ultralisp, Quicklisp and GitHub, and the versions only fit together with Quicklisp's preferred for everything except Trial. Install it from the Shirakumo dist when drafting, on all three platforms.

A prototype of the 2D game, dishes.lisp, plays the same game twice from the same seed, in SBCL and Clozure CL, and the same game at four different frame rates. It's drawn with cl-liballegro 5.2, from Quicklisp. In two minutes, a simple bot washes 92 dishes and breaks 3; standing still washes 8 and breaks 84. Not tested: sound, a real keyboard, changing the game while it runs, Windows and macOS, a finished binary, and anything of the 3D game past the cube. Names and places come from Job: A Comedy of Justice, to be confirmed against the book. The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

Game development is a highly competitive industry; there are a lot of development platforms and technology-stacks available for the would-be game developer, and all of them have their own particular strengths and advantages.  If you want an out of the box solution, and are working with 3D artists to create your assets, you will get everything you need with popular frameworks such as the Unreal Engine, or Unity3D; but creating a commercial platformer is not the only reason developers get into game development.  Sometimes, you just want to create something for yourself and your friends---and you want the satisfaction of knowing you did it your own way.

Game development in Lisp has many options, and offers the unique strength that you can program everything---even the graphics and audio.  You don't need to work with a team of asset creators and audio engineers, you can do everything yourself with pure Lisp code.  Naturally, game development on any platform is still a lot of work---but building a 3D platformer in 100% Lisp source code requires no more effort than a game built in Unity3D, and as a programmer, you may find the pure source code approach more intuitive.  That being said, Lisp doesn't stop you from working with a 3D artist to create your assets; you can adopt the approach that works best for you.

To create the immersive worlds of today's platformer games, you will have to start thinking in terms of spatial geometry and perspective.  The goal is not to programmatically recreate the material world from the atomic level up---the goal is to create the *effect* of the material world with adequate simulations, using physics and animation to create your scenes.  Game development is very math-heavy, but if you paid close attention in the preceding material from Part Two of this book, you'll have all the tools you need.

In this chapter, you'll make two games.  The first is small, flat and finished in an afternoon or two, and it teaches you what every game has in common: a loop, a picture, a player, and above all, a clock.  The second is in three dimensions, on an engine that has already carried commercial games, where you'll model a basic 3+1n Spacetime, to get you thinking in terms of the environments you will be building for your games, and transforming the objects within them over time---first with environments and assets that your own code generates, and then with assets created in the open-source 3D artwork platform, Blender.

This chapter contains:

* Case Study 3.9.1: Commercial Games in Lisp
* Project 3.9.2: A 2D Game, Dishes
* Example Implementation 3.9.3
* Project 3.9.4: A 3D Game
* Example Implementation 3.9.5

## Case Study 3.9.1

**Commercial Games in Lisp**

* The problem: building and shipping a commercial game
* **Kandria** and **Eternia: Pet Whisperer**, commercial games built on the Trial engine, and what their author has written about making them in Common Lisp
* An engine, or a library: an engine calls your code, and a library is called by it.  What each one saves you, and what it costs.
* Open source, for two dimensions: **cl-liballegro** (zlib), **cl-raylib** (MIT) and **cl-sdl2** (MIT), all of them bindings to libraries in C
* Open source, for three: **Trial** (zlib), written in Common Lisp and in active development, on Codeberg.  The copy on GitHub is an archive, which makes it look abandoned.
* The Lisp Game Jam, where people finish a small game in ten days, and the best place to see what works
* In the first person, for the second half: where expertise matters, which is in finishing.  A small game that's done has taught you more than a large one that isn't.

## Project 3.9.2

**A 2D Game, Dishes**

You're Alex, washing dishes to pay your way home, and every fifteen seconds, without any warning that helps, you're in a different world, where things fall differently.

If you worked through the Extra Credit Chapter 2.25, you've already put a 2D front end on your text adventure, and you've met the fixed time step.  This Project doesn't depend on it.  That was a world to explore at your own pace; this one doesn't wait for you.

### Requirements

* A small game, with one screen, one player, and a score
* Moves in steps of the same length, whatever the computer it's running on
* Worlds that differ only in their data: how hard things fall, which way the wind blows, what bounces, and what colour it all is
* Rules that know nothing about graphics, so that they can be tested without a screen
* Can be played again exactly, from its seed and the keys that were pressed
* Can be changed while it's running

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: **cl-liballegro**, which is in Quicklisp, and the Allegro 5 library
* FiveAM, for the tests

### Building It

#### Stage 1: A Window and a Loop

* Opening a window, drawing something, and doing it again sixty times a second
* What happens on a slow computer, and on a fast one

#### Stage 2: The Slippery Quality of Time

* A dish that falls, moved by however long the last frame took, and why it lands in a different place on every computer
* Steps of a sixtieth of a second, always, however often the screen is drawn, and what to do with the time that's left over

#### Stage 3: Alex

* Reading the keyboard, and moving left and right
* Catching a dish, breaking a dish, and keeping score

#### Stage 4: Testing a Game

* The rules in a file of their own, with no graphics in it at all
* Playing thousands of games without a screen, and playing the same one twice
* A player made of three lines of code, to tell you whether the game is too easy

#### Stage 5: The World Changes

* A world as data, and four of them
* Changing the laws in the middle of a fall, and a small language for writing worlds of your own (pointing back to Chapter 1.29)

#### Stage 6: Playing With It

* Changing the wind, the colours, and the rules themselves while the game is running (pointing back to Chapter 2.11)
* Finding what makes it fun, which takes longer than writing it

#### Stage 7: Finishing It

* A title, a last screen, a sound for a plate that's caught and one for a plate that isn't
* A binary that you can give to somebody who has never heard of Lisp

## Example Implementation 3.9.3

*To be written with the chapter.*

## Project 3.9.4

**A 3D Game**

### Requirements

* A playable 3D game with input, physics and audio
* Assets imported from standard formats
* Shipped as a standalone binary

### Tools

* SBCL, which Trial's own guide asks for
* Open source: **Trial**, from the Shirakumo dist for Quicklisp, which its developers keep up to date, with **Harmony** for sound
* Blender, for the assets

### Building It

#### What an Engine Does for You

* The loop, the clock and the input of Project 3.9.2, done for you, and where your own code goes

#### Getting Started with Trial

* A window, a cube, a camera, and a light

#### Physics Modelling in Lisp

#### Importing 3D Assets

#### Procedurally Generated 3D Environments

#### Shipping the Game

## Example Implementation 3.9.5

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-08-00-graphics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-00-audio/">Next &raquo;</a><li>
</ul>
