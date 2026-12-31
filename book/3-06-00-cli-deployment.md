<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Command-Line Utilities and Deployment</li>
</ol>

## Chapter 3.6

# Command-Line Utilities and Deployment

> TODO(epigraph): <em>Tunnel in the Sky</em>, Ch. 6, p. 93, "Shaving, the common cold, and taxes".
> <footer>Robert A. Heinlein, <em>Tunnel in the Sky</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

Not every application you write actually needs a GUI.  There's a wide class of tools which make more sense to distribute as command-line utilities.  Generally, when designing an application, you ask yourself who or what the user is; if the intended user is a sysadmin, or another application, a daemon is a really useful type of system-utility that runs in the background and provides low-level interfaces to system-critical functionality.  Conversely, if your application only needs to do one thing at a time and exit, then a simple command-line utility will do.

Whichever one you write, it has to reach people who don't have Lisp installed, and have no reason to care what it was written in.  What they expect is a single file that they can run, with sensible arguments, a helpful message when they get one wrong, and an exit code that their own scripts can rely on.

In this chapter, you'll build a small suite of command-line utilities that share their code and their conventions, and turn one of them into a service that keeps running in the background.  Then you'll deliver all of them as standalone binaries, with Deploy on the open-source side, which also takes care of any foreign libraries that you depend on, and with LispWorks Delivery on the commercial one.

This chapter contains:

* Case Study 3.6.1: Shipping Lisp Binaries
* Project 3.6.2: A Suite of Command-Line Utilities
* Example Implementation 3.6.3

## Case Study 3.6.1

**Shipping Lisp Binaries**

* The problem: delivering Lisp programs to users who don't have Lisp installed
* Open source: Deploy, UIOP, command-line parsing libraries
* Commercial: LispWorks Delivery

## Project 3.6.2

**A Suite of Command-Line Utilities**

### Requirements

* Several utilities with proper argument parsing and exit codes
* One runs as a long-running service
* Delivered as standalone binaries

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Deploy, UIOP
* Commercial: LispWorks Delivery

### Building It

#### Useful Command-Line Interfaces

#### Parsing Arguments

#### Running as a Service

#### Building Standalone Binaries with Deploy

#### Delivery in LispWorks

## Example Implementation 3.6.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-05-04-clog-on-the-phone/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-00-binary-analysis/">Next &raquo;</a><li>
</ul>
