<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-07-00-binary-analysis/">Binary Analysis and Emulation</a></li>
  <li class="active">Understanding Software Without Its Source</li>
</ol>

## Case Study 3.7.1

# Understanding Software Without Its Source

<!-- Sources checked on 2026-12-31: Canada's Copyright Act, sections 30.61 and 41.12, as amended by S.C. 2024, c. 27, on laws-lois.justice.gc.ca; Directive 2009/24/EC, Article 6; the README, system definitions and licences of cl-capstone, gtirb-capstone, nibbles, fast-io, binary-types, lisp-binary, elf, bit-smasher and cl-6502, in the 2026-12-26 Quicklisp dist; Capstone 5.0.9's source; and the documentation and source of cc65 2.19's sim65.  The section of the United States' Copyright Act on interoperability, 17 U.S.C. 1201(f), and the descriptions of Ghidra, IDA Pro, Binary Ninja, radare2, GDB, MAME, QEMU, Unicorn and the instrumentation tools, are from the author's and Claude's knowledge, and weren't checked against their latest releases or text: TODO(verify).  None of this is legal advice. -->

Sooner or later, every programmer has to understand a program that they don't have the source of.  It might be a library that a vendor ships only as a binary, with a bug that nobody will fix; a file format that a program writes, and that nobody documented; a piece of malware, which a security analyst has to take apart to know what it does and how to stop it; or a game, or a scientific instrument's software, whose hardware has stopped being made, and which will be lost when the last machine that runs it breaks.  In every case, all that's left is the program itself, as the octets of machine code that a processor runs, and the only way to find out what it does is to read them, or to run them and watch.

What the law allows varies by country, and changes, so check it for yours before you take apart software that isn't your own.  Canada's Copyright Act lets the owner of a lawful copy of a program reproduce it to get the information needed to make another program interoperate with it, in section 30.61, and to get around a technological protection measure for the same purpose, in section 41.12, which an amendment in 2024 extended to the devices that programs are embedded in.  The European Union's Software Directive allows decompiling a program to make an independently created program interoperate with it, under the conditions in its Article 6, which a licence can't take away; and the United States has an exception for interoperability in its law against getting around protection measures, 17 U.S.C. 1201(f), with others for security research that are renewed every three years.  None of these is a licence to copy what you find, only to understand it.

The tools fall into a few kinds:

* **Disassemblers and decompilers** turn machine code back into assembly language, and some of them go further, into something like C.  **Ghidra**, which the United States' National Security Agency released as open source under the Apache 2.0 licence in 2019, and **IDA Pro**, the commercial standard from Hex-Rays, both do both, for most processors; **Binary Ninja**, from Vector 35, is a commercial one with an API for writing analyses; and **radare2**, with its graphical interface, Cutter, is an open-source one built for the command line.
* **Debuggers**, such as **GDB** and **LLDB**, run a program under their control, with breakpoints, stepping, and the registers and memory at every step.
* **Emulators** run a program for one machine on another.  **MAME** emulates thousands of arcade machines and computers, and documents their hardware as it goes, which makes it as much an archive as a program; **QEMU** emulates whole computers, and translates their code into the host's, a block at a time, as the Extra Credit Project does for the 6502.
* **Dynamic instrumentation**, with tools such as Valgrind, DynamoRIO, Intel's Pin and Frida, rewrites a running program to report what it does, every call, every allocation or every instruction, without its source.

Open source:

* **Capstone** (BSD 3-Clause), by Nguyen Anh Quynh, is the disassembly engine that many of these tools share, with decoders for x86, ARM, MIPS, PowerPC, RISC-V, the 6502 and many more processors, most of them generated from LLVM's descriptions of their instruction sets.  Its companions, **Keystone**, an assembler, and **Unicorn**, an emulator of the processor alone, built from QEMU, are by the same author.
* **cl-capstone** (MIT) binds Capstone for Lisp.  It's by GrammaTech, which builds tools for analysing and rewriting binaries, some of them in Lisp, and publishes several in Quicklisp: **gtirb**, for GTIRB, its intermediate representation for binaries, and **gtirb-capstone**, which joins GTIRB to Capstone and Keystone.  cl-capstone's README says that it binds Capstone 4, but it has followed Capstone to version 5, as the Project finds out.
* **Lisp libraries for binary formats**, in Quicklisp, each with a different licence: **nibbles** (BSD 3-Clause) reads and writes integers of every size and endianness in octet vectors and streams; **fast-io** (MIT), by Ryan Pavlik, makes buffered binary reading and writing fast; **binary-types** (BSD 3-Clause), by Frode Vatvedt Fjeld, which he wrote for his Movitz operating system, describes binary records as types; **lisp-binary** (GPL-3), by Jeremy Phelps, declares binary formats as structures, and reads and writes them; and **elf** (GPL-3), by Eric Schulte, reads, changes and writes ELF files, and was last released to Quicklisp in 2019.  Since the last two are under the GPL, a program that's distributed with either of them has to be distributed under the GPL's terms as a whole, which is why the Project writes its own ELF reader, and keeps Lorenzo under MIT.
* **Emulators in Lisp**: **cl-6502** (BSD), by Brit Butler, is a 6502 emulator written to be read, with its source published as a book, for the processor in the NES, so it leaves out decimal mode, which the NES's 6502 doesn't have.

The rest of this Case Study is how I think about the work, more than about the tools.

I think the best way to understand what a program does is to build the machine that it runs on.  Reading a disassembly tells you what each instruction is; building the processor that runs it tells you what each instruction *does*, down to the flags it changes and the cases nobody remembers, such as the 6502's indirect jump that doesn't carry into the next page, or the stack page that a program can wrap around.  Once you've written the function that runs `ADC` in decimal mode, you'll read every `ADC` you meet differently, and when a program depends on one of those details, as old programs do, you'll see it.  And since an emulator lets you stop the machine at any instruction, and look at all of it, it's also the best debugger you'll ever have for code that you didn't write.

An emulator, though, is only useful if it's right, and the trouble is that a wrong emulator doesn't usually fail: it runs the program, and the program does something slightly different, much later, for reasons that are very hard to trace back.  That's why I think that a test of every instruction has to come before anything else that an emulator runs.  Klaus Dormann's functional test for the 6502 is the model of one: it's a 6502 program that checks every instruction, in every addressing mode, with every flag, and stops at a different address for every check that fails, so a failure leads straight to the instruction that's wrong.  An emulator that passes it can be trusted to run anything else, and an emulator that hasn't run it can't be trusted to run anything.

<ul class="pager">
  <li class="previous"><a href="/book/3-07-00-binary-analysis/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-07-02-emulator-and-disassembler/">Next &raquo;</a><li>
</ul>
