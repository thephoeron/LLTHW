<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Game Development: Worlds From a Script</li>
</ol>

## Chapter 3.9

# Game Development: Worlds From a Script

> "For modern man one of the most troubling aspects of eternity lies in getting used to the slippery quality of time."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline rewritten on 2026-12-25 (STYLE.md, Section 9), at the Phoeron's direction: Chapter 2.25 stays the 2D game chapter, and this one becomes a 3D game engine that takes a plain-text script, in the style of a screenplay, and makes a game from it, the way that holodecks are programmed in Star Trek, with a mix of prefabs, procedural generation and AI. Awaiting his review. It replaces the outline with two Projects, a 2D game called Dishes and a 3D game, which is in commit 79092f2. Screenshots follow STYLE.md, Section 5: each stage that changes the picture ends with one.

Requires Chapters 1.27, 2.15 and 2.16, none of which are Extra Credit. It must not depend on Chapter 2.25, which is. Language models are taught in Chapter 3.23, so Stage 7 makes the one kind of call that it needs from scratch, and points forward; everything else in the Project works without a model.

Checked on 2026-12-25. Trial isn't abandoned: its repository on GitHub was archived in May of 2026 because the project moved to Codeberg, and Ultralisp's copy of it is from December 8. Its guide asks for SBCL, and for the Shirakumo dist in place of Quicklisp's own; that dist couldn't be reached from here, so the pieces came from Ultralisp, Quicklisp and GitHub. It needs at least 2 GB of heap, so SBCL has to be started with a larger one. Install it from the Shirakumo dist when drafting, on all three platforms.

Tested the same day with a prototype in SBCL 2.6.11: a screenplay of three scenes, in a subset of Fountain, becomes three furnished 3D scenes, drawn by Trial 1.2.1 with OpenGL 3.3 in software. It uses eleven kinds of prefab, and two kinds of thing that grow from a seed, palm trees and buildings. Building it from 500 different seeds places about 19,500 things; every one can be reached by the player, one scene out of 1,500 had something that it couldn't fit, and the same seed gives the same scenes every time. The same screenplay, turned into Promptbook, passes the checks of Chapter 2.16's engine and plays there, unchanged. A gate for models that are proposed for unknown words refused five bad ones and accepted a good one, a cuckoo clock.

Not tested: a real language model (the cuckoo clock was written by hand); walking around in the scene, physics, sound, characters that move, changing the world while it runs, and shipping a binary; Windows and macOS. In the prototype, somebody who's in two scenes only exists in the first one, and a thing with two words in its name can only be taken by typing the hyphen. Names come from Job: A Comedy of Justice, to be confirmed against the book. The first three paragraphs of the introduction are the Phoeron's, from before the Part Three rescoping. -->

Game development is a highly competitive industry; there are a lot of development platforms and technology-stacks available for the would-be game developer, and all of them have their own particular strengths and advantages.  If you want an out of the box solution, and are working with 3D artists to create your assets, you will get everything you need with popular frameworks such as the Unreal Engine, or Unity3D; but creating a commercial platformer is not the only reason developers get into game development.  Sometimes, you just want to create something for yourself and your friends---and you want the satisfaction of knowing you did it your own way.

Game development in Lisp has many options, and offers the unique strength that you can program everything---even the graphics and audio.  You don't need to work with a team of asset creators and audio engineers, you can do everything yourself with pure Lisp code.  Naturally, game development on any platform is still a lot of work---but building a 3D platformer in 100% Lisp source code requires no more effort than a game built in Unity3D, and as a programmer, you may find the pure source code approach more intuitive.  That being said, Lisp doesn't stop you from working with a 3D artist to create your assets; you can adopt the approach that works best for you.

To create the immersive worlds of today's platformer games, you will have to start thinking in terms of spatial geometry and perspective.  The goal is not to programmatically recreate the material world from the atomic level up---the goal is to create the *effect* of the material world with adequate simulations, using physics and animation to create your scenes.  Game development is very math-heavy, but if you paid close attention in the preceding material from Part Two of this book, you'll have all the tools you need.

In this chapter, you won't make a game.  You'll make the thing that makes them.  You type a script, in plain text, set out like a screenplay: a beach, by day; a table, with a brass key on it; five palm trees along the shore, and somebody waiting for you.  Your engine reads it, builds it in three dimensions, and lets you walk in.  If you've ever watched somebody on *Star Trek* step up to the holodeck and tell the computer what they want, that's what we're after---with better odds that the door still opens afterwards.

This chapter contains:

* Case Study 3.9.1: Tell Me a Place
* Project 3.9.2: An Engine That Reads Screenplays
* Example Implementation 3.9.3
* Extra Credit Project 3.9.4: Computer, Add a Door
* Extra Credit Project 3.9.5: Somebody Else's Furniture

## Case Study 3.9.1

**Tell Me a Place**

<!-- To check against the primary sources when drafting: Coyne and Sproat, "WordsEye: An Automatic Text-to-Scene Conversion System" (SIGGRAPH, 2001), whose first footnote says that all of it but the tagging and parsing is written in Common Lisp; Winograd's SHRDLU (1972); Yang et al., "Holodeck: Language Guided Generation of 3D Embodied AI Environments" (CVPR, 2024; arXiv:2312.09067, whose second version, of April 2024, is to be compared with the published one); and the Fountain syntax at fountain.io. -->

* The problem: worlds are the expensive part of a game, and most of the work is furniture
* Three ways to fill a room, and what each is bad at: **prefabs**, made once by hand and used everywhere; **procedural generation**, which never runs out and never has anything to say; and **AI**, which knows what belongs in a kitchen, but not whether you can get to the sink
* Lisp was here first: **SHRDLU**, which understood orders about a table of blocks, and **WordsEye**, from AT&T Labs, which turned sentences into 3D scenes, and was written in Common Lisp
* Where it's got to: a research system named **Holodeck** has a language model choose the floor plan and the furniture, and a solver work out where it all goes.  Notice which one of them is trusted with the arithmetic.
* Scripts that people already write: the screenplay, which has had a hundred years to work out how to say where we are, who's there, and what happens, and **Fountain**, a plain-text format for them that any editor can open
* Open source, in Lisp: **Trial** (zlib), written in Common Lisp and in active development, on Codeberg.  The copy on GitHub is an archive, which makes it look abandoned.  Commercial games have been built on it: **Kandria** and **Eternia: Pet Whisperer**.
* Third-party engines: **Godot** (MIT), **Unity** and **Unreal Engine** (commercial; terms checked when drafting)
* In the first person, for the second half: where expertise matters, which is in what you do with a word that nobody knows.  An engine that stops at the first surprise is no fun to write for.  I'd rather have a bright pink box in the middle of the room, with a note saying what it was supposed to be, than an error message.

## Project 3.9.2

**An Engine That Reads Screenplays**

### Requirements

* Reads a plain-text screenplay: where we are, day or night, who's there, what's there, what they say, and when to cut to the next scene
* Builds each scene in three dimensions, and lets the player walk around in it
* Finds each thing in the script the cheapest way that works: a prefab, then a generator, then a language model, and then a box with its name on it.  It never refuses to start because of a word.
* Puts things where the script says, without putting two of them in the same place, and makes sure that the player can get to everything that matters
* Makes the same world from the same script and the same seed, every time
* Writes down everything that a model came up with, in plain text, beside the script, so that the game can be read, changed and played without the model
* Runs on the rules of Chapter 2.16's engine: taking things, using them, talking to people, and winning
* Has two games written for it, one of mine and one of yours, and a binary that you can give to somebody

### Tools

* SBCL, which Trial's own guide asks for, with a larger heap than it starts with
* Open source: **Trial**, from the Shirakumo dist for Quicklisp, which its developers keep up to date, with **Harmony** for sound
* Your engine from Chapter 2.16, and its script language, Promptbook
* FiveAM, for the tests
* For Stage 7, a language model, on your own computer or somebody else's.  Everything else works without one.

### Building It

#### Stage 1: The Page

* A screenplay in Fountain: headings, action, names, speeches, and cuts
* Reading it into a list, a line at a time, and keeping track of which line everything came from
* What you're leaving out, and why a small part of a real format is better than a whole one of your own

#### Stage 2: What It Says

* From "a brass key is on the table" to a thing, a relation, and another thing
* A small vocabulary: numbers, colors, materials, *on*, *beside*, *behind*, *against*, *along*
* The sentences that you don't understand: keeping them, saying so, and going on

#### Stage 3: An Empty Stage

* A window, a floor, a light, and a camera, with Trial
* What an engine does for you, and where your own code goes
* Walking around in it, at the same speed on every computer, and not through the walls

#### Stage 4: Prefabs

* A table as a function that returns boxes, and why that's enough to start with
* A library of them, with sizes, so that the next stage knows what fits
* The pink box

#### Stage 5: Things That Grow

* Palm trees and buildings, from a seed, and no two alike
* Wind, dunes, and the things that make it look as if somebody's been here
* The same seed, the same world, and how one stray random number ruins that

#### Stage 6: Putting It Together

* Finding a place for everything: try, check, and try again
* Things on top of other things, and things that have to wait for something else to be there first
* Can the player get to it?  Flooding the floor from the door, and checking every key.
* Building the same script five hundred times, without a window, to find the seed that breaks it

#### Stage 7: Asking for Help

* A cuckoo clock, which nobody made a prefab for
* Asking a language model for one, in your own language of boxes, and calling it for the first time (Chapter 3.23 has the rest)
* The gate: it's only numbers, it's only boxes, and it fits in its own size.  Nothing that a model writes is ever run.
* Saving what came back beside the script, so that you only ever ask once, and so that you can fix it by hand
* What it's good at, which is what belongs in a kitchen, and what it isn't, which is where the kitchen's walls are

#### Stage 8: The Rules

* The same script, turned into Promptbook, and played as a text adventure on the engine that you've already written
* Two views of one world: when you pick up the key in one of them, it's gone from the other
* People who have somewhere to be, with the agents of Chapter 2.15
* Speeches, choices, and what it takes to get to the next scene

#### Stage 9: Changing Worlds

* Cutting from one scene to the next, and taking what you're carrying with you
* Editing the script while the game is running, and watching the furniture move
* Sound, and a title

#### Stage 10: Opening Night

* A second game, that you write without touching the engine.  Whatever you have to change is what was wrong with it.
* A binary, with no model in it, for somebody who's never heard of Lisp

## Example Implementation 3.9.3

*To be written with the chapter.*

## Extra Credit Project 3.9.4

**Computer, Add a Door**

* Talking to it while you're standing in it: plain English in, a change to the script out
* The model edits the script, not the world, so that every change can be read, checked and undone
* The safeties: what no request may do, however politely it's put.  Nobody gets to take away the exit.
* People in the scene who can improvise, but only about what's in the script, and only as themselves

## Extra Credit Project 3.9.5

**Somebody Else's Furniture**

* Models from Blender, in glTF, beside the ones made of boxes
* Working out how big they are and which way is up, since the file doesn't always say
* Choosing one by what it looks like the script means, and saying where it came from and what its licence is

<ul class="pager">
  <li class="previous"><a href="/book/3-08-00-graphics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-00-audio/">Next &raquo;</a><li>
</ul>
