<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Term Projects in Part Two</li>
</ol>

## Exercise 2.30.1

# Term Projects in Part Two


This Term Project works the way Chapter 1.30's did.  You build my project alongside your own, one step per exercise: first my step, typed in as I wrote it, following the five steps of the Hard Way as usual; then the same step for your project, under the heading at the end of the exercise.  The chapter's three Challenges are stages of the project, and each one's guidance tapers: its first exercises give you the code, and its last, the *capstone*, gives you only a goal and the checks your code has to pass, and leaves the design and the code to you.  The checks work as they did in Chapter 1.30, with `run-checks`, comparing each form's value with the one expected, using `equal`.

What's different is the range.  Part One taught you one language; Part Two taught you to program in a dozen ways with it, and a program worth writing uses several of them at once, each where it fits.  So each exercise of this project is built on one of Part Two's chapters, and names it, and three of them use code you wrote yourself, earlier in Part Two: your Datalog engine from Chapter 2.13, your probabilistic programming library from Chapter 2.17, and your cells from Chapter 2.11.  If you skipped any of those exercises, go back and do them now; the project adopts the files you wrote there.

My project is a *watch bill* for the *Rodger Young*, the corvette transport that carries Rasczak's Roughnecks in *Starship Troopers*: the table, posted on a ship, that says who stands each watch of the day, at each station.  The ship's day is six watches of four hours, and two stations need someone on every watch, the bridge, by a qualified pilot, and the engines, by a qualified engineer.  Seven troopers share them, of different ranks and skills: Lieutenant Rasczak, Sergeant Jelal, Corporals Carmen and Ace, Lance Corporal Shujumi, and Privates Rico and Flores.  Nobody may stand two watches in a row, and nobody may stand more watches than a day's fatigue limit allows.  By the end of the chapter, the watch bill plans itself, runs its watches in threads, keeps a live status board, follows a language of standing orders, and passes its own tests from a fresh Lisp.

Your project should be a schedule of your own, with the same shape: *people*, with skills and seniority; *duties*, which need particular skills; *rules* about who can take which duty, and when; and *limits* on how much anyone can do.  A rota for a hospital ward, shifts at a café, volunteers for a festival, referees for a tournament, or the chores of a shared house all fit, and so does anything else where people, duties, rules and limits meet.

Write down your choice now: your people, their skills, your duties, your rules and your limits.  Every exercise after this one asks you to build a part of it.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-00-review/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-02-setup/">Next &raquo;</a><li>
</ul>
