<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.15 has been written as one file per exercise, starting at <code>2-15-00-improved-text-adventure-engine.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Midterm Project: An Improved Text Adventure Engine</li>
</ol>

## Chapter 2.15 --- Midterm Project

# An Improved Text Adventure Engine

> "Oratory is a null program."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): this epigraph's wording, and the names my game borrows from the book (Luna, Mike, the warrens), have not been checked against it. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's points: a reward after hard work; an engine that builds games from plain-text scripts, general enough to extend later; a world in which everything is interactive and built dynamically; tracking the player's journey and what changed since a visit, and who changed it; puzzles; NPCs that can do what the player can, deciding for themselves; saved games; and CLOS for the engine.  Corrected: the old last paragraph said this isn't a book on AI and would use techniques without explanation; Chapter 2.14 now teaches the agents the NPCs are built from, so the chapter explains them.  As the Writing Plan records, the engine's own concepts become fully first-class here, taking Chapter 1.15's define-command all the way (the Phoeron, 2026-12-23), and Extra Credit Exercises 2.15.22 and 2.15.23 cover their web material in full rather than build on Chapter 1.22, which is Extra Credit (Decision 28).  The old Extra Credit title "An Asynchronous Web App and Database" is now "A Web App and a Database", since Hunchentoot is threaded, as Chapter 2.9 explains; marked for the author's review. -->

You've been working hard through the first half of Part Two, and it's time to reward yourself with some more fun.  In Chapter 1.15, you wrote a text adventure as one program, with its rooms and items and people written into the code.  This Midterm Project takes everything you've learned since, and builds a *game engine*: a program that plays any text adventure you like, built from a plain-text game script, so that writing a new game means writing a new script, not a new program.  The engine should also be general enough to grow later, with graphics, sound or a web page, while the games stay plain text.

A good adventure makes everything in it interactive.  Players expect to be able to do something with everything they see, and like to be rewarded for their curiosity; so the engine builds the world dynamically, from its objects, characters and rooms, and describes it from what's actually there, rather than from fixed paragraphs.  When an object appears in a room, or a character walks in, the player sees it.  The engine keeps track of the player's journey, says what has changed since their last visit to a place, and distinguishes changes they made from changes others made.  It supports puzzles, with conditions and events, so that later challenges can depend on earlier ones, and grow with the player's progress.  Its characters, built as the agents of Chapter 2.14, can do anything the player can, and decide for themselves, with attitudes that change with how they're treated.  And games can be saved, and picked up again later, with the techniques of Chapter 2.12.

That sounds like a lot of work, and Lisp makes it manageable.  The engine is written with CLOS, and goes further than Chapter 1.15 did in one direction in particular: there, `define-command` made commands feel like part of the language, but they were functions in a hash table; here, every concept of the engine, rooms, items, characters and commands included, is a first-class object, with a class, so that games can extend the engine with new kinds of thing, and new behaviour, by defining classes and methods.  The game script is the engine's language, read safely and checked before the game starts, and the `game` form lets you write a game in Lisp source, with the same checks done at macroexpansion time.

As in Chapter 1.15, this chapter builds two games at once.  Mine is set in the warrens of Luna, after the novel this chapter's epigraph comes from, with a story of its own: you play a computer technician who must reach the Authority's computer before the Warden's men do.  Yours is the game you wrote in Chapter 1.15, moved onto the engine and made better, or a new one, if you'd rather.  Each exercise does one step of the engine, and of my game, and ends with the same step for yours.

This chapter will cover:

* Turning a game into an engine, and games into scripts
* The engine's concepts as first-class CLOS objects, including commands, as funcallable instances
* Parsing commands, and actions as generic functions
* The game world: rooms, exits, items and characters, described from what's there
* Tracking what the player has seen, and what changed since
* The game script language, read safely, validated, and checked at macroexpansion time
* Puzzles, conditions and events
* Characters as agents, with attitudes
* Saving and loading games
* Playing through and testing a game

## Exercise 2.15.1

**From Game to Engine**

What an engine is, how a game script differs from a program, and the plan for this chapter's two games.

## Exercise 2.15.2

**First-Class Concepts**

A base class for everything in the game world, and a registry that finds any of it by name.

## Exercise 2.15.3

**Rooms, Items and Characters**

The class hierarchy of the game world, and the player as a character.

## Exercise 2.15.4

**Commands as Objects**

Commands as funcallable instances, with names, synonyms and help, which games can subclass.

## Exercise 2.15.5

**The Parser**

Turning a line of input into a command and the things it names.

## Exercise 2.15.6

**Actions as Generic Functions**

Taking, dropping, opening and using, as generic functions with methods on the classes involved.

## Exercise 2.15.7

**The Game World**

A world object holding everything, and the game loop that runs it.

## Exercise 2.15.8

**Navigation**

Exits, doors and locks, and moving between rooms.

## Exercise 2.15.9

**Describing the World**

Descriptions built from what's in a room, and what has changed since the player was last there, and who changed it.

## Exercise 2.15.10

**The Game Script**

The script language: rooms, items, characters and exits, as forms in a plain-text file.

## Exercise 2.15.11

**Loading a Script**

Reading a script safely, and building the world from it.

## Exercise 2.15.12

**Checking a Script**

Validating a script before the game starts, and the `game` form, which does the same checks at macroexpansion time.

## Exercise 2.15.13

**Puzzles and Conditions**

Locked doors, hidden items and conditions on actions, written in the script.

## Exercise 2.15.14

**Events**

Things that happen on their own: triggers and timed events, after Chapter 2.11.

## Exercise 2.15.15

**Characters as Agents**

Non-player characters that perceive, decide and act, after Chapter 2.14.

## Exercise 2.15.16

**Attitudes**

Characters whose attitude to the player changes with how they're treated, and changes what they do.

## Exercise 2.15.17

**Saving Games**

Writing the state of a game to a file that a person can read.

## Exercise 2.15.18

**Loading Saved Games**

Restoring a game from a saved file into the world built from its script.

## Exercise 2.15.19

**Playing Through**

Running a whole game from a list of commands, and reading the transcript.

## Exercise 2.15.20

**Testing a Game**

Tests for the engine and for a game, with FiveAM, including a test that the game can be won.

## Extra Credit Exercise 2.15.21

**Multi-User Dungeons**

Several players in one world, each in a thread of their own.

## Extra Credit Exercise 2.15.22

**A Web App and a Database**

Playing a game in a web browser, with the games kept in PostgreSQL.

## Extra Credit Exercise 2.15.23

**Accounts and Authentication**

Players with accounts, and passwords stored safely.

## Extra Credit Exercise 2.15.24

**Auto-Save**

Saving a game after every move, without slowing the player down.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-21-learning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-0-constraint/">Next &raquo;</a><li>
</ul>
