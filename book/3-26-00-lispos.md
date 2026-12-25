<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">A Simple LispOS</li>
</ol>

## Chapter 3.26

# A Simple LispOS

> "The difference between science and the fuzzy subjects is that science requires reasoning, while those other subjects merely require scholarship."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). Introduction rewritten on 2026-12-25 for the current plan: the reader's own LispOS, with Mezzano as a contrast in the Case Study (Decision 47), and revised the same day for Decision 49: it runs on the reader's own 64-bit machine from Chapter 3.25, and is written in the Common Lisp that the reader's compiler accepts. The CADR and Lisp Machine Lisp are covered as history. Tested so far: the prototype of 3.25 has a clock and a screen, and nothing else in this chapter's Project is tested; the way to show the screen in a window on the host is still to be chosen. Screenshots follow STYLE.md, Section 5, from the step where the terminal first draws its own characters: the terminal, the REPL, and the shell. The old notes, on a case study of Mezzano and on needing an additional computer, are removed, since neither applies any longer. -->

The elegance, power and expressiveness of Lisp often encourage students of the language to wish for a more complete, live-hackable environment than Emacs and SLIME can offer on their own.  They usually start with a window manager written in Lisp, such as StumpWM, or by replacing their command-line shell with the Lisp REPL, and quickly come to the conclusion that the whole operating system could be written in Lisp, too.  Well, it's not quite so easy as that... but it has been done before, and by some of the same people who shaped the language you've been learning in this book.

In the 1970s, the Artificial Intelligence Lab at MIT built a computer to run Lisp, and then wrote its operating system in Lisp as well.  In principle, this meant that there was nothing on the machine you couldn't read, change and recompile while it was running, from the process scheduler to the editor---in practice, the microcode sat underneath it all, and changing the wrong function could still take the whole system down with it.  You have an advantage over them: the machine underneath yours is a program too, the one that you wrote in Chapter 3.25, so there's no microcode you can't read, you won't need a spare computer for this chapter, and when you take your own system down, all it costs you is starting the machine again.

In this chapter, we will review what an operating system has to do, and how the MIT Lisp Machine did it, before you write a simplified one of your own, in the Common Lisp that your own compiler understands.  You'll begin by giving your machine some devices to talk to, and then a kernel, and work your way up through memory, processes, I/O and a file system, until you can draw your own characters on the machine's screen and type at your own REPL, with a full terminal shell inside of it.  Windows, menus and the mouse all come later, in the next two chapters, which build their user interfaces on the shell that you finish here.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project runs on the 64-bit Lisp Machine from Chapter 3.25, and is compiled by the compiler that you wrote there. The machine itself still runs in the Common Lisp you've been using.</p>
</div>

This chapter contains:

* Case Study 3.26.1: The MIT Lisp Machine System
* Project 3.26.2: A Lisp Operating System for Your 64-Bit Machine
* Example Implementation 3.26.3

## Case Study 3.26.1

**The MIT Lisp Machine System**

* The problem: an operating system written in Lisp from the ground up
* The MIT Lisp Machine system, recovered and maintained by the LM-3 project
* The CADR underneath it, to run in usim (Chapter 3.25): a screen with a bit for every pixel, a mouse, a disk, and the network from Exercise 1.25.20
* Lisp Machine Lisp, the language it's written in, and its place in the design of Common Lisp
* What to keep from it, and what a machine of your own lets you do differently
* Mezzano: a modern operating system in Common Lisp for x86-64, and how it differs from the reader's LispOS

## Project 3.26.2

**A Lisp Operating System for Your 64-Bit Machine**

### Requirements

* Written in the subset of Common Lisp that the compiler of Chapter 3.25 compiles, growing the compiler where the system needs more
* Boots on the 64-bit Lisp Machine of Chapter 3.25, from a disk image
* Provides a kernel, memory management with a garbage collector, processes, I/O and a file system
* Reaches the devices only through a small, documented set of addresses and interrupts, so that Chapter 3.30 can replace the machine with hardware
* Ends with a full terminal shell within a REPL, which Chapters 3.27 and 3.28 extend with full user interfaces

### Tools

* The machine and compiler from Chapter 3.25
* A window on the host computer to show the machine's screen, and to collect its keyboard and mouse: SDL 2 through cl-sdl2 (open source) or CAPI (LispWorks), to be tested before drafting
* For reading along: the LM-3 system sources

### Building It

#### The Scope of Operating Systems

#### Devices for Your Machine

* A screen, a keyboard, a mouse, a clock and a disk, all reached through memory addresses, and interrupts to say when one of them needs attention
* Moving blocks of pixels: why the CADR had an operation for it, and why your machine wants one too
* Changing the machine, and then the compiler, from Chapter 3.25, without breaking either

#### The Kernel

#### Memory Management

* A garbage collector: finding everything that's still in use, starting from the stack and the symbols, on a machine whose words already say what they are

#### Processes

* The clock interrupts whatever's running, so no process can keep the machine to itself

#### I/O

#### File Systems

#### A Character Terminal on a Bitmap Screen

* The machine's screen is only pixels, as the CADR's was, with every character drawn by software, so the terminal is part of the Project: a font, a grid of characters, a cursor that can be moved, scrolling, and the keyboard

#### The REPL

* A read-eval-print loop on the terminal, with line editing, a history, and errors that leave you in a debugger, not at a dead screen

#### A Full Shell Within the REPL

* Commands are Lisp functions, and what they return are Lisp objects, so the REPL composes them without pipes or parsing text
* Working with files and directories, starting and stopping processes, running and loading programs, and asking the system about itself
* Completion and help, for commands and Lisp functions alike

#### What the Next Two Chapters Build On

* The shell only talks to the terminal through a small, documented protocol, so that Chapter 3.27 can put a text interface on it, and Chapter 3.28 a window system underneath, without rewriting the shell

## Example Implementation 3.26.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-25-00-compilers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-27-00-text-interface/">Next &raquo;</a><li>
</ul>
