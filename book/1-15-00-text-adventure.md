<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Midterm Project: A Simple Text Adventure</li>
</ol>

## Chapter 1.15 --- Midterm Project

# A Simple Text Adventure

> "Morals&mdash;all correct moral laws&mdash;derive from the instinct to survive. Moral behavior is survival behavior above the individual level."
> <footer>Robert A. Heinlein, <em>Starship Troopers</em></footer>

<!-- To be verified by the author (2026-12-06): this epigraph's wording and its attribution to Starship Troopers have not been checked against the book. -->

Now that you're about half-way through Part One, it's time for your Midterm Project---and to have a little fun and write a game.  You now know how to write your own functions to extend the Lisp language, write macros that expand into the code you need at compile-time, choose between alternatives with conditionals, store your data in lists and hash tables, keep your names safe in packages, prompt your users for input, and do some fun stuff with math and strings---so now it's time to put it all together to write a classic console text-based Adventure game that you can share with your friends, family, and other L(&lambda;)THW students.

### Projects and Exercises

Up to now, you've learned Lisp one exercise at a time.  Each exercise shows you one idea on its own: you type in a few forms, see what Lisp does with them, and work out why.  When your output matches mine, you've got it.

A *project* works differently.  It builds one larger program over many steps, and each step uses what you learned in earlier chapters, often several of them at once.  Every step is still an exercise, and you still follow the five steps of the Hard Way in each one; but the steps add up to a program that runs on its own.  And because you'll build a project of your own alongside mine, most of the decisions about your version are yours to make: what it does, how it fits together, what to call things.  No transcript can show you what your own game should print.  You'll know it works when you can play it from beginning to end, and you'll find and fix its bugs yourself.

This is the first of two Midterm Projects, one halfway through each of Parts One and Two.  Like the chapters around it, a Midterm is required, and later chapters build on it.  From here on, other chapters can be projects too.  Apart from the second Midterm and the Term Project that closes each Part, they're marked Extra Credit: you can skip those, and no required chapter depends on them.  A Term Project reviews its whole Part in a single project, and adds three Challenges that ask you to design more of the work yourself.  Part Three is made entirely of projects, each paired with a Case Study of the real-world problem it solves.

A really important aspect of this chapter is to write a game of your very own---but first you need to understand the steps required to write a game of any kind.  So this chapter builds two games at once.  In each exercise, follow along with me and implement one step of my game exactly as I have, sticking to the five steps of the Hard Way methodology as normal; then, at the end of the exercise, do the same step for your own game, with your own theme, story, characters, and world.  Get creative with the code---experiment, innovate, and don't be afraid to break the program; take this as an opportunity to practice your debugging skills too.  Once your game works, you may want to go through the chapter a second time to polish it.

My game is an homage to the novel this chapter's epigraph comes from: troopers in powered armour, dropping from orbit onto a planet held by giant bugs.  Its story, characters, and places are all original, though, and borrow only the spirit of the book---it's just a fun, practical example to build on.  Your game should be an original story too, rather than a retelling of a book, film, or game you love.  Not only is that more rewarding, it means your game is truly yours to share.

Once you can play through your own game from beginning to end, share it: with your friends and family, on social media, or in a repository on GitHub or a similar site.  But remember, no cheating!  Make sure you've finished your own game, and played it through successfully, before you poke around in other people's code for ideas.

<div class="alert alert-info">
  <strong>Note:</strong>
  <p>This chapter will guide you through writing a straightforward, hard-coded game; in other words, it will have to be recompiled every time you make a change to the source.  This doesn't necessarily represent best practices for game development.  In Parts Two and Three, alternate implementations of game engines will be presented that will load game resources on the fly from your computer's file system, so that you only have to re-compile the game when you change the program logic, and not the game content.
</div>

This chapter contains:

* [ASCII Art and Title Screens](/book/1-15-01-title-screens/)
* [The Game Loop](/book/1-15-02-game-loop/)
* [Theme, Story, and Characters](/book/1-15-03-story/)
* [The Game World](/book/1-15-04-world/)
* [Movement in the Game World](/book/1-15-05-movement/)
* [Looking and Examining](/book/1-15-06-looking/)
* [Defining Commands with a Macro](/book/1-15-07-command-macro/)
* [Collecting and Using Items](/book/1-15-08-items/)
* [Non-Player Characters](/book/1-15-09-people/)
* [Quick and Dirty AI Enemies](/book/1-15-10-enemies/)
* [Winning and Losing](/book/1-15-11-winning-losing/)
* [Running Your Game](/book/1-15-12-running/)

<ul class="pager">
  <li class="previous"><a href="/book/1-14-17-generalized-reference/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-01-title-screens/">Next &raquo;</a><li>
</ul>
