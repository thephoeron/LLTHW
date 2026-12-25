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

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). Introduction rewritten on 2026-12-25 for the current plan: the reader's own LispOS on the emulated CADR (Decisions 13, 14, 46 and 47), with Mezzano as a contrast in the Case Study. The old notes, on a case study of Mezzano and on needing an additional computer, are removed, since neither applies any longer. -->

The elegance, power and expressiveness of Lisp often encourage students of the language to wish for a more complete, live-hackable environment than Emacs and SLIME can offer on their own.  They usually start with a window manager written in Lisp, such as StumpWM, or by replacing their command-line shell with the Lisp REPL, and quickly come to the conclusion that the whole operating system could be written in Lisp, too.  Well, it's not quite so easy as that... but it has been done before, and by some of the same people who shaped the language you've been learning in this book.

In the 1970s, the Artificial Intelligence Lab at MIT built a computer to run Lisp, and then wrote its operating system in Lisp as well.  In principle, this meant that there was nothing on the machine you couldn't read, change and recompile while it was running, from the process scheduler to the editor---in practice, the microcode sat underneath it all, and changing the wrong function could still take the whole system down with it.  That machine is the CADR, which you already have running in an emulator from Chapter 3.25, so you won't need a spare computer for this chapter, and when you take your own system down, all it costs you is starting the emulator again.

In this chapter, we will review what an operating system has to do, and how the MIT Lisp Machine did it, before you write a simplified one of your own in Lisp Machine Lisp, the CADR's native language and a direct ancestor of Common Lisp.  You'll begin with the kernel, and work your way up through memory, processes, I/O and a file system, until you can draw your own characters on the CADR's screen and type at your own REPL, with a full terminal shell inside of it.  Windows, menus and the mouse all come later, in the next two chapters, which build their user interfaces on the shell that you finish here.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project is written in Lisp Machine Lisp and runs on the usim CADR emulator from Chapter 3.25, because it reconstructs the MIT Lisp Machine system.</p>
</div>

This chapter contains:

* Case Study 3.26.1: The MIT Lisp Machine System
* Project 3.26.2: A Simplified Lisp Machine System for the CADR
* Example Implementation 3.26.3

## Case Study 3.26.1

**The MIT Lisp Machine System**

* The problem: an operating system written in Lisp from the ground up
* The MIT Lisp Machine system, recovered and maintained by the LM-3 project
* Lisp Machine Lisp's place in the design of Common Lisp
* Mezzano: a modern operating system in Common Lisp for x86-64, and how it differs from the reader's LispOS

## Project 3.26.2

**A Simplified Lisp Machine System for the CADR**

### Requirements

* Written in Lisp Machine Lisp
* Boots on the usim CADR emulator
* Provides a kernel, processes, I/O and a file system
* Ends with a full terminal shell within a REPL, which Chapters 3.27 and 3.28 extend with full user interfaces

### Tools

* Open source: usim and the LM-3 system sources, set up in Chapter 3.25
* A host computer that runs usim

### Building It

#### The Scope of Operating Systems

#### The CADR's Memory, Interrupts and Devices

#### Lisp Machine Lisp

#### The Kernel

#### Memory Management

#### Processes

#### I/O

#### File Systems

#### A Character Terminal on a Bitmap Screen

* The CADR's display is a bitmap, with every character drawn by software, so the terminal is part of the Project: a font, a grid of characters, a cursor that can be moved, scrolling, and the keyboard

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
