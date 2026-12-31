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

<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A): the small machine is the MOS 6502, not CHIP-8, since the 6502 has a C compiler, cc65, whose output gives the chapter real compiled code to emulate and real compiler patterns to find, and whose own tools, the disassembler da65 and the simulator sim65, are references to check against; the emulator is proven with Klaus Dormann's functional test of every 6502 instruction before it runs anything else; it runs C programs compiled for cc65's sim6502 target, through sim65's file format and its calls out to the host; Capstone is used where a processor is too complicated to decode by hand, on x86-64 code from an ELF file that the reader's own ELF reader takes apart; and a new Extra Credit Project 3.7.4 recompiles 6502 code into Lisp, which SBCL compiles to machine code, and measures it against the interpreter. -->

<!-- Libraries and tools, checked on 2026-12-31: in the 2026-12-26 Quicklisp dist, cl-capstone (MIT, GrammaTech; its systems are capstone and capstone/clos), bindings to Capstone 4, with Ubuntu 24.04's libcapstone 4.0.2 (Capstone itself is BSD 3-Clause; Capstone 5 added the 6502, which the bindings don't cover); nibbles (BSD 3-Clause), for reading binary formats; bit-smasher (MIT), for octets, hexadecimal and bits; cl-6502 (BSD), by Brit Butler, for comparison; FiveAM (BSD).  Also in Quicklisp, mentioned in the Case Study but not used: elf (GPL-3, last released 2019), lisp-binary (GPL-3), binary-types, fast-io and keystone.  Outside Lisp: cc65 2.19 (zlib), with ca65, ld65, da65 and sim65, from Ubuntu's cc65 package; GCC, for the x86-64 program; and Klaus Dormann's 6502 functional tests (GPL-3), downloaded from GitHub by the reader, not bundled.  Everything can be run in the workspace on Linux. -->

<!-- Regular chapters it builds on: 1.25 (binary, octets and bits), 1.7 (arrays and vectors), 1.18 (format, for hexadecimal), 1.20 (debugging and testing), 2.24 (compilers, for the Extra Credit Project's recompiler), and 2.27 and 2.28 (foreign libraries and the FFI, for Capstone). -->

<!-- Code examples take their names from Double Star (STYLE.md, Section 4), whose hero, the actor Lorenzo Smythe, impersonates the politician John Joseph Bonforte so well that nobody can tell them apart, which is what an emulator does for a processor: the emulator is lorenzo, and its debugger is named for Penny, Bonforte's secretary, who briefs Lorenzo on everything about the man he's playing.  To be verified by the author: the names, against the novel. -->

Reverse Engineering is an art, more than a science---that being said, it is also a highly skilled area that requires a deep understanding of all aspects of computer science.  While this chapter will cover the essential techniques to analyse compiled programs using the Common Lisp language, it does not attempt to teach the methodology or theory behind reverse engineering.

One of the best ways to understand a compiled program is to build the machine that it runs on.  An *emulator* reads the same octets that the original processor did, works out which instruction each of them stands for, and does what the processor would have done, which is also how a lot of old software is kept alive long after the last computer that could run it has stopped working.

In this chapter, you'll start with the structure of binary files, and use Capstone from Lisp to disassemble code for processors that are too complicated to take on by hand.  Then you'll write an emulator and a disassembler of your own for a small machine, the MOS 6502, prove it against a test of every instruction, run C programs compiled for it, learn to recognize the patterns that compilers leave behind in their output, and finish with a debugger that lets you watch a program run, one instruction at a time.

This chapter contains:

* Case Study 3.7.1: Understanding Software Without Its Source
* Project 3.7.2: An Emulator and Disassembler
* Example Implementation 3.7.3: Lorenzo, a 6502 in Lisp
* Extra Credit Project 3.7.4: Recompiling 6502 Code into Lisp

## Case Study 3.7.1

**Understanding Software Without Its Source**

* The problem: understanding a program when all that's left is the program, for security, for compatibility, for interoperating with a format that nobody documented, and for keeping old software alive after its hardware has gone; and where the law draws lines around it, which vary by country
* The tools, briefly: disassemblers and decompilers, such as Ghidra (open source) and IDA Pro (commercial); debuggers, such as GDB; emulators, from MAME to QEMU; and dynamic instrumentation
* Open source: **Capstone**, the disassembly engine that many of those tools share, and its Lisp bindings, cl-capstone, from GrammaTech, whose Lisp tools for binary analysis and rewriting use it; Lisp libraries for binary formats, nibbles, fast-io, binary-types, lisp-binary and elf, with their licences; and emulators written in Lisp, cl-6502 among them
* In the second half, in the first person: why building the machine is the best way to understand what it runs, and why a test that covers every instruction has to come before anything else that an emulator runs

## Project 3.7.2

**An Emulator and Disassembler**

### Requirements

* A reader for the ELF format, which takes a compiled program apart into its header, its sections and its symbols, with a hex dump of any of them
* A disassembler for x86-64, through Capstone, which uses the ELF reader's symbols to find each function
* Lorenzo, an emulator of the MOS 6502, with a disassembler of its own for the 6502's instructions, checked against cc65's da65
* Every 6502 instruction proven correct by Klaus Dormann's functional test, before anything else runs on Lorenzo
* C programs compiled with cc65 running on Lorenzo, as they run on cc65's own simulator, sim65
* Recognizing the patterns that a compiler leaves in its output: cc65's runtime and calling convention on the 6502, and GCC's function prologues at different levels of optimization on x86-64
* Penny, a debugger, with breakpoints, stepping, the registers, the code around the current instruction, and memory

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.
* Open source: **cl-capstone** (MIT), with **Capstone** 4 (BSD 3-Clause) installed, such as Debian's and Ubuntu's `libcapstone-dev`; **nibbles** (BSD 3-Clause); **bit-smasher** (MIT); **FiveAM** (BSD); and **cl-6502** (BSD), for comparison.
* Outside Lisp: **cc65** (zlib), the C compiler, assembler and linker for the 6502, with its disassembler, **da65**, and simulator, **sim65**; **GCC**, for an x86-64 program to take apart; and **Klaus Dormann's 6502 functional tests** (GPL-3), which you download, and which aren't copied into the project.

### Building It

#### Stage 1: Reading Binary Formats

* Octets, words and endianness, with nibbles, and a hex dump, with bit-smasher
* The ELF format: its header, its section headers and their names, and its symbol table, read from a small program compiled with GCC, and checked against `readelf`

#### Stage 2: Disassembling with Capstone

* Calling Capstone through cl-capstone, on the machine code of each function that the ELF reader finds
* Why x86-64 is no machine to decode by hand: instructions of 1 to 15 octets, prefixes, and thousands of forms

#### Stage 3: Decoding 6502 Instructions

* The 6502's instruction set as data: 151 opcodes, 56 instructions and 13 addressing modes, in one table, with no macros
* A disassembler built on the table, checked against da65's output for the same octets

#### Stage 4: Emulating the CPU

* Lorenzo's registers, flags and memory, and a function for each instruction, sharing the table with the disassembler
* The details that make a 6502 a 6502: the stack page, decimal mode, the indirect jump's page-boundary bug, and interrupts

#### Stage 5: Proving It

* Klaus Dormann's functional test, assembled with ca65, which runs every instruction and stops in a loop at a known address only if all of them were right
* What the test caught, and how fast Lorenzo runs it, compared with cl-6502

#### Stage 6: Running Compiled C

* sim65's file format, and the calls that its programs make out to the simulator, for their output and their exit code, implemented in Lorenzo
* C programs compiled with cc65 for the sim6502 target, running on Lorenzo and on sim65, with the same output and exit code

#### Stage 7: Finding Compiler Patterns

* cc65's software stack and its runtime library, recognized in Lorenzo's disassembly by their entry points, from the linker's map file and labels
* GCC's x86-64 output at `-O0` and `-O2`, through Capstone: function prologues and epilogues, the frame pointer, calls through the PLT, and loops

#### Stage 8: A Debugger View

* Penny: breakpoints, stepping into and over calls, the registers and flags, the disassembly around the current instruction, a memory dump, and a watch on an address
* A text view of all of it in the terminal, after every step

## Example Implementation 3.7.3

**Lorenzo, a 6502 in Lisp**

* A walkthrough of the finished emulator, disassembler and debugger
* A table of Lorenzo against cl-6502 and sim65: speed on the functional test, size, and what each implements
* Suggestions for improving it: cycle-exact timing, the undocumented opcodes, the 65C02, and a whole machine around the processor, such as a NES or a Commodore 64

## Extra Credit Project 3.7.4

**Recompiling 6502 Code into Lisp**

* Translating each block of 6502 instructions, up to the next jump, into a Lisp form, which SBCL compiles into machine code, and caching it by address
* Code that writes over itself, and how a recompiler finds out
* The functional test again, on the recompiler, and how much faster it runs than the interpreter

<ul class="pager">
  <li class="previous"><a href="/book/3-06-04-man-page-and-completions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-00-graphics/">Next &raquo;</a><li>
</ul>
