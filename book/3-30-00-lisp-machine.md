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

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). Revised on 2026-12-25 for Decision 49: the hardware is the reader's own 64-bit machine from Chapter 3.25, and no longer a CADR. Surveyed on 2026-12-25 from their repositories, and not run: both Verilisps and muir-fpga. Size test on 2026-12-25, with Yosys 0.33 and nextpnr 0.6: a first version of the 3.25 machine in Verilog-2005 takes about 2,500 lookup tables, carry logic included, which is 3% of an ECP5-85F and 6% of an ECP5-45F. In simulation it gives the same results and instruction counts as the virtual machine, and runs the self-compiling compiler. With on-chip memories and a 1024 by 768 screen of one bit to a pixel, it places and routes on both chips and meets 50 MHz, at about seven cycles an instruction. If each memory access waits twelve more cycles, as slow external memory might, that becomes about forty, so the Project needs a cache for the top of the stack, and an operation that moves blocks of pixels. Not tested: a real board, a controller for external memory, and HDMI output. The boards were chosen by the Phoeron on 2026-12-25; the prices are from that day's listings, and need checking again before publication. The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

**Note:** *this chapter's Project ends on a real FPGA board, which you may not have yet.  At the end of 2026, the one that it's written for, the ULX3S 85F, cost about US$275, and the Colorlight i9, a smaller board for a tighter budget, about $60 or less before its accessories.  Prices change and boards go out of stock, so check before you count on either one.  You can write your machine and test it in simulation before you buy anything, and nothing else in the book depends on this chapter, so the hardware is optional.*

Few topics capture the imagination of budding Lisp Hackers more than the legendary Lisp Machines of the 70s and 80s---the first personal workstations in a world of time-shared, multi-user mainframes, with a fully integrated and interactive hardware and software environment, that seemed to offer unrivaled competitive-edge for the team that could afford them.  Unfortunately, with the rise of IBM-Compatible Personal Computers, available at a fraction of the cost, the highly specialized and costly Lisp Machines were the first casualties of the AI Winter. But the dream of the Lisp Machine has never died.

Back in the 80s, there were a significant number of competing architectures, the various Lisp Machine chipsets being only a small number of them; but over the past 30 years, there has been a significant push by Intel to be the dominant architecture through a process of generalization---by developing a processor architecture that was more generally useful to multiple platforms and purposes, instead of being specialized, they were able to cater to more users and rapidly seize control of the largest market share---even going so far as to partner with Apple, to unify the underlying, previously competing architectures of Macintosh and IBM-Compatible PCs.

But over the past decade, there has been a shift back towards specialized hardware, heavily prompted by the Internet-of-Things movement and the surprising success of mobile devices and smartphones.  These days, reprogrammable hardware is available for little more than a full professional workstation, and once a chipset design has been tested extensively on an FPGA-based board, it can be ported to an ASIC design for microfabrication by a host of companies with competitive rates.  These days, pretty much anyone can design, test, and implement a custom computer architecture, and get their design built and shipped to their front door as a big wafer.  In one sense, it's a little silly, since this plethora of home-built architectures means more and more platforms exist, for which there is no compatible software or compilers---but combined with a sensible use of an existing standard instruction set, it does make for a powerful toolchain for the home inventor.

As we have already covered in previous chapters, it's common knowledge that Lisp can be defined in Lisp---so it stands to reason to also implement the architecture of a Lisp Machine in Lisp, that can be output to the synthesizable Verilog code that will be written to the FPGA or used to fabricate an ASIC.  And by implementing the core constructs of the language as the machine language of a Lisp Machine, you eliminate one of the most troublesome aspects of compiler design and optimization.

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
