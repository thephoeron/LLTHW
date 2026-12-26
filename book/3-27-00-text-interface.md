<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">A Text Interface for Your LispOS: Text That Knows What It Is</li>
</ol>

## Chapter 3.27

# A Text Interface for Your LispOS: Text That Knows What It Is

> "If a man walks in dressed like a hick ... he's a spaceman."
> <footer>Robert A. Heinlein, <em>Double Star</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude cut the middle out of this sentence, which is the opening line of the novel.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decisions 45, 47 and 49, and approved by the Phoeron the same day. Scope: what makes a text interface more than a screen of characters, with presentations as the central idea; the Project extends the terminal and shell of Chapter 3.26, on the 64-bit machine of Chapter 3.25, and leaves Chapter 3.28 an interface that it can put pixels underneath. Requires Chapter 3.26. -->

<!-- Epigraph to complete and verify against the book: it's the opening sentence of Double Star, shortened here, and only stands in until the Phoeron supplies the full text from his own copy. Code examples take their names from Double Star (STYLE.md, Section 4), confirmed against the book when the chapter is drafted. -->

<!-- Tested on 2026-12-25: a prototype of Stages 1, 2 and 4 to 7, in portable Common Lisp without CLOS or FORMAT in its own machinery, gives the same output in SBCL 2.6.11 and Clozure CL 1.13. It has two windows on one grid, scrolling, presentations with subtypes, input contexts, one translator, and menus; the first drawing sends 139 characters, and marking what can be chosen sends 46. Not tested: any of it on the 64-bit machine, whose compiler doesn't have structures yet; Stages 3, 8 and 9; and Extra Credit Project 3.27.4. To check when drafting: the history of presentations, against Ciccarelli's papers, the 1989 paper and Genera's manuals; and which SLIME setups turn presentations on. -->

Everything on a terminal looks alike.  A file name, a process number and the name of the machine across the room are all characters in the same font, and the system forgets which one was which as soon as it has printed them.  You remember, because you know what you asked for, and so whenever one command needs something that another one printed, it's up to you to read it off of the screen and type it back in, letter for letter.  In principle, that's only a small inconvenience.  In practice, it's one of the oldest ways there is to delete the wrong thing.

The people who built the Lisp Machines found a better way.  On their screens, the text that stands for a file still *knew* that it was that file, long after it was printed, and when a command was waiting for a file, every one that you could see was something that you could point to.  They called the idea a *presentation*, and it needs surprisingly little machinery: you can have it on a plain grid of characters, with no graphics at all.

In this chapter, you'll build a text interface on top of the shell that you finished in Chapter 3.26.  You'll divide the screen into windows, teach your output to remember what it stands for, and let the shell's own commands decide what can be pointed to, and what their menus offer.  By the end of it, you'll be able to run your whole LispOS from the keyboard, or the mouse, or any mixture of the two, and in the next chapter, you'll put a full window system underneath the same programs.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project runs on the 64-bit Lisp Machine from Chapter 3.25, inside of the LispOS from Chapter 3.26, and is compiled by your own compiler. The machine itself still runs in the Common Lisp you've been using.</p>
</div>

This chapter contains:

* Case Study 3.27.1: The Text on the Screen
* Project 3.27.2: Windows, Menus and Presentations for the Terminal
* Example Implementation 3.27.3
* Extra Credit Project 3.27.4: The Same Interface in Your Own Terminal

## Case Study 3.27.1

**The Text on the Screen**

* The problem: people run very large systems by typing at them.  In February of 2017, an engineer at Amazon followed an established playbook to take a few servers out of service, and one input was typed incorrectly.  It removed far too many of them, and a good part of the web was down with S3 for more than four hours ([Amazon's own account](https://aws.amazon.com/message/41926/)).
  * What Amazon changed: the tool removes servers more slowly, and refuses to go below the minimum that a system needs.
  * What a better interface can do about mistakes like it, and what it can't.  Pointing at the right thing removes the typing, but not the need for a tool that checks what it was asked to do.
* What a terminal really is: a grid of characters, a cursor, and a stream of characters going each way, with commands for the screen hidden in one of them.  The hardware is gone, and the protocol is still here.
* How modern text interfaces are built:
  * Keeping two copies of the screen, the one that you want and the one that's there, and sending only the difference, as **ncurses** has done for decades
  * Drawing the whole screen again from the state of the program after every event, and letting the library work out the difference, which is the *Elm Architecture*
  * In Common Lisp: **Croatoan** (MIT), on top of ncurses, and **cl-tuition** (MIT), on the Elm Architecture, both in Quicklisp
  * What they have in common: once the text is on the screen, the library only knows about characters and where they are.  Finding out what somebody clicked on is left to each program.
* *Presentations*: output that remembers the object it stands for, and its type
  * Eugene Ciccarelli's work on them at MIT's Artificial Intelligence Lab, from 1981, and Dynamic Windows, which carried the idea through all of Genera
  * *A Presentation Manager Based on Application Semantics* (1989), and the **Common Lisp Interface Manager** (CLIM) that came out of it: **McCLIM** (LGPL), and the CLIM 2 that comes with **LispWorks** (commercial)
  * You may already be using them: SLIME has an extension of its own, whose documentation describes it as an imitation of the Lisp Machine's, and which lets you use a result again by clicking on it
  * The other half of the idea, in shells: PowerShell passes objects from one command to the next, as the shell of Chapter 3.26 does, and still turns them into plain text once they reach the screen
* In the first person, for the second half: where expertise matters, which is in choosing the types.  A type for each kind of thing that people really do point at is worth more than any amount of drawing, and too many of them is nearly as bad as none.

## Project 3.27.2

**Windows, Menus and Presentations for the Terminal**

### Requirements

* Runs on the 64-bit Lisp Machine, inside of the LispOS, on the terminal from Chapter 3.26
* Divides the screen into windows, each with a history that scrolls
* Remembers what every piece of output stands for, for as long as it can be scrolled back to
* While a command waits for an argument, marks everything on the screen that would do, and accepts it from the keyboard or the mouse alike
* Works out its menus from the commands themselves, with no list of menu items to keep up to date
* Can be used completely without a mouse
* Leaves the shell's own commands as they are, apart from how they print their results
* Keeps everything that depends on characters in one place, so that Chapter 3.28 can replace it with pixels

### Tools

* The machine and compiler from Chapter 3.25, and the LispOS from Chapter 3.26
* For comparison: McCLIM or LispWorks CLIM, and SLIME's presentations
* FiveAM, for tests that run in your own Lisp, since most of this Project never touches the hardware

### Building It

#### Stage 1: The Screen, Twice

* One grid for what the screen has to show, and another for what it shows now
* Sending only the difference, and counting what you've saved

#### Stage 2: Windows

* A window as a region of the grid, with a title, a place to write, and a history
* Scrolling, and why a window keeps what was written in it, and not only the characters that you can see
* Which window is on top, and drawing them in the right order

#### Stage 3: The Keyboard and the Mouse

* One stream of events for both, from the devices of Chapter 3.26
* Moving between windows, and between the things inside of them, with nothing but the keyboard
* A pointer on a grid: one character, in the wrong colours

#### Stage 4: Text That Knows What It Is

* Writing an object along with its text and its type
* From a place on the screen back to the object, through a window that has scrolled since then
* What happens to the text when the object changes, or is gone

#### Stage 5: What the System Is Waiting For

* An *input context*: the type of object that the shell needs next
* Types and their supertypes, so that a program will do wherever a file will
* Marking everything that would be accepted, which is also how the interface explains itself
* A name typed at the keyboard and a click on the screen give the same object, or the same refusal

#### Stage 6: Commands and Menus

* Commands that declare the types of their arguments, as the shell's completion already needs them to
* The menu for an object: every command that would accept it, found by asking, and not by keeping a list

#### Stage 7: One Thing for Another

* *Translators*: a process where a file was wanted gives the file of the program that it's running
* Why this needs some care.  The same translator that lets you show a process's program also puts *Delete File* in the menu of a running process, so commands that destroy things only take exactly what they asked for.

#### Stage 8: The Shell, With Windows

* Changing how the shell's commands print, so that everything they list can be pointed to
* The debugger's restarts as a menu
* Windows that stay up to date by themselves: the processes, the memory, and the system's messages

#### Stage 9: Programs of Your Own

* A small framework for an application: its windows, its commands, and the types that it adds
* A file manager and a process viewer, written with it
* What Chapter 3.28 keeps, which is all of the types, commands, contexts and translators, and what it replaces, which is the grid

## Example Implementation 3.27.3

*To be written with the chapter.*

## Extra Credit Project 3.27.4

**The Same Interface in Your Own Terminal**

* The goal: the interface that you've just built, running in an ordinary terminal on your own computer, for command-line programs like the ones in Chapter 1.23.  If the character grid really is the only part that knows about the hardware, then only the grid has to change.
* Stage 1, output: turning the difference between the two grids into the terminal's own control sequences, by hand first, and then through Croatoan, to see what a mature library handles that yours doesn't.
* Stage 2, input: keys that arrive as several characters, the mouse, and windows that change size while your program is running.
* Stage 3, a program worth having: a text interface for something you already use from the command line.
* Stage 4, against cl-tuition: the same program on the Elm Architecture, and what each of the two makes easy.

<ul class="pager">
  <li class="previous"><a href="/book/3-26-00-lispos/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-28-00-window-system/">Next &raquo;</a><li>
</ul>
