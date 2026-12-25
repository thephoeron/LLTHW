<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">A Window System for Your LispOS: Who Owns the Screen</li>
</ol>

## Chapter 3.28

# A Window System for Your LispOS: Who Owns the Screen

> "I think of it as a machine for living, a vital process..."
> <footer>Robert A. Heinlein, <em>&mdash;And He Built a Crooked House&mdash;</em></footer>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decisions 45 and 49. Scope: how several programs share one screen, one keyboard and one mouse; the Project puts overlapping windows of pixels underneath the programs of Chapter 3.27, which don't change. Requires Chapters 3.26 and 3.27. -->

<!-- Epigraph to complete and verify against the story: Quintus Teal, on what a house is; the sentence goes on, and this shortened version only stands in for it until the Phoeron supplies the full text from his own copy. It's the first epigraph from this story. Code examples take their names from it (STYLE.md, Section 4), confirmed when the chapter is drafted. -->

<!-- Tested on 2026-12-25: a prototype of Stages 1, 3 and 6, in Common Lisp, draws three overlapping windows on a screen of 1024 by 768 pixels. The types, contexts, translators and commands of the 3.27 prototype are loaded without changes; only the drawing and one function, from a place on the screen to a record, are new. After each of 400 random moves, the screen is the same, pixel for pixel, as painting everything again, in SBCL 2.6.11 and Clozure CL 1.13; with the repair of uncovered areas left out, all 400 differ. Moving one window copies 72,600 pixels and paints 58,140, against 786,432 for the whole screen. Not tested: any of it on the 64-bit machine; Stages 2, 4, 5, and 7 to 9; and Extra Credit Project 3.28.4. The style, Teal, was chosen by the Phoeron from four sketches the same day: its window drawing is 19 lines, it also works with one bit to a pixel, and windows with tabs, which are two rectangles each, match a full repaint after 300 random moves. It's named after Quintus Teal, and its colours are ink 1E1C28, paper FCFCFF, desk 8A86A0, accent 5E4882 and face CECADA. What it borrows from BeOS, OS/2 and Genera is from general knowledge, to be checked against their manuals when drafting. The font was the public domain Fixed font from X11, from Ubuntu's console-setup package, whose licence is checked before anything is printed from it.

Screenshots (asked for by the Phoeron on 2026-12-25): every stage ends with a picture of the screen, so that the reader watches the system grow, from a few rectangles in Stage 1 to a whole desktop in Stage 9.  Each one is written by the code of its own stage, never drawn or touched up by hand, and comes after the code that makes it, since nothing is shown before the reader has built it (STYLE.md, Section 4).  They're PNG files in static/img, named after the file they appear in, inside of a picture tag and with alternative text, as graphs are (Section 5).  Drawn in five colours, a screen of 1024 by 768 pixels takes a few kilobytes.

The Lisp Machine's window system is described from its manual (tumbleweed.nu/r/lm-3/uv/wind1.1.html), and counted in the System 303 sources: 43,350 lines and 249 flavors in sys/window. The dates for X11 come from news coverage, and are checked against GNOME's and KDE's own announcements when drafting. -->

People live in their computers all day now, and the window system is the house.  You stop noticing it as soon as it works: windows open, overlap, and close again, the keyboard goes to the right program, and whatever was underneath is still there when you move something out of the way.  In principle, there's nothing to it but rectangles.  In practice, every one of those rectangles belongs to a different program, and all of them want the same screen, the same keyboard and the same mouse at the same time, so that somebody has to decide who gets what.

On the Lisp Machine, that somebody was forty thousand lines of Lisp that you could read, change and add to while you were using them.  On most computers since then, it has been a program that you aren't supposed to think about, and getting it wrong has had consequences that lasted for decades.

In this chapter, you'll write one yourself.  You'll start with nothing but pixels, build up to overlapping windows that repair themselves, and then run the programs that you wrote in Chapter 3.27 in them, without changing a line of those programs.  By the end of it, your LispOS will have a desktop of its own, with fonts, menus and a mouse, and new kinds of windows that you can make by mixing together the ones that you already have.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project runs on the 64-bit Lisp Machine from Chapter 3.25, inside of the LispOS from Chapter 3.26, and is compiled by your own compiler. The machine itself still runs in the Common Lisp you've been using.</p>
</div>

This chapter contains:

* Case Study 3.28.1: One Screen, Many Programs
* Project 3.28.2: A Window System Under Your Programs
* Example Implementation 3.28.3
* Extra Credit Project 3.28.4: A Compositor

## Case Study 3.28.1

**One Screen, Many Programs**

* The problem: sharing a screen, a keyboard and a mouse between programs that know nothing about each other, and don't always trust each other either
* X11, from 1987, and what it took to replace it
  * What it got right: programs and screens that can be on different computers, and window managers that anybody can write, including one in Common Lisp, below
  * What it got wrong, for the world that came after it: any program could watch every other program's windows, read what was typed into them, and type into them itself
  * Wayland, where one program, the *compositor*, owns the screen and decides who gets what.  GNOME removed its X11 session in March of 2026, and KDE Plasma in October, nearly forty years after X11 came out.  Old programs still run, through a translator.
  * The lesson for a system of your own: who may draw where, and who hears the keyboard, are decisions to make at the start, because everything written afterwards depends on them
* The other answer: a computer that belongs to one person, where every program can be read and is trusted.  The Lisp Machine's window system is Lisp, all the way down to the pixels.
  * *Exposure*: which windows can be drawn on, and what happens to a program that writes to one that's covered up; its window decides whether it waits, comes to the front, or writes where nobody can see
  * *Selection*: at most one window hears the keyboard
  * *Bit-save arrays*: keeping the pixels of a window that's covered, so that it can come back without drawing itself again
  * Windows as *flavors*, made by mixing together smaller ones, each with one ability.  Flavors is an ancestor of CLOS, and this was one of the biggest things built with it.
* What came after it: Genera's Dynamic Windows, with the presentations of Chapter 3.27 at the bottom instead of on top, and then CLIM
* In Common Lisp today
  * To write programs with windows: **McCLIM** (LGPL), and **CAPI**, in LispWorks (commercial)
  * To manage everybody else's: **StumpWM** (GPL), a window manager for X11 that you can change while it's running, and **Mahogany**, by some of the same people, which does the same for Wayland and is still being written
  * To talk to an X11 server directly, with no C in between: **CLX**
* In the first person, for the second half: where expertise matters, which is in deciding what the window system doesn't do.  Every ability that it has is one that every program has to live with.

## Project 3.28.2

**A Window System Under Your Programs**

### Requirements

* Runs on the 64-bit Lisp Machine, inside of the LispOS
* Draws overlapping windows that can be moved, resized, brought to the front and closed, and only paints what has changed
* Leaves the same pixels on the screen, after any sequence of moves, as painting everything again would
* Runs the programs of Chapter 3.27 without any changes to them
* Sends the keyboard to one window at a time, and the mouse to the window underneath it, and lets no program draw outside of its own
* Makes new kinds of windows by mixing existing ones
* Can be used completely from the keyboard, as in Chapter 3.27
* Can write its own screen to a picture file, at any time

### Tools

* The machine and compiler from Chapter 3.25, the LispOS from Chapter 3.26, and the interface from Chapter 3.27
* A bitmap font whose licence lets you share it, to be chosen when drafting
* FiveAM, for tests that run in your own Lisp, on an array of pixels
* For reading along: the Lisp Machine's window system manual, and its sources

### Building It

#### Stage 1: Pixels and Rectangles

* Filling a rectangle, and drawing a character, without ever leaving the area that you were given
* Moving a block of pixels, in the right order when the old place and the new one overlap, first in Lisp and then with the operation that you added to the machine in Chapter 3.26
* Taking one rectangle away from another, which leaves four at most, and is most of the mathematics in this chapter
* Writing the whole screen to a picture file, so that you can keep a record of your window system as it grows, and compare it with the ones in the chapter

#### Stage 2: Fonts

* A font as a table of small pictures, on the machine's disk
* Characters of different widths, and what that does to the lines and columns of Chapter 3.27

#### Stage 3: Windows That Overlap

* Which parts of a window can be seen, by taking away everything that's on top of it
* Bringing a window to the front, moving it, and repairing what was underneath
* Testing it: moving windows at random, hundreds of times, and comparing every pixel with a screen that was painted from nothing

#### Stage 4: Remembering or Repainting

* Two answers to a window that's covered up: ask it to paint itself again, or keep its pixels, as a bit-save array does
* What each one costs: a whole screen takes 96 kilobytes with one bit to a pixel, and three megabytes with thirty-two, on a computer that may only have eight megabytes in all
* Letting each window choose

#### Stage 5: The Mouse

* An arrow that floats above every window, without any of them knowing about it
* Who gets the mouse, and who keeps it while you're dragging something
* Moving and resizing windows by hand

#### Stage 6: Your Programs, in Windows

* Putting pixels under the interface of Chapter 3.27: new drawing, one new function that finds the text under the mouse, and nothing else
* The shell, the file manager and the process viewer, side by side
* Pop-up menus, which borrow the screen for a moment and give it back
* A look of its own, called *Teal*, made of nothing but filled rectangles and text: titles as tabs, an idea from BeOS; several pages to a window, from the notebooks of OS/2; and from Genera, thin lines, boxes around whatever you can point to, and a line at the bottom that says what the mouse would do.  It's one function and one list of colours, so it's also the easiest part of the system to replace with a look of your own.

#### Stage 7: Who's Drawing, and Who's Listening

* Exposure and selection, for programs that run at the same time
* What a program does when it writes to a window that's covered: wait, come to the front, or carry on out of sight
* What this system trusts, and what it would take to run a program that you don't

#### Stage 8: Mixing Windows

* A small object system in the style of Flavors, with just enough in it for windows: a kind of window is a list of abilities, each in its own piece
* Borders, titles, scroll bars and histories as pieces, and why their order matters
* What CLOS does that this one doesn't, and what a daemon was before it was a method combination (pointing back to Chapter 2.22)

#### Stage 9: A Desktop of Your Own

* Lines, curves and pictures, which can be presentations just as well as text can
* A system menu, and more for the line at the bottom of the screen to say: what the machine is doing, and for whom
* Tabs that slide along the top of their window, so that a title can always be moved out from behind something else
* A program that couldn't have been written in characters: a font editor, for the font you're reading
* What Chapter 3.29 builds on: a window with a history, a selection, and commands with keys of their own

## Example Implementation 3.28.3

*To be written with the chapter.*

## Extra Credit Project 3.28.4

**A Compositor**

* The goal: a second way to put the same windows on the screen, the way that nearly every desktop does it today.  Every window draws in memory of its own, as if nothing else existed, and one program combines them all into the picture that you see.
* Stage 1, memory for every window, and what happens to the repairs of Stage 3 once nothing is ever really covered.
* Stage 2, combining: from the back to the front, in full, and then only where something has changed.
* Stage 3, what it makes possible: windows that you can see through, shadows, and a small picture of every window on the screen.
* Stage 4, what it costs: memory, time, and one more copy of every pixel, measured against the Project's window system on the same programs, and then the case for each.

<ul class="pager">
  <li class="previous"><a href="/book/3-27-00-text-interface/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-29-00-editor/">Next &raquo;</a><li>
</ul>
