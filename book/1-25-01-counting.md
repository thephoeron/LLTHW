<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Counting in Bits</li>
</ol>

## Exercise 1.25.1

# Counting in Bits

How high can you count on your fingers?  If you put up one finger for each thing, you'll get to ten.  But if every finger is a *bit*, which is either up or down, then what matters is not only how many are up, but which ones.

In Exercise 1.6.5, you read and printed integers in binary.  Lisp can also look at an integer as if it were a row of bits, and answer questions about it.

### In the REPL

```lisp
(loop for number from 1 to 10
      collect (format nil "~4,'0b" number))

(logbitp 0 10)

(logbitp 1 10)

(logcount 10)

(integer-length 10)

(defun fingers (number)
  "Return a list of the fingers that are up when you count to NUMBER."
  (loop for finger from 0 below 10
        when (logbitp finger number)
          collect (1+ finger)))

(fingers 10)

(fingers 687)

(fingers 1023)

(fingers 1024)

(mapcar #'integer-length '(255 256 1023 1024))
```

### What You Should See

```lisp
* (loop for number from 1 to 10
        collect (format nil "~4,'0b" number))
("0001" "0010" "0011" "0100" "0101" "0110" "0111" "1000" "1001" "1010")

* (logbitp 0 10)
NIL

* (logbitp 1 10)
T

* (logcount 10)
2

* (integer-length 10)
4

* (defun fingers (number)
    "Return a list of the fingers that are up when you count to NUMBER."
    (loop for finger from 0 below 10
          when (logbitp finger number)
            collect (1+ finger)))
FINGERS

* (fingers 10)
(2 4)

* (fingers 687)
(1 2 3 4 6 8 10)

* (fingers 1023)
(1 2 3 4 5 6 7 8 9 10)

* (fingers 1024)
NIL

* (mapcar #'integer-length '(255 256 1023 1024))
(8 9 10 11)
```

Bits are numbered from the right, starting with 0, and each one is worth twice as much as the one before it.  Bit 0 is worth 1, bit 1 is worth 2, bit 2 is worth 4, and so on.  `logbitp` asks if a certain bit is a 1.  10 is 8 plus 2, so bits 3 and 1 are up, and the others are down.

`logcount` tells you how many of the bits are 1s, and `integer-length` tells you how many bits you need to write the number at all.

With ten fingers, you can count to 1023.  Bit 10 is worth 1024, and you'd have to take off a shoe for that one, which is why `(fingers 1024)` returns an empty list.  None of the ten bits that you looked at is up.

The last form shows something that you'll run into over and over.  255 is the largest number that fits in eight bits, and 256 needs nine.  Whenever you see a limit of 255 in a program, or 65,535, you'll know that somebody ran out of fingers.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-00-binary-octets-bits/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-02-logic/">Next &raquo;</a><li>
</ul>
