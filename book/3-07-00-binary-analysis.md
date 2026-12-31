<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Binary Analysis and Emulation</li>
</ol>

## Chapter 3.7

# Binary Analysis and Emulation

> TODO(epigraph): <em>Double Star</em>, "Aside from a cold appreciation of my own genius".
> <footer>Robert A. Heinlein, <em>Double Star</em></footer>

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit 7885c36.  Verified in the workspace, on Ubuntu 24.04 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, GCC 13.3, cc65 2.19 from Ubuntu's package and Capstone 5.0.9 built from source: every stage of the Project, replayed as an ordinary user against a snapshot of the project at the end of that stage, with Klaus Dormann's functional test passing on the interpreter and on the Extra Credit Project's recompiler; the comparison with cl-6502; and every C program on both Lorenzo and sim65.  Not run: installing Capstone 5 on macOS and Windows, marked TODO(verify).  Three corrections to the outline: cl-capstone's README says that it binds Capstone 4, but its structures are Capstone 5's, so with Ubuntu's libcapstone 4.0.2 every instruction is read wrongly, and the Project builds Capstone 5 instead (its only system is capstone, whose package CAPSTONE is the CLOS interface, with the raw bindings in capstone/raw; there's no capstone/clos system); Klaus Dormann's test is written for the as65 assembler, not ca65, and its repository has the assembled binary and its listing, which the Project uses; and sim65 can't load the functional test, since its loader stops below $FFF4, where the test keeps its vectors, so the speed comparison with sim65 uses a C program, the sieve, instead.  The case study's notes on the law in Canada, the EU and the US were checked on 2026-12-31, and aren't legal advice: TODO(verify) before publishing, since they change.  Regular chapters it builds on: 1.25 (binary, octets and bits), 1.7 (arrays and vectors), 1.18 (format, for hexadecimal), 1.20 (debugging and testing), 2.24 (the compiler, for the Extra Credit Project's recompiler), and 2.27 and 2.28 (foreign libraries and the FFI, for Capstone). -->

<!-- Code examples take their names from Double Star (STYLE.md, Section 4), whose hero, the actor Lorenzo Smythe, impersonates the politician John Joseph Bonforte so well that nobody can tell them apart, which is what an emulator does for a processor: the emulator is lorenzo, and its debugger is named for Penny, Bonforte's secretary, who briefs Lorenzo on everything about the man he's playing.  The C samples print lines of a speech by Bonforte's Expansionist Party, and the Great Lorenzo, Smythe's stage name.  To be verified by the author: the names and the party, against the novel. -->

Reverse Engineering is an art, more than a science---that being said, it is also a highly skilled area that requires a deep understanding of all aspects of computer science.  While this chapter will cover the essential techniques to analyse compiled programs using the Common Lisp language, it does not attempt to teach the methodology or theory behind reverse engineering.

One of the best ways to understand a compiled program is to build the machine that it runs on.  An *emulator* reads the same octets that the original processor did, works out which instruction each of them stands for, and does what the processor would have done, which is also how a lot of old software is kept alive long after the last computer that could run it has stopped working.

In this chapter, you'll start with the structure of binary files, and use Capstone from Lisp to disassemble code for processors that are too complicated to take on by hand.  Then you'll write an emulator and a disassembler of your own for a small machine, the MOS 6502, prove it against a test of every instruction, run C programs compiled for it, learn to recognize the patterns that compilers leave behind in their output, and finish with a debugger that lets you watch a program run, one instruction at a time.

This chapter contains:

* Case Study: [Understanding Software Without Its Source](/book/3-07-01-understanding-software/)
* Project: [An Emulator and Disassembler](/book/3-07-02-emulator-and-disassembler/)
* Example Implementation: [Lorenzo, a 6502 in Lisp](/book/3-07-03-lorenzo/)
* Extra Credit Project: [Recompiling 6502 Code into Lisp](/book/3-07-04-recompiling-6502/)

<ul class="pager">
  <li class="previous"><a href="/book/3-06-04-man-page-and-completions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-01-understanding-software/">Next &raquo;</a><li>
</ul>
