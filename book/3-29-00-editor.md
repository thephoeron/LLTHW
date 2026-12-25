<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">An Editor for Your LispOS: Changing the Tool While You Use It</li>
</ol>

## Chapter 3.29

# An Editor for Your LispOS: Changing the Tool While You Use It

> "There is no way that writers can be tamed and rendered civilized."
> <footer>Robert A. Heinlein, <em>The Cat Who Walks Through Walls</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude left off the short sentence that comes straight after this one, and belongs with it.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decisions 45 and 49, and approved by the Phoeron the same day. Scope: why an editor written in Lisp, and changed in Lisp while it runs, became the centre of a Lisp programmer's day, with Zmacs as the milestone; the Project is an editor that knows about Lisp, and runs on both interfaces, the one of Chapter 3.27 and the one of Chapter 3.28. Requires Chapters 3.26, 3.27 and 3.28. -->

<!-- Epigraph to complete and verify against the book: a second, shorter sentence comes straight after this one, and belongs with it; the Phoeron supplies it from his own copy. Code examples take their names from The Cat Who Walks Through Walls (STYLE.md, Section 4), confirmed when the chapter is drafted. -->

<!-- Tested on 2026-12-25: a prototype of Stages 1, 2 and 4 to 7, in portable Common Lisp. A buffer of linked lines agrees with a plain string after each of 20,000 random edits, marks included, and undoing all of them leaves it empty. Moving over a form ends at the same character as the reader does, on all 137 top-level forms of the prototypes' own source files. A command typed into the editor is compiled, and used, without restarting it. The same buffer is shown in the 3.27 interface and in the 3.28 one, in Teal, with its definitions as presentations. The tests catch mistakes that were put in on purpose, and SBCL 2.6.11 and Clozure CL 1.13 give the same results. Not tested: any of it on the 64-bit machine; Stages 3, 8 and 9; a real keyboard; large files, which this design makes slow in places; and Extra Credit Project 3.29.4.

Extra Credit Projects 3.29.4 and 3.29.5 were asked for by the Phoeron on 2026-12-25: a Chaosnet of the book's own, instead of a connection to the one that's running today. He named the second one the Hypersphere Network the same day, after an old repository of his, thephoeron/hypersphere, which was for a different protocol: nothing here comes from it. They're designed from AI Memo 628, in the text at github.com/Chaosnet/amber, and the System 303 sources in sys/network/chaos, where the EVAL service is in chsaux.lisp. Prototypes of both, 223 and 144 lines of Common Lisp, were tested in SBCL 2.6.11 the same day. For 3.29.4, Stages 1 to 3 and 6: a message of 200,000 characters arrives whole on a cable that loses a quarter of the packets, repeats a quarter, and delays them by up to two thirds of a second; and two Lisps on one computer, connected over UDP on 127.0.0.1, define and call a function in each other. For 3.29.5, all five Stages, inside of one Lisp: Mallory can't read, change, replay or forge anything, or pass for another machine. The keys and ciphers were ironclad's, on the host; on the reader's machine, they're a device, which is still to be designed. The list for EVAL held addresses, and not keys as it should. Not tested: STATUS, TIME, broadcasts and FILE; the editor at one end; the 64-bit machine; more than five peers; and nobody has reviewed the cryptography.

Screenshots follow STYLE.md, Section 5, from Stage 3 on: the editor in the text interface first, and then in Teal.

The Lisp Machine's editor is counted in the System 303 sources: 42,831 lines, and 524 commands, in sys/zwei. The history comes from encyclopedia articles and the Software Preservation Group's Emacs pages, and is checked against primary sources when drafting: Weinreb's thesis on EINE (1979), Greenberg's own account of Multics Emacs, and Stallman's paper on EMACS (1981). The survey is the Common Lisp Community Survey of 2024. -->

Writers get attached to their tools, and programmers are no better.  Ask a room full of them to agree on a language, and you'll have a discussion; ask them to agree on an editor, and you'll have a war that started in the 1970s and hasn't finished.  In principle, it's only a program for typing text into files.  In practice, it's where a programmer spends the day, and the smallest thing that it does wrong is a thing that it does wrong thousands of times.

Lisp programmers settled on an answer early, and most of them haven't moved since: an editor that you can change, in Lisp, while you're using it.  On the Lisp Machine, that was *Zmacs*, and there wasn't any border between the editor and the rest of the system.  You could put the cursor on a function, compile it into the running machine with a single key, and if the thing that annoyed you was the editor, then it was one of those functions, too.

In this chapter, you'll write an editor of your own for your LispOS.  It will know what a form is, and a definition, and it will compile them into the system that it's running in, so that by the middle of the chapter, you can finish writing your editor inside of your editor.  You'll only write it once, although it runs in both of the interfaces that you've built, and it's the last piece that your system needs before you can live in it.

<div class="alert alert-info">
  <p><strong>Implementation:</strong> This chapter's Project runs on the 64-bit Lisp Machine from Chapter 3.25, inside of the LispOS from Chapter 3.26, and is compiled by your own compiler, which it also calls while it's running. The machine itself still runs in the Common Lisp you've been using.</p>
</div>

This chapter contains:

* Case Study 3.29.1: Why Lisp Programmers Live in Emacs
* Project 3.29.2: An Editor That Knows Lisp
* Example Implementation 3.29.3
* Extra Credit Project 3.29.4: A Chaosnet for 64-Bit Lisp Machines
* Extra Credit Project 3.29.5: The Hypersphere Network

## Case Study 3.29.1

**Why Lisp Programmers Live in Emacs**

* The problem: every programmer's tools are written for somebody slightly different, by people who will never meet them
* A family history
  * EMACS, at MIT in the middle of the 1970s: a set of macros for an older editor, which its users kept adding to, and sharing
  * EINE, by Daniel Weinreb and Mike McMahon, for the Lisp Machine: the first Emacs that was written in Lisp, and the first with windows and a mouse.  Multics Emacs, by Bernard Greenberg, followed in 1978, in Maclisp.
  * ZWEI, the successor of EINE, which was a library for editing text as much as it was an editor.  *Zmacs* was built with it, and so were the Lisp Machine's mail reader and its messages, so that every place you could type in knew the same commands.
  * GNU Emacs, with a Lisp of its own inside of a program in C, which carried the idea to everybody else
  * In Common Lisp: **Hemlock**, from CMUCL, the editor inside of **LispWorks** (commercial), which you can extend in the same way, and **Lem**, which is written in Common Lisp from top to bottom
* Why Emacs, and not another editor
  * It moves over forms, and not only over words and lines, which is what makes all of those parentheses pleasant to work with
  * It's changed in Lisp, by people who already think in Lisp, while it runs, with nothing to restart
  * It can talk to a running Lisp: compile one definition, look up an argument list, follow an error to its source.  Zmacs did it by being in the same system, and SLIME, since 2003, does it by sending messages to another one.
  * It documents itself.  You can ask any key what it does, and the answer comes from the function that does it.
* What it looks like today: in the Common Lisp community's survey of 2024, four out of five people used Emacs, with either SLIME or SLY.  Among programmers in general, it's a small minority, and most of them now use Visual Studio Code.
  * What that costs a newcomer, who came to learn Lisp, and finds two things to learn
  * What other editors have learned from it: extensions, a list of every command that you can search, and a separate process that knows about the language
* In the first person, for the second half: where expertise matters, which is in knowing when to stop.  A tool that can be changed at any moment can also eat every moment you have.

## Project 3.29.2

**An Editor That Knows Lisp**

### Requirements

* Runs on the 64-bit Lisp Machine, inside of the LispOS, in both the text interface of Chapter 3.27 and the window system of Chapter 3.28, from the same source
* Opens, edits and saves files, several at a time, and can take back every change since a file was opened
* Moves over, deletes and moves around whole forms, as well as characters, words and lines
* Compiles the definition under the cursor into the running system, the editor's own included
* Lets the reader define new commands, and give them keys, without restarting anything
* Can say what any key does
* Can be used as a library by other programs

### Tools

* The machine and compiler from Chapter 3.25, the LispOS from Chapter 3.26, and the interfaces from Chapters 3.27 and 3.28
* FiveAM, for tests that run in your own Lisp
* For reading along: the Lisp Machine's own editor, in the LM-3 system sources, and Lem's

### Building It

#### Stage 1: Lines and Marks

* Text as a chain of lines, each one linked to its neighbours, which is how ZWEI did it, and what the alternatives are good at: a gap buffer, as in GNU Emacs, a piece table, and a rope
* *Marks*: places in the text that stay with it while everything around them changes, the cursor first of all
* Inserting and deleting, which are the only two changes that there are

#### Stage 2: Taking It Back

* Undo, as a history of changes, each of which knows its own opposite
* Testing it: thousands of random edits, compared with a plain string that can't be wrong, and then undone, one by one, until there's nothing left

#### Stage 3: Showing It

* Writing a buffer into a window from Chapter 3.27, and keeping the cursor in sight
* Drawing again only the lines that have changed
* A line that's too long for its window

#### Stage 4: Commands and Keys

* A command as an ordinary function, and a table that says which key runs it
* Keys that take more than one stroke, and commands that are called by their names
* Asking a key what it does, and answering with the documentation of its function

#### Stage 5: Knowing Lisp

* Moving over a form without reading it, through strings, comments, and characters that look like parentheses and aren't
* Testing that against the Lisp reader, on every source file you have
* Finding the definition that the cursor is in, indenting, and showing which parenthesis matches

#### Stage 6: The Editor Changes Itself

* Compiling the definition under the cursor into the running system, and going to the mistake if there is one
* Writing a new command in the editor, giving it a key, and using it a moment later (pointing back to Chapter 2.11, Interactive Programming)
* Breaking the editor from the inside, and what you want to have in place before you do: the debugger, and a way back to the last version that worked
* From here on, you can write the rest of this chapter in your own editor

#### Stage 7: Both Interfaces

* The same editor on a grid of characters and on a screen of pixels, and the little that has to know which one it's on
* Selecting text with the mouse, and a tab for every file
* Definitions as presentations, so that a command that wants a function can be pointed at one

#### Stage 8: Finding Things

* Searching while you type, and replacing
* Files, buffers and commands by name, completed by the shell's own completion, from Chapter 3.26
* From a function's name to its definition, and to everything that calls it

#### Stage 9: More Than One Editor

* *Modes*: Lisp, plain text, and one of the reader's own, as sets of keys and commands
* The editor as a library: using it for the shell's input line, and for typing into any other window, as ZWEI did
* Living in it: a day's work in your own system, and a list of what annoyed you, which you now know how to fix

## Example Implementation 3.29.3

*To be written with the chapter.*

## Extra Credit Project 3.29.4

**A Chaosnet for 64-Bit Lisp Machines**

* The goal: the network that MIT made for its Lisp Machines, built again for yours, from the original description.  You'll start two of your machines on the same computer, open the files of one from the editor of the other, and compile a definition on the machine next door.
* Your editor already compiles into the Lisp that it runs in, since Stage 6.  What's new here is that the Lisp at the other end belongs to another machine.
* **Tools:** the specification, David Moon's *Chaosnet* (MIT AI Memo 628, 1981), and the Lisp Machine's own sources.  Nothing else is needed, and nothing leaves your computer.
* Stage 1, what to keep, and what to change: the memo is honest about what it left out, because everybody on the network was in the same few buildings.  Keep its eight fields, its kinds of packets, and its two numbers that say what has arrived and what has been read.  Change the size: every field becomes one word of your machine, holding a small integer, so that sixteen bits of address become sixty-two, and a packet can carry 1,400 octets instead of 488.
* Stage 2, a cable: a program that passes packets between two machines, first inside of one Lisp, where it can lose, repeat and delay them, in the same way every time, and then as a device for your LispOS, over UDP, between two Lisps on the same computer.
* Stage 3, connections: a request, an answer, and then packets that are numbered, sent again until they're receipted, and put back in order when they arrive.  The test is a long message, on a cable that loses a quarter of everything.
* Stage 4, asking: `STATUS` and `TIME`, and finding out which machines are on the cable by asking all of them at once.
* Stage 5, files: a `FILE` service, and opening, editing and saving a file on another machine, with the same keys as one of your own.
* Stage 6, your own SLIME: `EVAL`, a service that the Lisp Machine really had, which reads a form, evaluates it, and prints a list of the values.  The definition under your cursor goes to the other machine, and its answer, or its error, comes back into your editor.
  * On the Lisp Machine, it was on until somebody switched it off.  Yours starts switched off, and then only answers the machines that you've listed, because anybody who can reach it can do anything at all to your system.  That list is worth very little on this network, where a machine can say that it has any address it likes, and that's the reason for the next Project.

## Extra Credit Project 3.29.5

**The Hypersphere Network**

*Requires Extra Credit Project 3.29.4 and Chapter 3.16.*

* The goal: the same network, between people who have never met, with nobody in charge of it.  It's named for a shape whose surface has no center and no edge, so that no point on it is more important than any other.  The memo says in one line that it doesn't provide secure communication, "other than by end-to-end encryption", which leaves the ends free to do it themselves.
* Stage 1, addresses that nobody hands out: every machine makes a pair of keys, and its address is sixty-two bits of a hash of the public one.  Anybody can check that an address belongs to a key, and there's no list to be on.
* Stage 2, meeting: a request and its answer each carry a key made for that one connection, and are signed, so that both ends can work out a secret that nobody on the way can.
* Stage 3, sealing: every packet after that is encrypted, and carries a seal that breaks if anything in it changes.  Numbering the packets already takes care of the ones that are played back.
  * Where it's easy to go wrong: sending anything before both ends have agreed on a key, and using a key twice for two different messages.
* Stage 4, peers: every machine passes on what isn't for it, and learns the way to the others as it goes, but only from packets with good signatures.
* Stage 5, Mallory: a machine in the middle that you write yourself, to read, change, replay and invent packets, and pretend to be somebody else.  None of it should work, except for one thing, because a machine that everything passes through can always refuse to pass it on.
* What it doesn't do: trusting nobody on the way isn't the same as trusting whoever is at the other end.  Somebody still has to decide who may use `EVAL`, and that list should hold whole keys, and not addresses, since sixty-two bits are too few to stake a computer on.  Your own cryptography is for learning from, too: before you use this for anything that matters, have it read by somebody who breaks these things for a living.

<ul class="pager">
  <li class="previous"><a href="/book/3-28-00-window-system/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-30-00-lisp-machine/">Next &raquo;</a><li>
</ul>
