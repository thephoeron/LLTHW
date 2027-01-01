<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-09-00-audio/">Generative Audio</a></li>
  <li class="active">Sound in Software</li>
</ol>

## Case Study 3.9.1

# Sound in Software

<!-- Sources checked on 2026-12-31: Hiller and Isaacson, the Illiac Suite's foreword and the summary of its experiments in Charles Ames' survey of automated composition (Leonardo, 1987); Karplus and Strong, Computer Music Journal 7(2), 1983, pages 43 to 55, and Jaffe and Smith, pages 56 to 69 of the same issue; Toussaint, "The Euclidean Algorithm Generates Traditional Musical Rhythms", BRIDGES 2005, and Bjorklund's work at the Spallation Neutron Source, as Toussaint and Demaine and others describe it; Cope's Experiments in Musical Intelligence, as 20,000 lines of Lisp in 2001, in Wikipedia's article, and in Common Lisp on the Mac, in Eleanor Selfridge-Field's lecture notes (2023); OpenMusic's licence and its move to LispWorks in 2007, in its repository and LispWorks' success story; Incudine's licence and its need for SBCL, on its site; Clamps, in Orm Finnendahl's announcement of June 2026 and its documentation; Opusmodus' prices and platforms, on its pricing page (a copy retrieved on 2026-12-22); and the authors and licences of CL-Collider, CL-Patterns, Harmony, cl-mixed and midi, in their system definitions in the 2026-12-26 Quicklisp dist.  From the author's and Claude's knowledge, not checked against a primary source, TODO(verify): Chowning (1973), Schroeder (1962), Xenakis' Formalized Music, Reich's It's Gonna Rain (1965), Eno's Music for Airports (1978), SuperCollider's licence and author, Common Lisp Music's description, and the paragraph on neural networks. -->

Sound, to a computer, is a lot of numbers, and a deadline.  To play a minute of music in stereo, it has to come up with 5,292,000 of them, 44,100 a second for each ear, and hand each batch to the sound card before the card runs out; if it's late even once, by a few thousandths of a second, you hear it, as a click or a gap, and no amount of speed afterwards makes up for it.  Everything else in audio programming is done around that deadline.

Inside the deadline, there are two jobs: making a **sound**, the numbers themselves, and deciding **which sound comes next**, a note, a chord, a drum, or silence.  Most software does one: synthesizers and audio libraries make sounds that a person, or a score, chooses; composing programs choose notes for an instrument to play.  *Generative* audio does both, and lets the program decide.

It's as old as computer music.  In 1956 and 1957, Lejaren Hiller, a chemist who also composed, and Leonard Isaacson programmed the ILLIAC I at the University of Illinois to write a string quartet, the *Illiac Suite*.  The computer picked notes at random, and threw out every one that broke a rule of counterpoint, starting again when it got stuck; the later movements tried rhythms and dynamics, and then Markov chains.  It's generally agreed to be the first score composed by a computer, and its method, chance filtered by rules, is the one that you'll use for four voices in Stage 7.

What people found since:

* **Iannis Xenakis**, an architect and composer, wrote music as clouds of notes, whose density and spread were governed by probability, rather than as lines of tune, and described how in *Formalized Music*.
* **Steve Reich** played two copies of the same tape loop, of a preacher saying *it's gonna rain*, on two machines that didn't quite run at the same speed, in 1965, and let them drift apart and together: music made by a process, not by choosing notes.
* **Brian Eno** made *Music for Airports*, in 1978, from tape loops of different lengths, which hardly ever line up the same way twice, and called it *ambient*: music meant to be ignorable as well as interesting.
* **David Cope** wrote *Experiments in Musical Intelligence*, from the 1980s on, in Common Lisp: it analysed a composer's works, and recombined them into new ones in the same style.  Audiences who were asked to tell its Bach from Bach's often couldn't, which upset a great many people, and taught everybody something about what style is.

Where it's used now:

* **Games**, whose music has to last as long as the player does, and change with what happens, which music written in advance can only do by cutting from one recording to another.
* **Installations**, which play for months, and should never repeat.
* **Apps** for sleeping, focusing and relaxing, which play for hours, and shouldn't be noticed.
* **Live coding**, where the code is projected on a screen at a concert, and the performer writes and changes the program that's playing, in front of the audience.

Lisp was there early, and never left.  Open source:

* **Common Music** (LLGPL), by Rick Taube, for composing by algorithm, and **Common Lisp Music**, by Bill Schottstaedt, a synthesis language in the family of Max Mathews' Music V, both from Stanford's CCRMA
* **OpenMusic** (GPL 3), from IRCAM, in Paris, where you compose by wiring boxes together, and which has been developed in LispWorks since 2007
* **Incudine** (GPL 2 or later), by Tito Latini, for building synthesizers down to the sample, in Lisp, in real time, on SBCL only
* **CL-Collider** (public domain or 0-clause MIT), by Park Sungmin, which drives **SuperCollider**, a separate audio server, from Lisp; and **CL-Patterns** (MIT), by modula t., for sequences, after SuperCollider's own patterns
* **Harmony** and **cl-mixed** (zlib), by Yukari Hafner, for playing and mixing sound in games
* **Clamps**, by Orm Finnendahl, which puts Incudine, Common Music and others together into one environment for composing and performing, and was announced in June 2026

Commercial, in Lisp:

* **Opusmodus**, a composing environment whose scores are Common Lisp, with notation and analysis built in, for macOS and Windows: £399 for a permanent licence, £250 for an academic one, with a 30-day trial.

And there's the other kind of generating, which you've heard of: neural networks that have listened to a great deal of recorded music, and make new recordings from a sentence describing what you want.  They're impressive, and they work differently from everything in this chapter: they make the sound directly, rather than deciding on notes, so you can't ask one why it played that note, or have it change key exactly when the player opens a door, or make the same piece twice from a number.  Whose music they listened to, and on what terms, is still being argued about, in courts as well as online.

The rest of this Case Study is what I think.

Pure chance sounds like somebody falling down the stairs with a piano.  Pure chance with a nice reverb on it sounds like somebody falling down the stairs with a piano in a cathedral.  What makes generative music sound like music is in what you refuse to leave to chance: the scale, the rules of harmony, the habits of tunes that people already love, the form that brings a section back, the curve of tension that makes it go somewhere, and the ending.  That's where expertise matters, and it's why this chapter spends as long on rules and structure as on sound.  Every stage of the Project gives the program a little less freedom, and the music gets better each time.

And the best of it, for me, is in knowing when to break one.  A rule that's never broken is a style; the piece that surprises you is the one where a chord went somewhere it wasn't supposed to, or a tune remembered too much, or two loops happened to line up.  You can't write that in, but you can leave room for it, and you can keep the seed.

<ul class="pager">
  <li class="previous"><a href="/book/3-09-00-audio/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-02-music-machine/">Next &raquo;</a><li>
</ul>
