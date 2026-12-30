<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Midterm Project: An Improved Text Adventure Engine</li>
</ol>

## Chapter 2.16 --- Midterm Project

# An Improved Text Adventure Engine

> TODO(epigraph): <em>The Moon Is a Harsh Mistress</em>, "Oratory is a null program.".
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): this epigraph's wording, and the names my game borrows from the book (Luna, Mike, the warrens), have not been checked against it. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's points: a reward after hard work; an engine that builds games from plain-text scripts, general enough to extend later; a world in which everything is interactive and built dynamically; tracking the player's journey and what changed since a visit, and who changed it; puzzles; NPCs that can do what the player can, deciding for themselves; saved games; and CLOS for the engine.  Corrected: the old last paragraph said this isn't a book on AI and would use techniques without explanation; Chapter 2.15 now teaches the agents the NPCs are built from, so the chapter explains them.  As the Writing Plan records, the engine's own concepts become fully first-class here, taking Chapter 1.15's defcommand all the way (the Phoeron, 2026-12-23), and Extra Credit Exercises 2.16.22 and 2.16.23 cover their web material in full rather than build on Chapter 1.22, which is Extra Credit (Decision 28).  The old Extra Credit title "An Asynchronous Web App and Database" is now "A Web App and a Database", since Hunchentoot is threaded, as Chapter 2.9 explains; marked for the author's review. -->

You've been working hard through the first half of Part Two, and it's time to reward yourself with some more fun.  In Chapter 1.15, you wrote a text adventure as one program, with its rooms and items and people written into the code.  This Midterm Project takes everything you've learned since, and builds a *game engine*: a program that plays any text adventure you like, built from a plain-text game script, so that writing a new game means writing a new script, not a new program.  The engine should also be general enough to grow later, with graphics, sound or a web page, while the games stay plain text.

A good adventure makes everything in it interactive.  Players expect to be able to do something with everything they see, and like to be rewarded for their curiosity; so the engine builds the world dynamically, from its objects, characters and rooms, and describes it from what's actually there, rather than from fixed paragraphs.  When an object appears in a room, or a character walks in, the player sees it.  The engine keeps track of the player's journey, says what has changed since their last visit to a place, and distinguishes changes they made from changes others made.  It supports puzzles, with conditions and events, so that later challenges can depend on earlier ones, and grow with the player's progress.  Its characters, built as the agents of Chapter 2.15, can do anything the player can, and decide for themselves, with attitudes that change with how they're treated.  And games can be saved, and picked up again later, with the techniques of Chapter 2.13.

That sounds like a lot of work, and Lisp makes it manageable.  The engine is written with CLOS, and goes further than Chapter 1.15 did in one direction in particular: there, `defcommand` made commands feel like part of the language, but they were functions in a hash table; here, every concept of the engine, rooms, items, characters and commands included, is a first-class object, with a class, so that games can extend the engine with new kinds of thing, and new behaviour, by defining classes and methods.  The game script is the engine's language, and it's called Promptbook, after the copy of a play that's kept beside the stage, with every entrance, cue and prop written into it.  A script is read safely and checked before the game starts, and the `game` form lets you write a game in Lisp source, with the same checks done at macroexpansion time.

As in Chapter 1.15, this chapter builds two games at once.  Mine is set in the warrens of Luna, after the novel this chapter's epigraph comes from, with a story of its own: you play a computer technician who must reach the Authority's computer before the Warden's men do.  Yours is the game you wrote in Chapter 1.15, moved onto the engine and made better, or a new one, if you'd rather.  Each exercise does one step of the engine, and of my game, and ends with the same step for yours.

This chapter contains:

* [From Game to Engine](/book/2-16-01-engine/)
* [First-Class Concepts](/book/2-16-02-first-class/)
* [Rooms, Items and Characters](/book/2-16-03-hierarchy/)
* [Commands as Objects](/book/2-16-04-commands/)
* [The Parser](/book/2-16-05-parser/)
* [Actions as Generic Functions](/book/2-16-06-actions/)
* [The Game World](/book/2-16-07-world/)
* [Navigation](/book/2-16-08-navigation/)
* [Describing the World](/book/2-16-09-describing/)
* [Promptbook: The Game Script](/book/2-16-10-script/)
* [Loading a Script](/book/2-16-11-loading/)
* [Checking a Script](/book/2-16-12-checking/)
* [Puzzles and Conditions](/book/2-16-13-puzzles/)
* [Events](/book/2-16-14-events/)
* [Characters as Agents](/book/2-16-15-characters/)
* [Attitudes](/book/2-16-16-attitudes/)
* [Saving Games](/book/2-16-17-saving/)
* [Loading Saved Games](/book/2-16-18-loading/)
* [Playing Through](/book/2-16-19-playing-through/)
* [Testing a Game](/book/2-16-20-testing/)
* Extra Credit: [Multi-User Dungeons](/book/2-16-21-mud/)
* Extra Credit: [A Web App and a Database](/book/2-16-22-web/)
* Extra Credit: [Accounts and Authentication](/book/2-16-23-accounts/)
* Extra Credit: [Auto-Save](/book/2-16-24-auto-save/)

<ul class="pager">
  <li class="previous"><a href="/book/2-15-21-learning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-01-engine/">Next &raquo;</a><li>
</ul>
