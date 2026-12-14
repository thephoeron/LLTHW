<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-06):</strong> Chapter 1.12 has been written as one file per exercise, starting at <code>1-12-00-text-adventure.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: A Simple Text Adventure</li>
</ol>

## Chapter 1.12 --- Extra Credit

# A Simple Text Adventure

> "Morals&mdash;all correct moral laws&mdash;derive from the instinct to survive. Moral behavior is survival behavior above the individual level."
> <footer>Robert A. Heinlein, <em>Starship Troopers</em></footer>

<!-- To be verified by the author (2026-12-06): this epigraph's wording and its attribution to Starship Troopers have not been checked against the book. -->

Now that you're about half-way through Part One, it's time to have a little fun and write a game.  You now know how to write your own functions to extend the Lisp language, write macros that expand into the code you need at compile-time, store your data in variables, prompt your users for input, and do some fun stuff with math and strings---so now it's time to put it all together to write a classic console text-based Adventure game that you can share with your friends, family, and other L(&lambda;)THW students.

A really important aspect of this chapter is to write a game of your very own---but first you need to understand the steps required to write a game of any kind.  So this chapter builds two games at once.  In each exercise, follow along with me and implement one step of my game exactly as I have, sticking to the five steps of the Hard Way methodology as normal; then, at the end of the exercise, do the same step for your own game, with your own theme, story, characters, and world.  Get creative with the code---experiment, innovate, and don't be afraid to break the program; take this as an opportunity to practice your debugging skills too.  Once your game works, you may want to go through the chapter a second time to polish it.

My game is a homage to the novel this chapter's epigraph comes from: troopers in powered armour, dropping from orbit onto a planet held by giant bugs.  Its story, characters, and places are all original, though, and borrow only the spirit of the book---it's just a fun, practical example to build on.  Your game should be an original story too, rather than a retelling of a book, film, or game you love.  Not only is that more rewarding, it means your game is truly yours to share.

Once you can play through your own game from beginning to end, share it: with your friends and family, on social media, or in a repository on GitHub or a similar site.  But remember, no cheating!  Make sure you've finished your own game, and played it through successfully, before you poke around in other people's code for ideas.

<div class="alert alert-info">
  <strong>Note:</strong>
  <p>This chapter will guide you through writing a straightforward, hard-coded game; in other words, it will have to be recompiled every time you make a change to the source.  This doesn't necessarily represent best practices for game development.  In Parts Two and Three, alternate implementations of game engines will be presented that will load game resources on the fly from your computer's file system, so that you only have to re-compile the game when you change the program logic, and not the game content.
</div>

This chapter will contain exercises on:

* ASCII Art and Title Screens
* The Game Loop
* Theme, Story, and Characters
* The Game World
* Movement in the Game World
* Looking and Examining
* Defining Commands with a Macro
* Collecting and Using Items
* Non-Player Characters
* Quick and Dirty AI Enemies
* Winning and Losing
* Running Your Game

## Exercise 1.12.1

**ASCII Art and Title Screens**

```lisp

```

## Exercise 1.12.2

**The Game Loop**

```lisp

```

## Exercise 1.12.3

**Theme, Story, and Characters**

```lisp

```

## Exercise 1.12.4

**The Game World**

```lisp

```

## Exercise 1.12.5

**Movement in the Game World**

```lisp

```

## Exercise 1.12.6

**Looking and Examining**

```lisp

```

## Exercise 1.12.7

**Defining Commands with a Macro**

```lisp

```

## Exercise 1.12.8

**Collecting and Using Items**

```lisp

```

## Exercise 1.12.9

**Non-Player Characters**

```lisp

```

## Exercise 1.12.10

**Quick and Dirty AI Enemies**

```lisp

```

## Exercise 1.12.11

**Winning and Losing**

```lisp

```

## Exercise 1.12.12

**Running Your Game**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-11-20-macros-combinators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-00-namespaces/">Next &raquo;</a><li>
</ul>
