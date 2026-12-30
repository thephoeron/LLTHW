<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Build Your Own Lisp Machine</li>
</ol>

## Chapter 3.30

# Build Your Own Lisp Machine

> "Revolution is an art that I pursue rather than a goal I expect to achieve. Nor is this a source of dismay; a lost cause can be as spiritually satisfying as a victory."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). The hardware is the reader's own 64-bit machine from Chapter 3.25 (Decision 49). Surveyed on 2026-12-25 from their repositories, and not run: both Verilisps and muir-fpga. Size test on 2026-12-25, with Yosys 0.33 and nextpnr 0.6: a first version of the 3.25 machine in Verilog-2005 takes about 2,500 lookup tables, carry logic included, which is 3% of an ECP5-85F and 6% of an ECP5-45F. In simulation it gives the same results and instruction counts as the virtual machine, and runs the self-compiling compiler. With on-chip memories and a 1024 by 768 screen of one bit to a pixel, it places and routes on both chips and meets 50 MHz, at about seven cycles an instruction. If each memory access waits twelve more cycles, as slow external memory might, that becomes about forty, so the Project needs a cache for the top of the stack, and an operation that moves blocks of pixels. Not tested: a real board, a controller for external memory, and HDMI output. The boards were chosen by the Phoeron on 2026-12-25; the prices are from that day's listings, and need checking again before publication. -->

**Note:** *this chapter's Project ends on a real FPGA board, which you may not have yet.  At the end of 2026, the one that it's written for, the ULX3S 85F, cost about US$275, and the Colorlight i9, a smaller board for a tighter budget, about $60 or less before its accessories.  Prices change and boards go out of stock, so check before you count on either one.  You can write your machine and test it in simulation before you buy anything, and nothing else in the book depends on this chapter, so the hardware is optional.*

Few topics capture the imagination of budding Lispers more than the legendary Lisp Machines of the 70s and 80s---personal workstations in a world of time-shared, multi-user mainframes, with a fully integrated and interactive hardware and software environment, that seemed to offer unrivaled competitive-edge for the team that could afford them.  Unfortunately, with the rise of IBM-Compatible Personal Computers, available at a fraction of the cost, the highly specialized and costly Lisp Machines were among the first casualties of the AI Winter. But the dream of the Lisp Machine has never died.

What has changed since then is the price of trying.  Designing a processor used to take a company, and a factory to build it in.  Now, a *field-programmable gate array*, or FPGA, gives you a chip full of logic that you can rewire as often as you like, by describing the circuit that you want in a hardware description language such as Verilog, and a board with one on it is within a hobbyist's budget.

You already have a design, too.  The 64-bit Lisp Machine that you wrote in Chapter 3.25 only exists as a program, but it says exactly what every instruction has to do, and you have a compiler and an operating system that run on it.  In this chapter, you'll build that same machine in hardware.  You'll write a small language in Common Lisp that generates Verilog, use it to describe your processor, its memory and its devices, and test the result against the virtual machine, instruction for instruction, until your own LispOS boots on a computer that you designed yourself.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter targets an FPGA board, with the 64-bit Lisp Machine from Chapter 3.25 as the model that the hardware is tested against. Hardware output is verified on the board named in the Tools section.</p>
</div>

This chapter contains:

* Case Study 3.30.1: Hardware Built for Lisp
* Project 3.30.2: Your 64-Bit Lisp Machine, in Hardware
* Example Implementation 3.30.3

## Case Study 3.30.1

**Hardware Built for Lisp**

* The problem: designing a processor around a language
* The CADR, and the emulators usim (CADR) and LambdaDelta (LMI Lambda)
* The CADR on an FPGA, and what makes it hard to rebuild: **muir-fpga** (AGPL 3), in SystemVerilog, whose README reports running at the speed of the original to within about five per cent; an older Verilog port of the original netlist; and a VHDL model in progress
* Writing hardware in Common Lisp, in two ways that share a name: Ryos Suzuki's **verilisp** (MIT), macros that write Verilog, and Simon Dobson's **Verilisp** (GPL 3), a compiler from a subset of Lisp to Verilog.  Neither is in Quicklisp, and the reader's own DSL for Verilog follows from comparing them.
* What a processor of your own can leave out, and what it can't

## Project 3.30.2

**Your 64-Bit Lisp Machine, in Hardware**

### Requirements

* Implements the 64-bit Lisp Machine of Chapter 3.25 on an FPGA, instruction for instruction
* Gives the same results as the virtual machine, on the same tests
* Boots the LispOS from Chapter 3.26, from the same disk image
* Written as Common Lisp that generates plain Verilog-2005, which open-source and vendor tools both accept

### Tools

* Open source: Yosys and nextpnr
* Proprietary, free of charge, or commercial: FPGA vendor toolchains
* A board with a Lattice ECP5, which those tools support well: the **ULX3S 85F** (32 MB of memory, HDMI and a microSD slot), or the **Colorlight i9** (8 MB of memory, on a module that needs a breakout board for most connections) as the budget option

### Building It

#### Hardware Prototyping and Fabrication

#### Field Programmable Gate Arrays

#### Synthesizable Verilog

#### More Synthesizable Verilog

#### Generating Verilog from Common Lisp

#### A DSL for Verilog

#### The Machine's Instructions, in Hardware

* A first version that does one small step in each clock cycle, and is easy to check against the virtual machine
* Where the time goes: almost every instruction waits for the stack, so the top of the stack belongs on the chip

#### Memory, and the Devices of Chapter 3.26

* A controller for the memory on the board, and a cache in front of it
* The screen, and an operation that moves blocks of pixels, since drawing them one instruction at a time is too slow in hardware of this size

#### Testing the Hardware Against the Virtual Machine

#### Booting the LispOS on the FPGA

### Alternate Path

*Optional.* RISC-V as an alternate path: run the reader's operating system ideas on QEMU and an open RISC-V soft core instead of a processor of their own.

## Example Implementation 3.30.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-29-00-editor/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/">Next &raquo;</a><li>
</ul>
