<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-07-00-binary-analysis/">Binary Analysis and Emulation</a></li>
  <li class="active">Lorenzo, a 6502 in Lisp</li>
</ol>

## Example Implementation 3.7.3

# Lorenzo, a 6502 in Lisp

<!-- Figures measured on 2026-12-31, on Ubuntu 24.04 with SBCL 2.7.0, cc65 2.19 and the 2026-12-26 Quicklisp dist, as in the Project and the Extra Credit Project; the lines of code were counted with wc, and include comments and documentation. -->

The finished Lorenzo is about 1,700 lines of Lisp, with 370 more of tests, in layers that each depend only on the ones before:

* **Binary formats,** `src/octets.lisp` and `src/elf.lisp`, about 200 lines, which read a file into octets, print them as a hex dump, and take an ELF file apart into its sections and symbols.
* **x86-64,** `src/x86.lisp`, 60 lines, which hands a function's octets to Capstone, and prints what comes back.
* **The 6502's instruction set,** `src/opcodes.lisp`, about 180 lines: one table of the 151 documented opcodes, as data, and a disassembler built on it, which agrees with da65 on every opcode.
* **The CPU,** `src/cpu.lisp` and `src/trap.lisp`, about 390 lines: the registers, the flags and memory, a function for each addressing mode and each instruction, and the vector of 256 functions that joins them, built from the same table.
* **The world around it,** `src/sim65.lisp`, about 220 lines, which loads cc65's programs and answers their six calls out to the simulator, as sim65 does.
* **Reading compiled code,** `src/patterns.lisp`, about 135 lines, which reads cc65's label and map files and an ELF file's procedure linkage table, and describes the shape of a function.
* **Penny,** `src/penny.lisp`, about 210 lines, a debugger built on the step functions of the layers below.
* **The recompiler,** `src/recompiler.lisp`, from the Extra Credit Project, about 240 lines, which compiles the hot blocks of a program into Lisp, and forgets the ones that the program writes over.

The table in `src/opcodes.lisp` is the centre of all of it.  The disassembler, the interpreter's handlers and the recompiler's forms are all built from it, so they can't disagree about what an opcode is, and a fix to one entry fixes all three.

### Lorenzo, Compared

| | Lorenzo | cl-6502 | sim65 |
|---|---|---|---|
| Language | Common Lisp | Common Lisp | C |
| Size of its source | 1,730 lines | 1,127 lines | 4,481 lines |
| Licence | MIT | BSD | zlib |
| Processors | NMOS 6502 | NMOS 6502, without decimal mode | NMOS 6502 and 65C02 |
| Functional test | Passes, in 0.36 to 0.39 seconds; 0.30 with the recompiler | Stops at `$3477`, the first decimal-mode check, after 0.40 seconds | Can't load it |
| The sieve, 57 million instructions | 0.93 to 0.99 seconds; 0.27 with the recompiler | Not tried | 0.29 seconds |
| Undocumented opcodes | An error | An error | An error |
| Cycles | Not counted | Counted | Counted, and printed with `-c` |
| Also has | An ELF reader, a disassembler, a debugger, and a recompiler | An assembler, a disassembler, and a JIT | The simulator's calls, and a limit on cycles |

cl-6502 and sim65 had different goals, and the table shouldn't be read as a ranking.  cl-6502 was written to be read, and to run the NES's processor, which has no decimal mode; it counts cycles, which a NES emulator has to, to keep the processor in step with the picture.  sim65 is a tool for testing cc65's own output, and runs it quickly; it can't load the functional test, since its loader stops below `$FFF4`, where the calls to the simulator are, and the test keeps its vectors in the last six octets of memory.  Lorenzo was written to be understood, one stage at a time, and to be tested, so it checks itself against da65, sim65 and the functional test at every step.

### Suggestions for Improving It

* **Cycle-exact timing.**  A real program for a real machine, such as a game, depends on how long each instruction takes, in cycles: from two to seven, with one more when an indexed address crosses into the next page, and one or two more when a branch is taken.  Add a column of cycles to the table, and count them in the CPU; then compare the count with sim65's `-c` on the sieve, which it should match.
* **The undocumented opcodes.**  The NMOS 6502's other 105 opcodes do something consistent, on most chips, and some programs for the Commodore 64 depend on them, such as `LAX`, which loads `A` and `X` at once.  They're well documented now, by the people who emulated them; add the stable ones to the table.
* **The 65C02.**  WDC's CMOS version of the 6502 added instructions, such as `BRA`, `PHX` and `STZ`, and new addressing modes, and fixed the indirect jump's bug and decimal mode's flags.  Klaus Dormann's repository has a test for it too, and sim65 runs programs compiled for it, for cc65's `sim65c02` target.
* **The other tests.**  Bruce Clark's decimal test, in the same repository as the functional test, checks the flags in decimal mode that the functional test ignores; and Klaus Dormann's interrupt test checks `IRQ` and `NMI`, through a *feedback register* that the program writes to, to raise them, which you'd add to Lorenzo's memory as an address that does something when it's written to.
* **A whole machine.**  The processor is the easy part of an emulator.  A NES needs its picture processor, which draws the screen a line at a time, as the CPU runs, and its cartridges' *mappers*, which switch banks of memory in and out; a Commodore 64 needs its VIC-II, for the picture, its SID, for the sound, and its two CIAs, for the keyboard, the timers and the disk drive.  All of them are reached through memory, so the first step is to let an address in Lorenzo's memory call a function when it's read or written, instead of holding an octet.

<ul class="pager">
  <li class="previous"><a href="/book/3-07-02-emulator-and-disassembler/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-04-recompiling-6502/">Next &raquo;</a><li>
</ul>
