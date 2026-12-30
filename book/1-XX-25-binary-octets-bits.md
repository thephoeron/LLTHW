<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.25 has been written as one file per exercise, starting at <code>1-25-00-binary-octets-bits.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Binary Streams, Octet-Vectors, and Bit-Vectors</li>
</ol>

## Chapter 1.25

# Binary Streams, Octet-Vectors, and Bit-Vectors

> "I counted to ten slowly, using binary notation."
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

Everything that's stored in your computer's memory, or on its disk, is stored as bits, and so is every instruction that it carries out.  When people think of "machine language", they often think of assembly language---but even that is a translation, for the benefit of humans.  The machine---your computer---only understands 1s and 0s.

You can do a lot with high-level programming constructs, but when performance is critical, or you need to get down to the nitty-gritty for fine-tuned control, binary is your friend.  And naturally, Lisp makes it as simple as possible to work with binary data, whether you're talking to another computer over a network, reading somebody else's file format, or connecting to hardware with a driver.

You've seen a little of this before, but only in passing: binary, octal and hexadecimal notation, in Chapter 1.6, bit-vectors in Exercise 1.7.3, and a binary file in Exercise 1.2.17.  Now it's time to put them to work.  We'll start with the bits inside a single integer, and what you can do with them.  Then we'll put bits together into octets, and octets into files.  You'll design a file format of your own, read it back without trusting a word of it, and draw a picture, one byte at a time.  At the end, you'll build a small computer, and write a program for it in the only language that it understands.

This chapter will contain exercises on:

* Counting in Bits
* Bit-Wise Logic
* Shifting Bits
* Bytes inside Integers
* Signed and Unsigned
* Bit-Vectors
* Octet Vectors
* Which End Comes First?
* Text as Octets
* Binary Streams, Revisited
* Looking inside a File
* Catching Mistakes with a Checksum
* Designing a File Format
* Reading It Back
* A Picture, Byte by Byte
* A Small Computer
* Hand Compilation

Extra Credit exercises on:

* An Assembler
* Simulating Hardware
* Binary Data over a Network
* What Your Computer Runs

## Exercise 1.25.1

**Counting in Bits**

An integer as a row of bits, picking up from the notations of Chapter 1.6: `logbitp`, `logcount` and `integer-length`.  How high you can count on ten fingers.

## Exercise 1.25.2

**Bit-Wise Logic**

`logand`, `logior`, `logxor` and `lognot`.  Using one integer as a set of switches: turning them on and off, and asking about them, with a mask.  The counterexample: `and` and `or` don't do this.

## Exercise 1.25.3

**Shifting Bits**

`ash`, to the left and to the right, and what it has to do with multiplying and dividing by two.  Lisp's integers don't fall off the end, as they do in most languages, so you have to cut them short yourself when you want that.

## Exercise 1.25.4

**Bytes inside Integers**

`byte`, `ldb` and `dpb`: taking a field of bits out of an integer, and putting one in.  In Lisp, a byte can be any size.  The word *octet* is for exactly eight bits.

## Exercise 1.25.5

**Signed and Unsigned**

The types `(unsigned-byte 8)` and `(signed-byte 8)`, and two's complement.  The same eight bits as two different numbers, and functions that go from one to the other.

## Exercise 1.25.6

**Bit-Vectors**

`#*1011`, `bit`, `bit-and` and its relatives, and the sequence functions on a vector of bits.  Going from a bit-vector to an integer, and back.

## Exercise 1.25.7

**Octet Vectors**

Making, filling and comparing vectors of `(unsigned-byte 8)`.  Teaches everything that's needed from Extra Credit Exercise 1.7.13, so that nobody has to have done it.

## Exercise 1.25.8

**Which End Comes First?**

Big-endian and little-endian: splitting an integer into octets, and putting it back together, in either order.  What goes wrong when two programs disagree.

## Exercise 1.25.9

**Text as Octets**

Encoding a string as UTF-8 by hand, with the tools from this chapter, picking up from Exercise 1.2.3.  Why the number of characters and the number of octets aren't the same.  Chapter 1.26 has a library for it.

## Exercise 1.25.10

**Binary Streams, Revisited**

`read-byte`, `write-byte`, `read-sequence` and `write-sequence`, and `file-length` in octets.  Exercise 1.2.17 was a first look, and this is the rest.

## Exercise 1.25.11

**Looking inside a File**

Writing a hex dump, with `format`, and using it on files of your own, and on one that you didn't write.

## Exercise 1.25.12

**Catching Mistakes with a Checksum**

Finding out if data was damaged on its way: a simple sum, the changes that it misses, and then CRC-32, tested against its published check value.

## Exercise 1.25.13

**Designing a File Format**

A format of your own for a small parts catalogue: a signature, a version, a count, the records, and a checksum.  Writing it to a file, and looking at it with the hex dump.

## Exercise 1.25.14

**Reading It Back**

Reading the same format, and believing nothing: a wrong signature, a newer version, a file that's been cut short, a count that can't be right.  Conditions from Chapter 1.19, tests from Chapter 1.20, and Robust Programming.

## Exercise 1.25.15

**A Picture, Byte by Byte**

Writing a real format that somebody else designed: a BMP image, which any computer can open.  Reading a specification.  Little-endian fields, signed and unsigned.

## Exercise 1.25.16

**A Small Computer**

Programs are binary files, too.  An interpreter for a tiny machine, with a few registers, a memory made of octets, and ten or so instructions.

## Exercise 1.25.17

**Hand Compilation**

Writing a program for that machine as octets, by hand, running it, and saving it to a file.  Why nobody does it this way any more.

## Extra Credit Exercise 1.25.18

**An Assembler**

Letting Lisp do the hand compilation: instructions as S-expressions, with labels, turned into octets.  Points ahead to Chapter 1.29, on DSLs, and to Project 3.7.1.

## Extra Credit Exercise 1.25.19

**Simulating Hardware**

Logic gates as functions, a half adder, a full adder, and then an adder for whole bit-vectors: arithmetic with no `+` in it.

## Extra Credit Exercise 1.25.20

**Binary Data over a Network**

Chaosnet, the network that was built for the MIT Lisp Machines.  Making a real Chaosnet packet out of octets, one that asks for the `TIME`, and sending it to a small server of your own, on the same computer, with the `usocket` library.  Little-endian Chaosnet beside the big-endian Internet.  The global Chaosnet that hobbyists run today.  Introduces what it needs, since Chapter 1.22 is Extra Credit.

## Extra Credit Exercise 1.25.21

**What Your Computer Runs**

`disassemble` on a small function, before and after its types are declared, to see the instructions and the octets that they're made of.  The output depends on the computer.  Points ahead to Chapter 2.24.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-18-slime/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-26-essential-libs/">Next &raquo;</a><li>
</ul>
