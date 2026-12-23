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

Everything that happens inside a computer, happens as binary-encoded instruction sequences---and everything that is stored in memory or on your filesystem, is also stored in binary.  When people think of "machine language", they often think in terms of assembly language---but even that is a transliteration for the benefit of humans.  The machine---your computer---only understands 1's and 0's.

You can do a lot with high-level programming constructs, but when performance is critical, or you need to get down to the nitty-gritty for fine-tuned control, binary is your friend.  And naturally, Lisp makes it as simple as possible to work with binary data, whether working over a network, accessing the file system, or connecting to hardware with a driver.

In this chapter we will go into much more detail on the subject of binary streams, octet-vectors, and bit-vectors.  We've seen them all before, but only in passing---now it's time to take on the subjects of signed and unsigned bytes, little-endian and big-endian bit ordering, manipulating bits, conversion between bit-vectors, octet-vectors, and their integer equivalents, and of course, bit-wise logic and binary arithmetic.  We have also already covered the binary, octet, and hexadecimal notation system for integers, but a formal tour of those notations will also be helpful to this discussion, so we'll tackle that first.

## Exercise 1.25.1

**Base and Order**

```lisp

```

## Exercise 1.25.2

**Byte-Vectors**

```lisp

```

## Exercise 1.25.3

**Bit-Vectors**

```lisp

```

## Exercise 1.25.4

**Integers as Bytes**

```lisp

```

## Exercise 1.25.5

**Unsigned Bytes**

```lisp

```

## Exercise 1.25.6

**Signed Bytes**

```lisp

```

## Exercise 1.25.7

**Big-Endian Byte Ordering**

```lisp

```

## Exercise 1.25.8

**Little-Endian Byte Ordering**

```lisp

```

## Exercise 1.25.9

**Bit-Shifting**

```lisp

```

## Exercise 1.25.10

**Bit-wise Logic**

```lisp

```

## Exercise 1.25.11

**Byte-Vector Arithmetic**

```lisp

```

## Exercise 1.25.12

**Bit-Vector Arithmetic**

```lisp

```

## Exercise 1.25.13

**Binary Streams**

```lisp

```

## Exercise 1.25.14

**Binary File Formats**

```lisp

```

## Exercise 1.25.15

**Outputting Binary Files**

```lisp

```

## Exercise 1.25.16

**Reading Binary Files**

```lisp

```

## Exercise 1.25.17

**Binary Files as Programs**

```lisp

```

## Exercise 1.25.18

**Hand Compilation**

```lisp

```

## Exercise 1.25.19

**Binary Sockets and Networks**

```lisp

```

## Extra Credit Exercise 1.25.20

**Simulating Hardware in Lisp**

```lisp

```

## Extra Credit Exercise 1.25.21

**Binary Instruction Sets**

```lisp

```

## Extra Credit Exercise 1.25.22

**Assembly Instructions**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/1-24-0-docs-and-inspection/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-0-essential-libs/">Next &raquo;</a><li>
</ul>
