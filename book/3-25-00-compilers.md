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

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decisions 45 and 46. Scope: how the open-source Lisp compilers work, and what made the best ones the best; the Project is a cross-compiler from a subset of Common Lisp to the macrocode of the emulated CADR, which Chapters 3.26 to 3.30 go on using. Requires Chapters 1.20, 2.7 and 2.24, and points back to Chapter 3.7. -->

<!-- Epigraph to complete and verify against the book: the full quotation begins one sentence earlier, with a bird and a glass window, and needs that sentence to make sense. This shortened version only stands in for it until the Phoeron supplies the text from his own copy (the WIST quotations site gives The Puppet Masters, 1951, with no chapter). Code examples take their names from The Puppet Masters (STYLE.md, Section 4), confirmed against the book when the chapter is drafted. -->

<!-- Tested on 2026-12-25 with SBCL 2.6.11, and with usim and System 303 from github.com/blakemcbride/MIT-CADR: a prototype of Stages 2 to 5, in 199 lines of Common Lisp, compiles seven small functions and runs them in its simulator, with the same results as SBCL. Four of them (FACT, FIB, and one each for LET and SETQ) were assembled by the assembler on the emulated Lisp Machine, COMPILER:QLAPP, and all seven calls gave the same results as SBCL there too, a bignum included; DISASSEMBLE on the machine shows the same ten instructions for FACT as its own compiler. The assembler needs COMPILER:FUNCTIONS-REFERENCED and COMPILER:LAST-ERROR-FUNCTION bound. For Extra Credit Project 3.25.4, a prototype in 123 lines reaches the fixed point.

Not working yet: sharing files with the Lisp Machine, so the code was typed in through the keyboard. usim was built with its X11 backend, because SDL3 has no package on Ubuntu 24.04; there, mouse movement halts the machine (fixed locally, by checking that the mouse interrupt is enabled in mouse.c), and no Chaosnet packets leave it. Stages 1 and 6 have to be tested again with the SDL3 backend. Not tested: everything from Stage 7 on. -->

<!-- EigenLisp is described from its design specification (github.com/EigenLisp/design-specification, read on 2026-12-25), for the author to correct. -->

Everybody who has read their first disassembly has thought that the compiler was being stupid.  You wrote `(+ x 1)`, knowing full well that `x` was a small integer, and got back a call to a general addition function that's ready for ratios, bignums and complex numbers.  In principle, the compiler could have used a single instruction.  In practice, nobody told it what you knew---and in Chapter 2.24, you saw what happened once you did.

The history of Lisp compilers is the history of finding things out.  A simple compiler translates each form as it comes, and knows nothing except what's in front of it.  A great one works out what the types must be, which function is really being called, where each value goes next, and what can never happen, and when it can't work something out, it tells you what it was missing.  In this chapter, you'll look inside of the open-source Common Lisp compilers, to see how each one of them works and what it chose to be good at, and find out what it took to make the best of them the best.

Then you'll write one.  Its target is the MIT Lisp Machine, running in an emulator on your own computer: a machine whose instruction set was designed to be compiled to from Lisp, so that you can get from a form to working code in an afternoon, and spend the rest of the chapter on what makes a compiler good.  The same machine is the one you'll write an operating system for in the next chapter, and build out of hardware at the end of the book.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> The compiler in this chapter's Project is written in Common Lisp, and runs in the Lisp you've been using. The code it writes runs on the usim CADR emulator, because the chapter targets the MIT Lisp Machine.</p>
</div>

This chapter contains:

* Case Study 3.25.1: What the Best Compilers Know
* Project 3.25.2: A Common Lisp to Lisp Machine Compiler
* Example Implementation 3.25.3
* Extra Credit Project 3.25.4: A Self-Hosting Virtual Lisp Machine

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
  * The Virtual Lisp Machine (VLM) of Symbolics, which emulated a Lisp Machine's instruction set on the DEC Alpha, so that Genera could move there without being ported; the closest relative of this chapter's Project
  * More recent compiler suites: GraalVM with its Truffle framework, and WebAssembly, a virtual machine designed as a compilation target
  * What isn't a virtual machine in this sense: LLVM, in spite of its name, and the virtual machine representation inside CMUCL's native compiler, which only exists while it's compiling
* The compiler you're up against: the Lisp Machine's own, which takes two passes over the program, with a table of source-level optimizers, and then an assembler.  All of it is there to read in the system's sources.  The manual's section on the instruction set promises that compiling Lisp into it is very straightforward, and ends with a note that it's still to be written; the working manual is the chapter called *How to Read Assembly Language*, and the comment at the top of the assembler's source.
* Open source: **SBCL** (public domain and BSD-style), **CMUCL** (public domain), **Clozure CL** (Apache 2.0), **ECL** (LGPL), **CLISP** (GPL), **ABCL** (GPL with the classpath exception), **Clasp** (LGPL).  Licences checked when drafting.
* Commercial: **LispWorks** and **Allegro CL** (licensed per user), whose compilers aren't open to read, but can be measured in the same way, and answer `disassemble`.
* In the first person, for the second half: where expertise matters, which is in deciding what's worth knowing; every fact that a compiler works out costs time, each time you compile.

## Project 3.25.2

**A Common Lisp to Lisp Machine Compiler**

### Requirements

* Compiles a subset of Common Lisp to the macrocode of the MIT Lisp Machine: constants, variables, function calls, arithmetic, `if`, `let`, `setq`, `progn`, `tagbody` and `go`, `block` and `return-from`, `lambda` with closures, and macros
* Runs in the reader's own Common Lisp, as a cross-compiler
* Comes with a simulator for the instructions it uses, so that every test runs without leaving the reader's own Lisp
* Its output loads and runs on the usim CADR emulator, with the same results as the source gives in the reader's own Common Lisp
* Works out what it can about types, and prints a note when it can't do better
* Reports how its code compares with the Lisp Machine's own compiler, function by function
* Builds on Chapter 2.24, The Compiler

### Tools

* **usim** (2-clause BSD), and the LM-3 project's System 303: disk image, sources and manuals, set up here and used through Chapter 3.30.  The terms for the system software are still to be confirmed, since its source tree carries no licence file.
* A host computer that runs usim, with a C compiler and SDL 3
* For a first look, or where usim won't build: **webcadr**, a CADR emulator that runs in a web browser (licence checked when drafting)
* FiveAM, for the tests

### Building It

#### Stage 1: A Lisp Machine of Your Own

* Building usim, starting System 303, logging in, and finding your way around the keyboard and the Lisp Listener
* Sharing a folder with it: usim has a file server built in, so the Lisp Machine can read the files that your own Lisp writes
* Compiling a factorial function on the Lisp Machine, and disassembling it

#### Stage 2: Reading Macrocode

* The CADR has two instruction sets: the *microcode*, which the hardware runs, and the *macrocode*, which the microcode runs, and which is this compiler's target
* A stack, a few places that an instruction can find its operand, and a *destination* that says where the result goes, including straight into the last argument of a call, or out of the function
* Reading the factorial function, one instruction at a time
* Where the truth is: the comment at the top of the assembler's source names some of the instructions differently from the table that the assembler looks them up in, and only the table is right

#### Stage 3: The Smallest Compiler That Works

* The assembler on the Lisp Machine reads lists, so a compiler can be a function from one list to another
* Constants, variables, function calls and arithmetic: one function that compiles a form *to a destination*, and why that one argument saves so many instructions
* Compiling the factorial function, once you have `if`, to the same ten instructions as the Lisp Machine's own compiler

#### Stage 4: A Simulator for Your Tests

* A small interpreter for the instructions you generate, in Common Lisp, in the style of the emulator from Chapter 3.7
* Testing the compiler against your own Lisp: compile a function with both, call both, and compare, with random arguments from `for-all`

#### Stage 5: Control and Variables

* `if`, and the indicators that a branch tests; `tagbody`, `go`, `block` and `return-from`
* `let` and `setq`, and where local variables live
* Special variables, which the machine finds through the symbol

#### Stage 6: Onto the Machine

* Writing the lists to a file, and a loader of a few lines in Lisp Machine Lisp, which passes them to the machine's assembler, with the few variables bound that its own compiler would have set
* Where Common Lisp and Lisp Machine Lisp disagree, and which of the two your compiler has to follow
* Running the same tests again, this time on the CADR

#### Stage 7: The Rest of the Language

* A front end: expanding macros, and reducing the language to a handful of special forms, so that the back end never has to know about the rest (pointing back to Exercise 2.7.14, Code Walking)
* `lambda` and closures: which variables have to outlive their function, and what the machine provides for them
* Multiple values, and optional and rest parameters

#### Stage 8: Finding Things Out

* Constant folding, dead code, and inlining small functions
* Peephole optimization, on patterns that your own compiler really does produce
* A little type inference: from constants, declarations, and the tests in an `if`; what it buys on a machine that checks types in its microcode, and what it would buy on yours
* Efficiency notes: having the compiler say what it needed to know

#### Stage 9: Against the Competition

* Your compiler and the Lisp Machine's, on the same functions: number of instructions, size, and time on the emulator
* Where to go from here: a machine and a language of your own, in the Extra Credit Project; an assembler that writes the machine's compiled file format directly; proving the compiler correct, with what you learned in Chapter 3.20; and Chapter 3.26, where the machine gets an operating system of yours

## Example Implementation 3.25.3

*To be written with the chapter.*

## Extra Credit Project 3.25.4

**A Self-Hosting Virtual Lisp Machine**

* The goal: a virtual Lisp Machine of your own design, small enough to hold in your head, and a compiler for it that's written in the language it compiles.  EigenLisp is built the same way, on a much larger scale, and its design specification is worth reading next to this Project.
* If you can't run usim, this is also another way to write a compiler and see it work, in nothing but your own Lisp.
* Stage 1, the machine: a stack, arguments, calls, and as few primitives as you can get away with.  An operation earns its place in the machine if it can't be written with the others, or if it's too slow when it is; everything else belongs in Lisp, on top.
* Stage 2, the compiler, in its own language: the compiler of the main Project, cut down until it only uses what it can compile itself.  With no `loop`, no `let` and no macros, the functions of Chapter 2.4 are all you need.
* Stage 3, the seed: the first compiler has nobody to compile it, so a small evaluator runs it once, which is enough.  Compare that with SBCL, which borrows another Common Lisp for the job, and with CMUCL, which needs a copy of itself.
* Stage 4, the fixed point: have the compiler that the seed produced compile its own source, and then have the result do it again.  When the output stops changing, the compiler can reproduce itself, and you don't need the seed again.
* Stage 5, growing it: teach the compiler `let`, then closures, then macros, using each new feature in the compiler only after the compiler before it can compile it.
* What the fixed point doesn't tell you: a compiler can reproduce its own mistakes perfectly, and even hide something that isn't in its source any longer (Ken Thompson, *Reflections on Trusting Trust*, 1984).  Proving it correct is another matter, and Chapter 3.20 is the place to start.

<ul class="pager">
  <li class="previous"><a href="/book/3-24-00-production-systems/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-26-00-lispos/">Next &raquo;</a><li>
</ul>
