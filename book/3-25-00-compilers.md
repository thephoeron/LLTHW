<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Compilers: Having All the Data</li>
</ol>

## Chapter 3.25

# Compilers: Having All the Data

> "The bird is not stupid; he simply did not have all the data."
> <footer>Robert A. Heinlein, <em>The Puppet Masters</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude cut the sentence before this one, and it doesn't make sense without it.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), and revised the same day for Decision 49; approved by the Phoeron on 2026-12-25. Scope: how the open-source Lisp compilers work, and what made the best ones the best; the Project is a 64-bit virtual Lisp Machine of the reader's own, with a compiler for it that ends up compiling itself. Chapters 3.26 to 3.30 go on using both. The CADR and usim are the historical example in the Case Study, and the target of the Extra Credit Project. Requires Chapters 1.20, 2.7 and 2.24, and points back to Chapter 3.7. -->

<!-- Epigraph to complete and verify against the book: the full quotation begins one sentence earlier, with a bird and a glass window, and needs that sentence to make sense. This shortened version only stands in for it until the Phoeron supplies the text from his own copy (the WIST quotations site gives The Puppet Masters, 1951, with no chapter). Code examples take their names from The Puppet Masters (STYLE.md, Section 4), confirmed against the book when the chapter is drafted. -->

<!-- Tested on 2026-12-25 with a prototype, lisp-machine-64.lisp, in portable Common Lisp: 64-bit tagged words, type and overflow checks, a clock, a screen of 1024 by 768 pixels, an assembler, and a compiler of 14 definitions. Run on the machine, the compiler reproduces its own 223 instructions exactly, and does it again. Speed on fib of 32: about 460 million instructions a second in SBCL 2.6.11, and 54 million in Clozure CL 1.13. Filling the screen one pixel at a time takes 0.03 and 0.18 seconds. Not tested: LispWorks, where 64-bit arithmetic may need its own fast path; Stages 8 to 10; and garbage collection, which belongs to Chapter 3.26.

Extra Credit Project 3.25.4 was tested with usim and System 303 from github.com/blakemcbride/MIT-CADR: a prototype in 199 lines of Common Lisp compiles seven small functions and runs them in its simulator, with the same results as SBCL. Four of them (FACT, FIB, and one each for LET and SETQ) were assembled by the assembler on the emulated CADR, COMPILER:QLAPP, and all seven calls gave the same results as SBCL there too, a bignum included; DISASSEMBLE on the machine shows the same ten instructions for FACT as its own compiler. The assembler needs COMPILER:FUNCTIONS-REFERENCED and COMPILER:LAST-ERROR-FUNCTION bound. Not working yet: sharing files with the CADR, so the code was typed in through the keyboard. usim was built with its X11 backend, because SDL3 has no package on Ubuntu 24.04; there, mouse movement halts the machine (fixed locally, by checking that the mouse interrupt is enabled in mouse.c), and no Chaosnet packets leave it. File sharing has to be tested again with the SDL3 backend. -->

<!-- EigenLisp is described from its design specification (github.com/EigenLisp/design-specification, read on 2026-12-25), for the author to correct. -->

Everybody who has read their first disassembly has thought that the compiler was being stupid.  You wrote `(+ x 1)`, knowing full well that `x` was a small integer, and got back a call to a general addition function that's ready for ratios, bignums and complex numbers.  In principle, the compiler could have used a single instruction.  In practice, nobody told it what you knew---and in Chapter 2.24, you saw what happened once you did.

The history of Lisp compilers is the history of finding things out.  A simple compiler translates each form as it comes, and knows nothing except what's in front of it.  A great one works out what the types must be, which function is really being called, where each value goes next, and what can never happen, and when it can't work something out, it tells you what it was missing.  In this chapter, you'll look inside of the open-source Common Lisp compilers, to see how each one of them works and what it chose to be good at, and find out what it took to make the best of them the best.

Then you'll write one, and the machine that it compiles for.  The MIT Lisp Machine had an instruction set that was designed to be compiled to from Lisp, and yours will too, but with sixty-four bits to a word instead of thirty-two, and running as a program inside of your own Lisp.  You can get from a form to working code in an afternoon on a machine like that, spend the rest of the chapter on what makes a compiler good, and finish with a compiler that compiles itself.  It's the same machine you'll write an operating system for in the next chapter, and build out of hardware at the end of the book.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter uses portable Common Lisp, and any 64-bit implementation will do. The speed of the virtual machine depends heavily on which one you choose, and the chapter shows how to measure it.</p>
</div>

This chapter contains:

* Case Study 3.25.1: What the Best Compilers Know
* Project 3.25.2: A 64-Bit Lisp Machine and Its Compiler
* Example Implementation 3.25.3
* Extra Credit Project 3.25.4: A Second Target, the CADR

## Case Study 3.25.1

**What the Best Compilers Know**

* The problem: turning a dynamic, interactive language into fast code, without losing what makes it dynamic and interactive.  Any function can be redefined while the program runs, any variable can hold anything, and the compiler is part of the running program, so it has to be quick as well.
* One function, many compilers: the same few lines put through each of them, and what `disassemble` shows for it.
  * **SBCL** and **CMUCL**: *Python*, the compiler that Robert MacLachlan wrote for CMUCL, and that SBCL inherited (it has nothing to do with the language).  It turns the program into a graph, works out types from every test and declaration it finds, and repeats those phases until it finds nothing new; only then does it turn the graph into instructions, from templates called *VOPs*, and assign registers.  When it can't do something, it prints an efficiency note saying what it would have needed to know.
  * **Clozure CL**: known for a compiler that's fast itself, which counts in a language where you compile one function at a time, all day.
  * **ECL**: two compilers, one to C, which leaves the optimizing to a C compiler and lets Lisp go wherever C goes, and one to bytecode.
  * **Clasp**, with **Cleavir**, the compiler framework from the SICL project: bytecode first, and native code through LLVM for what needs it.
  * **CLISP** and **ABCL**, whose targets are virtual machines, below.
* What made the best ones the best, in practice:
  * They find out more: type inference and constraint propagation, over whole functions and not one form at a time.
  * They say what they don't know, so that the programmer can tell them, which is the conversation that Chapter 2.24 taught you to have.
  * They're written in themselves and used by their own developers every day, for decades.
  * They can be built and moved: SBCL split from CMUCL in 1999, in large part so that it could be compiled from scratch by any conforming Common Lisp, where CMUCL needed a running copy of itself.
* How to measure it: speed of the compiled code, speed of the compiler, size of the code, and the quality of its messages.  No compiler wins all four, and each of these chose which ones to give up.  Measured with Touchstone, from Chapter 2.24, on the current version of each when the chapter is drafted.
* A virtual machine as the target, an established architecture for a compiler, and what it trades away for portability, small code and a simpler compiler:
  * The Java Virtual Machine, shared by Java, Scala, Clojure and, in Common Lisp, ABCL
  * Common Lisp compilers with a virtual machine of their own: the bytecode of CLISP, CMUCL's byte-code compiler alongside its native one, and Clasp's bytecode machine
  * The author's own EigenLisp, a Common Lisp for scientific computing, whose virtual Lisp Machine is designed to run bytecode on every platform, with native code where the platform allows it, and whose compiler is built up from a small seed instead of being cross-compiled by another Lisp
  * The Virtual Lisp Machine (VLM) of Symbolics, which emulated a Lisp Machine's instruction set on the DEC Alpha, so that Genera could move there without being ported; a commercial Lisp Machine that became software, as this chapter's Project does from the start
  * More recent compiler suites: GraalVM with its Truffle framework, and WebAssembly, a virtual machine designed as a compilation target
  * What isn't a virtual machine in this sense: LLVM, in spite of its name, and the virtual machine representation inside CMUCL's native compiler, which only exists while it's compiling
* The machine that yours descends from: the MIT CADR, which **usim** simulates completely enough to boot the original system software and use it.  If you'd like to see a Lisp Machine for yourself before you build one, this is the way to do it.
  * Two instruction sets: the *microcode*, which the hardware runs, and the *macrocode*, which the microcode runs, and which Lisp is compiled to
  * A stack; a tag in every word, which the machine checks as it computes; and a *destination* in most instructions, which says where the result goes
  * Its own compiler, which takes two passes over the program, with a table of source-level optimizers, and then an assembler, all of it there to read in the system's sources
  * What sixty-four bits change: the CADR's words are thirty-two bits wide, tag included, with pointers of twenty-five, so it runs out of room for addresses, and for small integers, long before a modern program does.  With sixty-four, a small integer has sixty-three bits, and any character fits in a word.
* Open source: **SBCL** (public domain and BSD-style), **CMUCL** (public domain), **Clozure CL** (Apache 2.0), **ECL** (LGPL), **CLISP** (GPL), **ABCL** (GPL with the classpath exception), **Clasp** (LGPL).  Licences checked when drafting.
* Commercial: **LispWorks** and **Allegro CL** (licensed per user), whose compilers aren't open to read, but can be measured in the same way, and answer `disassemble`.
* In the first person, for the second half: where expertise matters, which is in deciding what's worth knowing; every fact that a compiler works out costs time, each time you compile.

## Project 3.25.2

**A 64-Bit Lisp Machine and Its Compiler**

### Requirements

* A virtual Lisp Machine, written in portable Common Lisp, whose words are sixty-four bits wide, and carry their own types
* Checks types and overflow as it computes, and stops with a useful message when something is wrong
* A compiler for it, from a subset of Common Lisp: constants, variables, function calls, arithmetic, `if`, `let`, `setq`, `progn`, `tagbody` and `go`, `block` and `return-from`, `lambda` with closures, and macros
* Compiled programs give the same results on the machine as they do in the reader's own Common Lisp
* The compiler is written in the language that it compiles, runs on the machine, and reproduces itself exactly
* Works out what it can about types, and prints a note when it can't do better
* Leaves room for the devices, interrupts and memory management that Chapter 3.26 adds
* Builds on Chapter 2.24, The Compiler

### Tools

* A 64-bit Common Lisp
* FiveAM, for the tests
* Touchstone, from Chapter 2.24, for the measurements

### Building It

#### Stage 1: Sixty-Four Bits

* What fits in a word, and how to tell: a small integer with a tag of one bit, and everything else with a tag of four, which leaves plenty for an address
* Conses, symbols and `nil`, and why `nil` deserves more thought than anything else on the machine
* Memory as one big array of words, and nothing else

#### Stage 2: The Machine

* A stack, a frame for each call, and one loop that fetches an instruction and does what it says, in the style of the emulator from Chapter 3.7
* Which operations earn their place: the ones that can't be written with the others, and the ones that are too slow when they are.  Everything else belongs in Lisp, on top.
* Checking tags and overflow, and what the checks cost
* Declaring your types to your own compiler, with what you learned in Chapter 2.24, and measuring how many instructions the machine runs in a second

#### Stage 3: The Smallest Compiler That Works

* A compiler can be a function from one list to another
* Constants, variables, function calls and arithmetic, then `if`
* Compiling the factorial function, and reading every instruction of it

#### Stage 4: From Lists to Memory

* An assembler, which turns lists into numbers, and names into places
* A loader, which puts symbols and quoted lists into the machine's memory, and reads the results back out of it

#### Stage 5: Testing Against Your Own Lisp

* Compiling a function with both, calling both, and comparing, with random arguments from `for-all`
* The one difference to expect, and what to do about it: your machine's integers stop at sixty-three bits, and Common Lisp's don't

#### Stage 6: Control and Variables

* `let` and `setq`, and where local variables live
* `tagbody`, `go`, `block` and `return-from`
* Special variables, which the machine finds through the symbol
* Tail calls: loops that don't use up the stack

#### Stage 7: The Compiler Compiles Itself

* Rewriting the compiler of Stage 3 until it only uses what it can compile.  With no `loop` and no macros yet, the functions of Chapter 2.4 are all you need.
* The seed: the first compiler has nobody to compile it, so a small evaluator runs it once, which is enough.  Compare that with SBCL, which borrows another Common Lisp for the job, and with CMUCL, which needs a copy of itself.
* The fixed point: have the compiler that the seed produced compile its own source, on the machine, and then have the result do it again.  When the output stops changing, the compiler can reproduce itself, and you don't need the seed again.
* What the fixed point doesn't tell you: a compiler can reproduce its own mistakes perfectly, and even hide something that isn't in its source any longer (Ken Thompson, *Reflections on Trusting Trust*, 1984).  Proving it correct is another matter, and Chapter 3.20 is the place to start.
* EigenLisp is built up from a seed in the same way, on a much larger scale, and its design specification is worth reading next to this Project.

#### Stage 8: The Rest of the Language

* A front end: expanding macros, and reducing the language to a handful of special forms, so that the back end never has to know about the rest (pointing back to Exercise 2.7.14, Code Walking)
* `lambda` and closures: which variables have to outlive their function, and what the machine has to provide for them
* Multiple values, and optional and rest parameters
* Using each new feature in the compiler only after the compiler before it can compile it

#### Stage 9: Finding Things Out

* Constant folding, dead code, and inlining small functions
* Peephole optimization, on patterns that your own compiler really does produce
* A little type inference: from constants, declarations, and the tests in an `if`, and the checks that it lets you leave out
* Efficiency notes: having the compiler say what it needed to know

#### Stage 10: Against the Competition

* The same functions, on your machine and in your own Lisp: number of instructions, size, and time.  Native code will win, and the interesting question is by how much.
* Where to go from here: a real CADR for a target, in the Extra Credit Project; a second back end that compiles your instructions to Common Lisp, and lets the host's compiler make native code of them; and Chapter 3.26, where the machine gets an operating system of yours

## Example Implementation 3.25.3

*To be written with the chapter.*

## Extra Credit Project 3.25.4

**A Second Target, the CADR**

* The goal: a new back end for your compiler, whose output loads and runs on the original Lisp Machine system, in an emulator, next to what its own compiler makes of the same function.  A compiler with two targets also shows you which parts of the first one were about Lisp, and which were only about your machine.
* **Tools:** **usim** (2-clause BSD), and the LM-3 project's System 303, with its disk image, sources and manuals; a C compiler and SDL 3.  The terms for the system software are still to be confirmed, since its source tree carries no licence file.  For a first look, or where usim won't build, **webcadr** runs a CADR in a web browser (licence checked when drafting).
* Stage 1, a CADR of your own: building usim, starting System 303, logging in, and finding your way around the keyboard and the Lisp Listener; compiling a factorial function there, and disassembling it.
* Stage 2, reading macrocode: a stack, a few places that an instruction can find its operand, and a *destination* that says where the result goes, including straight into the last argument of a call, or out of the function.  The manual's section on the instruction set ends with a note that it's still to be written; the working manual is the chapter called *How to Read Assembly Language*.  The comment at the top of the assembler's source names some of the instructions differently from the table that the assembler looks them up in, and only the table is right.
* Stage 3, the back end: the assembler on the CADR reads lists too, so the compiler's shape stays the same.  Compiling a form *to a destination* is new, and that one argument saves a great many instructions: enough to get the factorial function down to the same ten that the CADR's own compiler writes.
* Stage 4, a simulator for the instructions you generate, so that every test runs without leaving your own Lisp.
* Stage 5, onto the machine: writing the lists to a file, sharing the folder with the CADR through usim's file server, and a loader of a few lines in Lisp Machine Lisp, which passes them to the machine's assembler, with the few variables bound that its own compiler would have set.
* Stage 6, against the CADR's own compiler: number of instructions, size, and time on the emulator; and where Common Lisp and Lisp Machine Lisp disagree about what the answer should be.

<ul class="pager">
  <li class="previous"><a href="/book/3-24-00-production-systems/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-26-00-lispos/">Next &raquo;</a><li>
</ul>
