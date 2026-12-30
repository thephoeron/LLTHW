<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Binary Analysis and Emulation</li>
</ol>

## Chapter 3.7

# Binary Analysis and Emulation

> "Aside from a cold appreciation of my own genius I felt that I was a modest man."
> <footer>Robert A. Heinlein, <em>Double Star</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

**Disclaimer:** *Reverse engineering commercially licensed software may subject you to criminal prosecution. The material in this chapter is presented for informational purposes only, to aid in the authorized porting of software to the Common Lisp language, and the recovery of lost source code by the owners of the software; its use for criminal activities, including but not limited to, intellectual property theft, and circumvention of software authorization and digital-rights management protocols, in violation of the license agreements of commercial software and other digital assets is strictly prohibited.*

Reverse Engineering is an art, more than a science---that being said, it is also a highly skilled area that requires a deep understanding of all aspects of computer science.  While this chapter will cover the essential techniques to analyse compiled programs using the Common Lisp language, it does not attempt to teach the methodology or theory behind reverse engineering.

One of the best ways to understand a compiled program is to build the machine that it runs on.  An *emulator* reads the same octets that the original processor did, works out which instruction each of them stands for, and does what the processor would have done, which is also how a lot of old software is kept alive long after the last computer that could run it has stopped working.

In this chapter, you'll start with the structure of binary files, and use Capstone from Lisp to disassemble code for processors that are too complicated to take on by hand.  Then you'll write an emulator and a disassembler of your own for a small machine, such as the CHIP-8 or the MOS 6502, learn to recognize the patterns that compilers leave behind in their output, and finish with a debugger that lets you watch a program run, one instruction at a time.

This chapter contains:

* Case Study 3.7.1: Understanding Software Without Its Source
* Project 3.7.2: An Emulator and Disassembler
* Example Implementation 3.7.3

## Case Study 3.7.1

**Understanding Software Without Its Source**

* The problem: analysing compiled programs and preserving old software
* Open source: Capstone and its Common Lisp bindings; emulators written in Lisp

## Project 3.7.2

**An Emulator and Disassembler**

### Requirements

* Emulates a small machine such as the CHIP-8 or the MOS 6502
* Disassembles its programs
* Includes a debugger view

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Capstone bindings, cl-6502 for comparison

### Building It

#### Reading Binary Formats

#### Disassembling with Capstone

#### Decoding Instructions

#### Emulating a CPU

#### Finding Compiler Patterns

#### A Debugger View

## Example Implementation 3.7.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-06-00-cli-deployment/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-00-graphics/">Next &raquo;</a><li>
</ul>
