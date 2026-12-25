<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Compilers</li>
</ol>

## Chapter 3.25

# Compilers

**Revision Note:** *New chapter (Decision 45, 2026-12-25). The Project and the introduction of the emulated CADR moved here from Chapter 3.26 (Decision 46). The subtitle, epigraph, introduction and the full outline of both sections are written next, before the chapter is drafted.*

<!-- To be verified by the author: that EigenLisp compiles to a virtual machine, and how it's best described in a sentence. The claim rests on the author's word; one web search found no public description. -->

<div class="alert alert-info">
  <p><strong>Implementation:</strong> The compiler in this chapter's Project is written in Common Lisp, and runs in the Lisp you've been using. The code it writes runs on the usim CADR emulator, because the chapter targets the MIT Lisp Machine.</p>
</div>

This chapter contains:

* Case Study 3.25.1: How Lisp Compilers Work
* Project 3.25.2: A Common Lisp to Lisp Machine Compiler
* Example Implementation 3.25.3

## Case Study 3.25.1

**How Lisp Compilers Work**

* The problem: turning a dynamic, interactive language into fast code, without losing what makes it dynamic and interactive
* How various open-source Lisp compilers actually work, from the inside
* What went into making the best ones the best in practice, and how to measure that
* A virtual machine as the target, an established architecture for a compiler, and what it trades away for portability, small code and a simpler compiler:
  * The Java Virtual Machine, shared by Java, Scala, Clojure and, in Common Lisp, ABCL
  * Common Lisp compilers with a virtual machine of their own: the bytecode of CLISP, CMUCL's byte-code compiler alongside its native one, and Clasp, which has a bytecode machine as well as native code through LLVM
  * The author's own EigenLisp, in passing
  * The Virtual Lisp Machine (VLM) of Symbolics, which emulated a Lisp Machine's instruction set on the DEC Alpha, so that Genera could move there without being ported; the closest relative of this chapter's Project
  * More recent compiler suites: GraalVM with its Truffle framework, and WebAssembly, a virtual machine designed as a compilation target
  * What isn't a virtual machine in this sense: LLVM, in spite of its name, and the virtual machine representation inside CMUCL's native compiler, which only exists while it's compiling

## Project 3.25.2

**A Common Lisp to Lisp Machine Compiler**

### Requirements

* Compiles a subset of Common Lisp to CADR macrocode
* Runs in the reader's own Common Lisp, as a cross-compiler
* Its output loads and runs on the usim CADR emulator, with the same results as the source gives in the reader's own Common Lisp
* Builds on Chapter 2.24, The Compiler

### Tools

* Open source: usim and the LM-3 system sources, set up here and used through Chapter 3.30
* A host computer that runs usim

### Building It

#### Setting Up the Emulated CADR

#### The CADR Architecture

#### Macrocode, the Compiler's Target

*The remaining stages are set in the full outline.*

## Example Implementation 3.25.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-24-00-production-systems/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-26-00-lispos/">Next &raquo;</a><li>
</ul>
