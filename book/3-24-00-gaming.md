<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Game Development: Worlds From a Script</li>
</ol>

## Chapter 3.24

# Game Development: Worlds From a Script

> "For modern man one of the most troubling aspects of eternity lies in getting used to the slippery quality of time."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline rewritten on 2026-12-25 (STYLE.md, Section 9), at the Phoeron's direction: Chapter 2.25 stays the 2D game chapter, and this one becomes a 3D game engine that takes a plain-text script, in the style of a screenplay, and makes a game from it, the way that holodecks are programmed in Star Trek, with a mix of prefabs, procedural generation and AI. The same day, he moved it from 3.9 to 3.24, right after Production Systems, so that it can make full use of pathfinding, planning, scheduling and AI; Chapters 3.10 to 3.24 each moved down by one. He approved this version the same day. Stage 11, The Score, was added after that, at his request; whether a language model can choose a fitting style is to be prototyped before drafting. Screenshots follow STYLE.md, Section 5: each stage that changes the picture ends with one.

Requires Chapters 1.27, 2.15 and 2.16, and 3.9, 3.11, 3.16, 3.17, 3.20, 3.21, 3.22 and 3.23. None of them is Extra Credit. It must not depend on Chapter 2.25, which is. Pathfinding for game characters was an Extra Credit Project of Chapter 3.17, and is Stage 8 here now.

Checked on 2026-12-25. Trial isn't abandoned: its repository on GitHub was archived in May of 2026 because the project moved to Codeberg, and Ultralisp's copy of it is from December 8. Its guide asks for SBCL, and for the Shirakumo dist in place of Quicklisp's own; that dist couldn't be reached from here, so the pieces came from Ultralisp, Quicklisp and GitHub. It needs at least 2 GB of heap, so SBCL has to be started with a larger one. Install it from the Shirakumo dist when drafting, on all three platforms.

Tested the same day with a prototype in SBCL 2.6.11: a screenplay of three scenes, in a subset of Fountain, becomes three furnished 3D scenes, drawn by Trial 1.2.1 with OpenGL 3.3 in software. It uses eleven kinds of prefab, and two kinds of thing that grow from a seed, palm trees and buildings. Building it from 500 different seeds places about 19,500 things; every one can be reached by the player, one scene out of 1,500 had something that it couldn't fit, and the same seed gives the same scenes every time. In the same 1,500 scenes, A* found somebody a way to the door 1,498 times, never through the furniture, in 0.7 milliseconds on average; the other two were walled in, which the engine has to notice. A search of a game's states finds the moves that win it, and finds that there aren't any when the key is locked in behind its own door. The same screenplay, turned into Promptbook, passes the checks of Chapter 2.16's engine and plays there, unchanged. A gate for models that are proposed for unknown words refused five bad ones and accepted a good one, a cuckoo clock.

Not tested: a real language model (the cuckoo clock was written by hand); connecting any of this to the planner, the scheduler, the rules or the model checker of the earlier chapters, none of which is written yet; walking around in the scene, physics, sound, characters that move on the screen, changing the world while it runs, and shipping a binary; Windows and macOS. In the prototype, somebody who's in two scenes only exists in the first one, and a thing with two words in its name can only be taken by typing the hyphen. Names come from Job: A Comedy of Justice, to be confirmed against the book. The first three paragraphs of the introduction are the Phoeron's, from before the Part Three rescoping. -->

Game development is a highly competitive industry; there are a lot of development platforms and technology-stacks available for the would-be game developer, and all of them have their own particular strengths and advantages.  If you want an out of the box solution, and are working with 3D artists to create your assets, you will get everything you need with popular frameworks such as the Unreal Engine, or Unity3D; but creating a commercial platformer is not the only reason developers get into game development.  Sometimes, you just want to create something for yourself and your friends---and you want the satisfaction of knowing you did it your own way.

Game development in Lisp has many options, and offers the unique strength that you can program everything---even the graphics and audio.  You don't need to work with a team of asset creators and audio engineers, you can do everything yourself with pure Lisp code.  Naturally, game development on any platform is still a lot of work---but building a 3D platformer in 100% Lisp source code requires no more effort than a game built in Unity3D, and as a programmer, you may find the pure source code approach more intuitive.  That being said, Lisp doesn't stop you from working with a 3D artist to create your assets; you can adopt the approach that works best for you.

To create the immersive worlds of today's platformer games, you will have to start thinking in terms of spatial geometry and perspective.  The goal is not to programmatically recreate the material world from the atomic level up---the goal is to create the *effect* of the material world with adequate simulations, using physics and animation to create your scenes.  Game development is very math-heavy, but if you paid close attention in the preceding material from Part Two of this book, you'll have all the tools you need.

In this chapter, you won't make a game.  You'll make the thing that makes them.  You type a script, in plain text, set out like a screenplay: a beach, by day; a table, with a brass key on it; five palm trees along the shore, and somebody waiting for you.  Your engine reads it, builds it in three dimensions, and lets you walk in.  If you've ever watched somebody on *Star Trek* step up to the holodeck and tell the computer what they want, that's what we're after---with better odds that the door still opens afterwards.

Everything that you've built since Chapter 3.16 ends up in here.  The search that found a deadlock in a spacecraft will tell you whether your game can be won.  The one that drove you across town will get somebody around a table.  The planner that got a rover through its day will get a cook through his, the scheduler will settle who has the sink, the rules will decide what happens when the player does something that isn't in the script, and the assistant that wasn't allowed to make things up will have a speaking part.

This chapter contains:

* Case Study 3.24.1: Tell Me a Place
* Project 3.24.2: An Engine That Reads Screenplays
* Example Implementation 3.24.3
* Extra Credit Project 3.24.4: Somebody Else's Furniture
* Extra Credit Project 3.24.5: Stairs

## Case Study 3.24.1

**Tell Me a Place**

<!-- To check against the primary sources when drafting: Coyne and Sproat, "WordsEye: An Automatic Text-to-Scene Conversion System" (SIGGRAPH, 2001), whose first footnote says that all of it but the tagging and parsing is written in Common Lisp; Winograd's SHRDLU (1972); Yang et al., "Holodeck: Language Guided Generation of 3D Embodied AI Environments" (CVPR, 2024; arXiv:2312.09067, whose second version, of April 2024, is to be compared with the published one); and the Fountain syntax at fountain.io; and, for people in games, Orkin, "Three States and a Plan: The A.I. of F.E.A.R." (Game Developers Conference, 2006), and Mateas and Stern on Façade (2005). -->

* The problem: worlds are the expensive part of a game, and most of the work is furniture
* Three ways to fill a room, and what each is bad at: **prefabs**, made once by hand and used everywhere; **procedural generation**, which never runs out and never has anything to say; and **AI**, which knows what belongs in a kitchen, but not whether you can get to the sink
* Lisp was here first: **SHRDLU**, which understood orders about a table of blocks, and **WordsEye**, from AT&T Labs, which turned sentences into 3D scenes, and was written in Common Lisp
* Where it's got to: a research system named **Holodeck** has a language model choose the floor plan and the furniture, and a solver work out where it all goes.  Notice which one of them is trusted with the arithmetic.
* The people are harder than the furniture.  **F.E.A.R.** gave its soldiers a planner descended from STRIPS, the one that you met in Chapter 3.20, and **Façade** gave a whole evening to a director that decided what should happen next.
* Scripts that people already write: the screenplay, which has had a hundred years to work out how to say where we are, who's there, and what happens, and **Fountain**, a plain-text format for them that any editor can open
* Open source, in Lisp: **Trial** (zlib), written in Common Lisp and in active development, on Codeberg.  The copy on GitHub is an archive, which makes it look abandoned.  Commercial games have been built on it: **Kandria** and **Eternia: Pet Whisperer**.
* Third-party engines: **Godot** (MIT), **Unity** and **Unreal Engine** (commercial; terms checked when drafting)
* In the first person, for the second half: where expertise matters, which is in what you do with a word that nobody knows.  An engine that stops at the first surprise is no fun to write for.  I'd rather have a bright pink box in the middle of the room, with a note saying what it was supposed to be, than an error message.

## Project 3.24.2

**An Engine That Reads Screenplays**

### Requirements

* Reads a plain-text screenplay: where we are, day or night, who's there, what's there, what they say, and when to cut to the next scene
* Builds each scene in three dimensions, and lets the player walk around in it
* Finds each thing in the script the cheapest way that works: a prefab, then a generator, then a language model, and then a box with its name on it.  It never refuses to start because of a word.
* Puts things where the script says, without putting two of them in the same place, and makes sure that the player can get to everything that matters
* Makes the same world from the same script and the same seed, every time
* Writes down everything that a model came up with, in plain text, beside the script, so that the game can be read, changed and played without the model
* Runs on the rules of Chapter 2.16's engine: taking things, using them, talking to people, and winning
* Proves that the game can be won, before anybody plays it, and shows how
* Fills the scenes with people who have somewhere to be and something to do, who get there without walking through the table, and who change their plans when you get in the way
* Keeps the story going when the player wanders off the page
* Lets them talk, about what they know, and nothing else
* Works out from the script what kind of music each scene wants, and scores it, with nobody writing a note
* Changes while you're standing in it, when you ask, in plain English
* Has two games written for it, one of mine and one of yours, and a binary that you can give to somebody

### Tools

* SBCL, which Trial's own guide asks for, with a larger heap than it starts with
* Open source: **Trial**, from the Shirakumo dist for Quicklisp, which its developers keep up to date, with **Harmony** for sound
* Your engine from Chapter 2.16, and its script language, Promptbook
* Your own work from Part Three: the model checker of Chapter 3.16, A\* from Chapter 3.17, the planner of Chapter 3.20, the scheduler of Chapter 3.21, the assistant of Chapter 3.22, and the rule engine of Chapter 3.23
* FiveAM, for the tests
* The language model that you used in Chapter 3.22, on your own computer or somebody else's.  The engine, and every game that's finished, works without one.

### Building It

#### Stage 1: The Page

* A screenplay in Fountain: headings, action, names, speeches, and cuts, and keeping track of which line everything came from
* From "a brass key is on the table" to a thing, a relation, and another thing, with a small vocabulary: numbers, colors, materials, *on*, *beside*, *behind*, *against*, *along*
* The sentences that you don't understand: keeping them, saying so, and going on
* What you're leaving out, and why a small part of a real format is better than a whole one of your own

#### Stage 2: An Empty Stage

* A window, a floor, a light, and a camera, with Trial
* What an engine does for you, and where your own code goes
* Walking around in it, at the same speed on every computer, and not through the walls

#### Stage 3: Prefabs

* A table as a function that returns boxes, and why that's enough to start with
* A library of them, with sizes, so that a later stage knows what fits
* The script says *settee*, and you have a bench: finding the nearest thing to a word that you don't have (pointing back to Chapter 3.11)
* The pink box

#### Stage 4: Things That Grow

* Palm trees and buildings, from a seed, and no two alike
* Wind, dunes, and the things that make it look as if somebody's been here
* The same seed, the same world, and how one stray random number ruins that

#### Stage 5: Putting It Together

* Finding a place for everything: try, check, and try again
* Things on top of other things, and things that have to wait for something else to be there first
* Building the same script five hundred times, without a window, to find the seed that breaks it

#### Stage 6: Asking for Help

* A cuckoo clock, which nobody made a prefab for, and asking a language model for one in your own language of boxes
* The gate: it's only numbers, it's only boxes, and it fits in its own size.  Nothing that a model writes is ever run.
* Saving what came back beside the script, so that you only ever ask once, and so that you can fix it by hand
* What it's good at, which is what belongs in a kitchen, and what it isn't, which is where the kitchen's walls are

#### Stage 7: Can It Be Won?

* The same script, turned into Promptbook, and played as a text adventure on the engine that you've already written: two views of one world, so that when you pick up the key in one of them, it's gone from the other
* The game as a state space, and winning as a state in it (pointing back to Chapter 3.16)
* The key that's locked in behind its own door, found by your model checker before anybody plays
* The nastier kind: a game that you can win, until you drop the wrong thing in the sea

#### Stage 8: Somewhere to Go

* The floor as a grid, with the furniture as holes in it, and A\* from Chapter 3.17, with a heuristic for eight directions
* Smoothing the path, since nobody walks in zigzags
* Someone who's in the way, and someone who's walled in
* A budget: so many steps of search in each frame, shared between everybody who's thinking

#### Stage 9: Something to Do

* People with goals, and a planner to reach them with: the cook wants the plates clean, and somebody's taken the sponge (pointing back to Chapter 3.20)
* A day for each of them, and one sink between them (pointing back to Chapter 3.21)
* The player takes the sponge.  Repairing the plan, instead of starting the day again.
* Doing as little thinking as you can get away with, for the people that nobody's looking at

#### Stage 10: The Director

* Rules that watch the world, and give the cues: who comes in, when it rains, and when to cut (pointing back to Chapter 3.23)
* What the script needs to happen, and what the player's doing instead
* Three ways to bring somebody back to the story, and leaving them alone, which is the fourth
* Asking the rules why that just happened

#### Stage 11: The Score

* What kind of music does this scene want?  Finding out the cheapest way that works, like the furniture: what the script asks for, such as a slow waltz on the radio; then rules that read the heading, the time of day and the words; then a language model; and then something plain, so that there's always a score
* What comes out is a piece in Oscar, from Chapter 3.9: a scale, a tempo, a few instruments, and how busy it is.  The model never writes a note.  Its answer is checked, and saved beside the script, so that you can read it, and fix it by hand.
* A tune for each person, made from a seed, that comes back when they do, and comes back slower, or in a minor key, when things are going badly for them
* One score instead of a playlist: scenes that share a key and some instruments, so that you can cut from one to the next and still be in the same film
* The script chooses the style, and the director turns the tension
* Knowing when to shut up.  Some scenes only want the wind.
* Playing somebody three scores and showing them one scene, to see whether they pick the right one

#### Stage 12: Something to Say

* The lines in the script, word for word, when they're called for
* The questions that the script never thought of, answered by the assistant of Chapter 3.22, with a different knowledge base for each person: what they've seen, and what they've been told
* Checking every answer against the world before it's spoken.  Nobody mentions a door that isn't there.
* A few lines written in advance, for when there's no model, or it takes too long

#### Stage 13: Computer, Add a Door

* Talking to the engine while you're standing in what it made: plain English in, a change to the script out
* The model edits the script, not the world, so that every change can be read, checked and undone, and goes through every stage before this one, including whether it can still be won
* The safeties: what no request may do, however politely it's put.  Nobody gets to take away the exit.

#### Stage 14: Opening Night

* The noises, from Chapter 3.9: footsteps, a door, the sea.  And a title.
* A second game, that you write without touching the engine.  Whatever you have to change is what was wrong with it.
* A binary, with no model in it, for somebody who's never heard of Lisp

## Example Implementation 3.24.3

*To be written with the chapter.*

## Extra Credit Project 3.24.4

**Somebody Else's Furniture**

* Models from Blender, in glTF, beside the ones made of boxes
* Working out how big they are and which way is up, since the file doesn't always say
* Choosing one by what it looks like the script means, and saying where it came from and what its licence is

## Extra Credit Project 3.24.5

**Stairs**

* Floors that aren't flat, and why a grid gives up
* Navigation meshes: a few large shapes in place of thousands of small squares, and the same search over them
* Jumping ahead on a grid instead, with jump point search (Harabor and Grastien, 2011), and measuring which one your scenes need

<ul class="pager">
  <li class="previous"><a href="/book/3-23-00-production-systems/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-25-00-compilers/">Next &raquo;</a><li>
</ul>
