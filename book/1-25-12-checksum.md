<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Catching Mistakes with a Checksum</li>
</ol>

## Exercise 1.25.12

# Catching Mistakes with a Checksum

Octets get damaged.  A disk wears out, a cable picks up some noise, or a program with a mistake in it writes in the wrong place.  A damaged file looks just like a good one, so you need a way to tell.

The trick is to work out a number from all of the octets, and store that number along with them.  Whoever reads the file works it out again.  If the two don't match, something has changed.

### In the File

Add to the end of `octets.lisp`:

```lisp
(defun checksum (octets)
  "Return the sum of OCTETS, cut down to sixteen bits."
  (ldb (byte 16 0) (reduce #'+ octets)))

(defun crc-32 (octets)
  "Return the CRC-32 of OCTETS, as used in PNG and ZIP files."
  (let ((crc #xFFFFFFFF))
    (loop for octet across octets
          do (setf crc (logxor crc octet))
             (dotimes (count 8)
               (setf crc (if (logbitp 0 crc)
                             (logxor (ash crc -1) #xEDB88320)
                             (ash crc -1)))))
    (logxor crc #xFFFFFFFF)))
```

### In the REPL

```lisp
(load "octets.lisp")

(octets:checksum (octets:string-to-octets "Pay Dan $100"))

(octets:checksum (octets:string-to-octets "Pay Dan $900"))

(octets:checksum (octets:string-to-octets "Pay Dan $001"))

(format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "Pay Dan $100")))

(format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "Pay Dan $001")))

(format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "123456789")))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (octets:checksum (octets:string-to-octets "Pay Dan $100"))
818

* (octets:checksum (octets:string-to-octets "Pay Dan $900"))
826

* (octets:checksum (octets:string-to-octets "Pay Dan $001"))
818

* (format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "Pay Dan $100")))
"DE168293"

* (format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "Pay Dan $001")))
"A8D3D832"

* (format nil "~8,'0x" (octets:crc-32 (octets:string-to-octets "123456789")))
"CBF43926"
```

`checksum` just adds everything up.  It notices that 100 has turned into 900.  It doesn't notice that 100 has turned into 001, because the same digits are all still there, and a sum doesn't care what order they're in.  That's the counterexample, and it isn't a rare kind of mistake.

`crc-32` does care.  The letters stand for "cyclic redundancy check".  Every bit that goes in changes the number, and then it's shifted and stirred, so where a bit was matters as much as what it was.  You don't have to understand why `#xEDB88320` is such a good number to stir with.  It was chosen with great care, for the kinds of damage that it can catch, and everybody has to use the same one.

That's also why there's a last form.  When you write a function that has to agree with everybody else's, test it against an answer that somebody else has published.  The CRC-32 of the text `123456789` is supposed to be `CBF43926`, and it is.  If you'd made a mistake in one of those lines, you'd have a perfectly good checksum that nobody else in the world agreed with.

A CRC catches accidents.  It won't stop a person who changes your file on purpose, because they can work out a new CRC as easily as you can.  For that, you need cryptography, which is a different subject.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-11-hex-dump/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-13-format/">Next &raquo;</a><li>
</ul>
