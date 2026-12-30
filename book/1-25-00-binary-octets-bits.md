<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Binary Streams, Octet-Vectors, and Bit-Vectors</li>
</ol>

## Chapter 1.25

# Binary Streams, Octet-Vectors, and Bit-Vectors

> TODO(epigraph): <em>The Door into Summer</em>, Ch. 8, "I counted to ten slowly".
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names taken from the book (Dan, Pete, Belle, Miles, Hired Girl and Flexible Frank, and the years 1970 and 2000), have not been checked against it. -->

Everything that's stored in your computer's memory, or on its disk, is stored as bits, and so is every instruction that it carries out.  When people think of "machine language", they often think of assembly language---but even that is a translation, for the benefit of humans.  The machine---your computer---only understands 1s and 0s.

You can do a lot with high-level programming constructs, but when performance is critical, or you need to get down to the nitty-gritty for fine-tuned control, binary is your friend.  And naturally, Lisp makes it as simple as possible to work with binary data, whether you're talking to another computer over a network, reading somebody else's file format, or connecting to hardware with a driver.

You've seen a little of this before, but only in passing: binary, octal and hexadecimal notation, in Chapter 1.6, bit-vectors in Exercise 1.7.3, and a binary file in Exercise 1.2.17.  Now it's time to put them to work.  We'll start with the bits inside a single integer, and what you can do with them.  Then we'll put bits together into octets, and octets into files.  You'll design a file format of your own, read it back without trusting a word of it, and draw a picture, one byte at a time.  At the end, you'll build a small computer, and write a program for it in the only language that it understands.

This chapter contains:

* [Counting in Bits](/book/1-25-01-counting/)
* [Bit-Wise Logic](/book/1-25-02-logic/)
* [Shifting Bits](/book/1-25-03-shifting/)
* [Bytes inside Integers](/book/1-25-04-bytes/)
* [Signed and Unsigned](/book/1-25-05-signed/)
* [Bit-Vectors](/book/1-25-06-bit-vectors/)
* [Octet Vectors](/book/1-25-07-octet-vectors/)
* [Which End Comes First?](/book/1-25-08-endian/)
* [Text as Octets](/book/1-25-09-text/)
* [Binary Streams, Revisited](/book/1-25-10-streams/)
* [Looking inside a File](/book/1-25-11-hex-dump/)
* [Catching Mistakes with a Checksum](/book/1-25-12-checksum/)
* [Designing a File Format](/book/1-25-13-format/)
* [Reading It Back](/book/1-25-14-reading/)
* [A Picture, Byte by Byte](/book/1-25-15-picture/)
* [A Small Computer](/book/1-25-16-computer/)
* [Hand Compilation](/book/1-25-17-hand-compile/)
* Extra Credit: [An Assembler](/book/1-25-18-assembler/)
* Extra Credit: [Simulating Hardware](/book/1-25-19-hardware/)
* Extra Credit: [Calling Chaosnet](/book/1-25-20-chaosnet/)
* Extra Credit: [What Your Computer Runs](/book/1-25-21-disassemble/)

<ul class="pager">
  <li class="previous"><a href="/book/1-24-18-slime/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-01-counting/">Next &raquo;</a><li>
</ul>
