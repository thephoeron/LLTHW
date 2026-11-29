<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">A Simple LispOS</li>
</ol>

## Chapter 3.17

# A Simple LispOS

> "The difference between science and the fuzzy subjects is that science requires reasoning, while those other subjects merely require scholarship."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

**Revision Note:** *rewrite this chapter as a case-study on Mezzano.*

**Note:** *the exercises in this chapter may require an additional computer to complete, and due to the prohibitive cost and lack of availability for some readers, it should be considered optional*.

The elegance, power, and expressiveness of Lisp often encourages students of the language to wish for a more complete, live hackable, Lisp-based environment that extends beyond the Emacs+SLIME development environment; they usually start with either a Lisp-based window manager, such as StumpWM, or replacing their command-line shell with the Lisp REPL, and then quickly come to the conclusion, "why can't the whole operating system be written in Lisp?"  Well, it's not quite so easy as that... but it is still very much in the realm of possibility.

If you already run a Linux-based Operating System, you can start by just replacing pieces of your distro one-by-one with Lisp-based equivalents; but it is probably much safer if you use a spare computer, or a virtual machine, so that if anything goes wrong you won't lose any personal data.

In this chapter, we will review the basic organization of operating systems, and what software they typically need to contain; take a brief tour of the available open-source Common Lisp software for building an Operating System; and assemble a basic Lisp-based operating system which can be run on a virtual machine or installed on a spare computer for testing.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project is written in Lisp Machine Lisp and runs on the usim CADR emulator, because it reconstructs the MIT Lisp Machine system. The Extra Credit Project returns to Common Lisp.</p>
</div>

This chapter contains:

* Case Study 3.17.1: The MIT Lisp Machine System
* Project 3.17.1: A Simplified Lisp Machine System for the CADR
* Extra Credit Project 3.17.2: A Common Lisp to Lisp Machine Compiler

## Case Study 3.17.1

**The MIT Lisp Machine System**

* The problem: an operating system written in Lisp from the ground up
* The MIT Lisp Machine system, recovered and maintained by the LM-3 project
* Lisp Machine Lisp's place in the design of Common Lisp
* Mezzano: a modern operating system in Common Lisp for x86-64, and how it differs from the reader's LispOS

## Project 3.17.1

**A Simplified Lisp Machine System for the CADR**

### Requirements

* Written in Lisp Machine Lisp
* Boots on the usim CADR emulator
* Provides a kernel, a shell, I/O and a file system

### Tools

* Open source: usim and the LM-3 system sources
* A host computer that runs usim

### Building It

#### The Scope of Operating Systems

#### The CADR Architecture

#### Lisp Machine Lisp

#### The Kernel

#### The Shell

#### I/O

#### File Systems

#### Memory Management

#### Processes

#### Window Managers and Graphical User Interfaces

### Example Implementation

*To be written with the chapter.*

## Extra Credit Project 3.17.2

**A Common Lisp to Lisp Machine Compiler**

* Compiles a subset of Common Lisp to CADR macrocode
* Builds on Chapter 2.13, The Compiler

<ul class="pager">
  <li class="previous"><a href="/book/3-16-00-planning-scheduling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-18-00-lisp-machine/">Next &raquo;</a><li>
</ul>
