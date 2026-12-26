<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Shifting Bits</li>
</ol>

## Exercise 1.25.3

# Shifting Bits

In decimal, you multiply a number by ten by writing a zero after it.  In binary, a zero on the end multiplies by two.  Moving bits along like this is called *shifting*, and in Lisp, it's done with `ash`, for "arithmetic shift".

### In the REPL

```lisp
(format nil "~b" (ash #b101 3))

(ash 5 3)

(ash 40 -3)

(ash 5 -1)

(ash -5 -1)

(ash 1 100)

(ash 200 1)

(logand (ash 200 1) #xFF)

(defun rotate-left (octet count)
  "Move the bits of OCTET left by COUNT places, and bring back the ones
that fall off the end."
  (logand #xFF (logior (ash octet count) (ash octet (- count 8)))))

(format nil "~8,'0b" (rotate-left #b11000001 1))

(rotate-left (rotate-left 193 3) 5)
```

### What You Should See

```lisp
* (format nil "~b" (ash #b101 3))
"101000"

* (ash 5 3)
40

* (ash 40 -3)
5

* (ash 5 -1)
2

* (ash -5 -1)
-3

* (ash 1 100)
1267650600228229401496703205376

* (ash 200 1)
400

* (logand (ash 200 1) #xFF)
144

* (defun rotate-left (octet count)
    "Move the bits of OCTET left by COUNT places, and bring back the ones
that fall off the end."
    (logand #xFF (logior (ash octet count) (ash octet (- count 8)))))
ROTATE-LEFT

* (format nil "~8,'0b" (rotate-left #b11000001 1))
"10000011"

* (rotate-left (rotate-left 193 3) 5)
193
```

A positive count shifts to the left, and a negative one shifts to the right.  Shifting 5 left by three places multiplies it by eight.  Shifting to the right divides, and the bits that go past the end are lost, so half of 5 is 2.  It always rounds down, like `floor`, and half of -5 is -3.

In most languages, an integer has a fixed number of bits, and if you shift too far to the left, the high bits fall off the end.  Lisp's integers are as long as they need to be, so nothing's ever lost.  One shifted left by a hundred places is a perfectly good number.

That's nearly always what you want.  In this chapter, though, you'll often be working on somebody else's terms, in boxes of a fixed size.  Then you have to cut the number down yourself.  `(logand number #xFF)` keeps the lowest eight bits, and throws the rest away.  That's how 400 became 144.

`rotate-left` does better, and brings the lost bits back in on the other side.  Its two halves shift the same number in opposite directions, and `logior` puts them together.  Turning by three places and then by five is a full circle, so you get back what you put in.  Codes and checksums do this all the time, because it stirs the bits around without losing any.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-02-logic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-04-bytes/">Next &raquo;</a><li>
</ul>
