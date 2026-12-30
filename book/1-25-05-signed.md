<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Signed and Unsigned</li>
</ol>

## Exercise 1.25.5

# Signed and Unsigned

Eight bits can be in 256 different patterns.  If you use them all for numbers from 0 up, you get to 255, and that's an *unsigned* octet.  But what if you need a number below zero?  There's no room for a minus sign.  All you have is ones and zeros.

The answer that nearly every computer uses is called *two's complement*.  The patterns that start with a 1 are taken to be negative.

### In the REPL

```lisp
(defun signed-octet (octet)
  "Read the bits of OCTET, from 0 to 255, as a signed number."
  (if (logbitp 7 octet)
      (- octet 256)
      octet))

(defun unsigned-octet (number)
  "Return the octet with the same bits as NUMBER, from -128 to 127."
  (check-type number (signed-byte 8))
  (ldb (byte 8 0) number))

(mapcar #'signed-octet '(0 1 127 128 254 255))

(mapcar #'unsigned-octet '(0 1 127 -128 -2 -1))

(format nil "~8,'0b" (unsigned-octet -5))

(typep 200 '(unsigned-byte 8))

(typep 200 '(signed-byte 8))

(signed-octet (ldb (byte 8 0) (+ (unsigned-octet -5) 3)))

(format nil "~8,'0b" (ldb (byte 8 0) (lognot 5)))

(unsigned-octet 200)
```

### What You Should See

```lisp
* (defun signed-octet (octet)
    "Read the bits of OCTET, from 0 to 255, as a signed number."
    (if (logbitp 7 octet)
        (- octet 256)
        octet))
SIGNED-OCTET

* (defun unsigned-octet (number)
    "Return the octet with the same bits as NUMBER, from -128 to 127."
    (check-type number (signed-byte 8))
    (ldb (byte 8 0) number))
UNSIGNED-OCTET

* (mapcar #'signed-octet '(0 1 127 128 254 255))
(0 1 127 -128 -2 -1)

* (mapcar #'unsigned-octet '(0 1 127 -128 -2 -1))
(0 1 127 128 254 255)

* (format nil "~8,'0b" (unsigned-octet -5))
"11111011"

* (typep 200 '(unsigned-byte 8))
T

* (typep 200 '(signed-byte 8))
NIL

* (signed-octet (ldb (byte 8 0) (+ (unsigned-octet -5) 3)))
-2

* (format nil "~8,'0b" (ldb (byte 8 0) (lognot 5)))
"11111010"

* (unsigned-octet 200)
;; Error (TYPE-ERROR): The value of NUMBER is 200, which is not of type (SIGNED-BYTE 8).
```

Think of the odometer in an old car.  Turn it back one from 000, and it says 999.  In the same way, one less than `00000000` is `11111111`, so that's what stands for -1.  -2 is the one before it, and so on down to -128.

The types are `(unsigned-byte 8)`, for 0 to 255, and `(signed-byte 8)`, for -128 to 127.  They're both eight bits wide, and there are 256 numbers in each.

Nothing in the octet itself tells you which one it is.  `11111011` is 251, or it's -5, and only the person who wrote it knows.  If you guess wrong, you'll get a number that looks perfectly reasonable.

Why did anybody choose something so strange?  Because addition just works.  Add 3 to the octet for -5, throw away anything past the eighth bit, and you have the octet for -2.  The machine doesn't have to know that there were any negative numbers there at all.

Now you can see why `(lognot 5)` was -6.  Flipping every bit of a number always gives you one less than its negative.  Lisp's integers act as if they went on forever to the left, with 0s in front of the positive ones, and 1s in front of the negative ones.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-04-bytes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-06-bit-vectors/">Next &raquo;</a><li>
</ul>
