<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Designing a File Format</li>
</ol>

## Exercise 1.25.13

# Designing a File Format

You now have all the pieces for a file format of your own.  Dan wants to store a catalogue of robot parts.  You could write it with `prin1`, as you did in Exercise 1.24.13, and most of the time, you should.  But suppose that it has to be read by a program that isn't written in Lisp, on a robot with very little memory.

A format starts with a decision about every octet.  Write it down before you write any code:

| Octets | What they hold |
|---|---|
| 4 | The signature, `PART` in ASCII |
| 1 | The version of the format, which is 1 |
| 2 | How many parts there are |
| *varies* | The parts, one after another |
| 4 | The CRC-32 of everything before it |

And this is a part:

| Octets | What they hold |
|---|---|
| 1 | How many octets the name takes up |
| *varies* | The name, in UTF-8 |
| 4 | The price, in cents |
| 2 | How many are in stock |

All of the numbers are unsigned, and big-endian.

### In the File

Create `catalogue.lisp`:

```lisp
(defpackage :catalogue
  (:use :cl :octets)
  (:export #:encode-catalogue #:decode-catalogue #:bad-catalogue)
  (:documentation "Store a catalogue of parts in a compact format."))

(in-package :catalogue)

(defparameter *signature* (string-to-octets "PART")
  "The octets that every catalogue starts with.")

(defparameter *version* 1
  "The version of the format that this code reads and writes.")

(defun encode-part (part)
  "Return the octets for PART, a plist with a :NAME, :PRICE and :STOCK."
  (let ((name (string-to-octets (getf part :name))))
    (join (list (integer-to-octets (length name) 1)
                name
                (integer-to-octets (getf part :price) 4)
                (integer-to-octets (getf part :stock) 2)))))

(defun encode-catalogue (parts)
  "Return the octets for a catalogue of PARTS, a list of plists."
  (let ((body (join (list* *signature*
                           (integer-to-octets *version* 1)
                           (integer-to-octets (length parts) 2)
                           (mapcar #'encode-part parts)))))
    (join (list body (integer-to-octets (crc-32 body) 4)))))
```

### In the REPL

```lisp
(load "octets.lisp")

(load "catalogue.lisp")

(defparameter *parts*
  '((:name "motor" :price 1850 :stock 500)
    (:name "café table" :price 12000 :stock 2)))

(octets:hex-dump (catalogue:encode-catalogue *parts*))

(octets:save-octets (catalogue:encode-catalogue *parts*) "parts.cat")

(catalogue:encode-catalogue '((:name "gold wheel" :price 5000000000 :stock 1)))
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (load "catalogue.lisp")
T

* (defparameter *parts*
    '((:name "motor" :price 1850 :stock 500)
      (:name "café table" :price 12000 :stock 2)))
*PARTS*

* (octets:hex-dump (catalogue:encode-catalogue *parts*))
000000  50 41 52 54 01 00 02 05 6D 6F 74 6F 72 00 00 07  PART....motor...
000010  3A 01 F4 0B 63 61 66 C3 A9 20 74 61 62 6C 65 00  :...caf.. table.
000020  00 2E E0 00 02 82 CB C4 1D                       .........
NIL

* (octets:save-octets (catalogue:encode-catalogue *parts*) "parts.cat")
41

* (catalogue:encode-catalogue '((:name "gold wheel" :price 5000000000 :stock 1)))
;; Error (SIMPLE-ERROR): 5000000000 doesn't fit in 4 octets.
```

Follow the hex dump along with the tables.  `50 41 52 54` is the signature, and you can read it on the right.  `01` is the version, and `00 02` says that there are two parts.  Then comes the first part.  `05` is the length of its name, the next five octets are "motor", `00 00 07 3A` is 1850, and `01 F4` is 500.

Every one of these decisions has a reason:

* The *signature* lets a program refuse the wrong file at once.
* The *version* is there because you'll want to change the format one day, and there'll be old files, and old programs, still around.  It costs one octet now.  Adding it later is very hard.
* The *length* comes before the name, so the program that reads it knows how much to take.  It's the number of octets, not the number of characters.
* The *CRC* comes last, so that it can cover everything else.

There are limits hidden in here as well.  A name can't be longer than 255 octets, and nothing can cost more than 42,949,672 dollars and 95 cents.  The last form runs into that.  `integer-to-octets` refuses, and that's much better than a gold wheel for a few dollars.  When you choose a size, you're choosing a limit, so write that down as well.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-12-checksum/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-14-reading/">Next &raquo;</a><li>
</ul>
