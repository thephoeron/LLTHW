<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Command-Line Utilities and Deployment</li>
</ol>

## Chapter 3.6

# Command-Line Utilities and Deployment

> "Anyone who considers protocol unimportant has never dealt with a cat."
> <footer>Robert A. Heinlein, <em>The Cat Who Walks Through Walls</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

Not every application you write actually needs a GUI.  There's a wide class of drivers, daemons, and system-utilities which make more sense to distribute as command-line utilities.  Generally, when designing an application, you ask yourself who or what the user is; if the intended user is a sysadmin, or another application, a daemon is a really useful type of system-utility that runs in the background and provides low-level interfaces to system-critical functionality.  Conversely, if your application only needs to do one thing at a time and exit, then a simple command-line utility will do.  Drivers are a bit different, as the intention behind them is to provide an API to hardware that the computer otherwise does not know how to use; they often don't need to run as their own process, and can be embedded in the applications that need them, or linked to through Lisp's FFI.

Drivers, much like any other library, are aptly suited for distribution through Quicklisp, whereas your full applications (daemons, command-line utilities, gui, mobile, and web apps) are best distributed through traditional means.  Naturally, to write a driver you need to be intimately familiar with the low-level protocol for the hardware device---this means working directly with binary streams, byte-vectors, and sockets, to recreate the protocol specification for the device in question, and provide your users with a high-level API to the device that can be used in their Lisp applications.

There are a number of libraries already available in Quicklisp to make the writing of drivers, daemons, and system-utilities much simpler; many of which have already been touched upon in previous chapters.  In the following exercises we will be taking a deeper look at CLON (the Command-Line Options Nuker), SB-DAEMON, Nibbles; how to implement low-level protocols using sockets and streams; and the design of useful command-line interfaces and APIs.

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
  <li class="previous"><a href="/book/3-05-00-mobile/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-00-binary-analysis/">Next &raquo;</a><li>
</ul>
