<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Binary Streams, Octet-Vectors, and Bit-Vectors</li>
</ol>

## Chapter 2.19

# Binary Streams, Octet-Vectors, and Bit-Vectors

> "I counted to ten slowly, using binary notation."
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

Everything that happens inside a computer, happens as binary-encoded instruction sequences---and everything that is stored in memory or on your filesystem, is also stored in binary.  When people think of "machine language", they often think in terms of assembly language---but even that is a transliteration for the benefit of humans.  The machine---your computer---only understands 1's and 0's.

You can do a lot with high-level programming constructs, but when performance is critical, or you need to get down to the nitty-gritty for fine-tuned control, binary is your friend.  And naturally, Lisp makes it as simple as possible to work with binary data, whether working over a network, accessing the file system, or connecting to hardware with a driver.

In this chapter we will go into much more detail on the subject of binary streams, octet-vectors, and bit-vectors.  We've seen them all before, but only in passing---now it's time to take on the subjects of signed and unsigned bytes, little-endian and big-endian bit ordering, manipulating bits, conversion between bit-vectors, octet-vectors, and their integer equivalents, and of course, bit-wise logic and binary arithmetic.  We have also already covered the binary, octet, and hexadecimal notation system for integers, but a formal tour of those notations will also be helpful to this discussion, so we'll tackle that first.

## Exercise 2.19.1

**Base and Order**

```lisp

```

## Exercise 2.19.2

**Byte-Vectors**

```lisp

```

## Exercise 2.19.3

**Bit-Vectors**

```lisp

```

## Exercise 2.19.4

**Integers as Bytes**

```lisp

```

## Exercise 2.19.5

**Unsigned Bytes**

```lisp

```

## Exercise 2.19.6

**Signed Bytes**

```lisp

```

## Exercise 2.19.7

**Big-Endian Byte Ordering**

```lisp

```

## Exercise 2.19.8

**Little-Endian Byte Ordering**

```lisp

```

## Exercise 2.19.9

**Bit-Shifting**

```lisp

```

## Exercise 2.19.10

**Bit-wise Logic**

```lisp

```

## Exercise 2.19.11

**Byte-Vector Arithmetic**

```lisp

```

## Exercise 2.19.12

**Bit-Vector Arithmetic**

```lisp

```

## Exercise 2.19.13

**Binary Streams**

```lisp

```

## Exercise 2.19.14

**Binary File Formats**

```lisp

```

## Exercise 2.19.15

**Outputting Binary Files**

```lisp

```

## Exercise 2.19.16

**Reading Binary Files**

```lisp

```

## Exercise 2.19.17

**Binary Files as Programs**

```lisp

```

## Exercise 2.19.18

**Hand Compilation**

```lisp

```

## Exercise 2.19.19

**Binary Sockets and Networks**

```lisp

```

## Extra Credit Exercise 2.19.20

**Simulating Hardware in Lisp**

```lisp

```

## Extra Credit Exercise 2.19.21

**Binary Instruction Sets**

```lisp

```

## Extra Credit Exercise 2.19.22

**Assembly Instructions**

```lisp

```

<ul class="pager">
  <li class="previous"><a href="/book/2-18-0-number-theory/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-0-vector-lisps/">Next &raquo;</a><li>
</ul>
