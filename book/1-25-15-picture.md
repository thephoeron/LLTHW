<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">A Picture, Byte by Byte</li>
</ol>

## Exercise 1.25.15

# A Picture, Byte by Byte

So far, you've read and written your own format.  Most of the time, it's somebody else's, and there's a specification, and you have to do exactly what it says.  This one has a reward at the end, because any computer can show you the result.

BMP is an old and simple format for pictures.  Its numbers are all little-endian.  The file starts with 14 octets about the file, then 40 about the picture, and then come the colours, three octets for each dot.  These are the parts of the specification that you need:

| Octets | What they hold |
|---|---|
| 2 | The signature, `BM` |
| 4 | The size of the whole file |
| 4 | Zero |
| 4 | Where the colours start, which is octet 54 |
| 4 | The size of the rest of the header, which is 40 |
| 4 | The width, in dots |
| 4 | The height, in dots, *signed*: if it's negative, the top row comes first |
| 2 | Always 1 |
| 2 | How many bits each dot takes, which is 24 |
| 4 | Zero, for "not compressed" |
| 4 | The size of all the colours |
| 16 | Zeros, for things that you don't need |

Each dot is three octets, for blue, green and red, in that order.  And each row has to be a multiple of four octets long, so there may be some zeros on the end.

### In the File

Create `picture.lisp`:

```lisp
(defpackage :picture
  (:use :cl :octets)
  (:export #:encode-picture)
  (:documentation "Turn rows of characters into BMP pictures."))

(in-package :picture)

(defun little (integer size)
  "Return the low SIZE octets of INTEGER, little end first."
  (integer-to-octets (ldb (byte (* 8 size) 0) integer) size
                     :order :little))

(defun encode-row (row colours scale)
  "Return the octets for ROW, with each character SCALE dots wide."
  (let ((dots (loop for character across row
                    for colour = (cdr (assoc character colours))
                    append (loop repeat scale collect (little colour 3)))))
    (join (append dots
                  (list (make-octets (mod (- (* 3 (length dots))) 4)))))))

(defun encode-picture (rows colours &key (scale 1))
  "Return a BMP picture of ROWS, a list of strings of the same length.
COLOURS is an alist from characters to colours, such as #xFF8000."
  (let* ((width (* scale (length (first rows))))
         (height (* scale (length rows)))
         (pixels (join (loop for row in rows
                             for octets = (encode-row row colours scale)
                             append (loop repeat scale collect octets)))))
    (join (list (string-to-octets "BM")
                (little (+ 54 (length pixels)) 4)
                (little 0 4)
                (little 54 4)
                (little 40 4)
                (little width 4)
                (little (- height) 4)
                (little 1 2)
                (little 24 2)
                (little 0 4)
                (little (length pixels) 4)
                (make-octets 16)
                pixels))))
```

### In the REPL

```lisp
(load "octets.lisp")

(load "picture.lisp")

(defparameter *pete*
  '(" #         # "
    " ##       ## "
    " #o#######o# "
    " #ooooooooo# "
    "#ooooooooooo#"
    "#oo#ooooo#oo#"
    "#oo#ooooo#oo#"
    "#ooooopooooo#"
    "#oooo#o#oooo#"
    " #ooooooooo# "
    "  #########  "))

(defparameter *colours*
  '((#\Space . #xADD8E6) (#\# . #x202020) (#\o . #xFF8000) (#\p . #xFFC0CB)))

(defparameter *file* (picture:encode-picture *pete* *colours* :scale 20))

(octets:hex-dump (subseq *file* 0 64))

(octets:save-octets *file* "pete.bmp")
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (load "picture.lisp")
T

* (defparameter *pete*
    '(" #         # "
      " ##       ## "
      " #o#######o# "
      " #ooooooooo# "
      "#ooooooooooo#"
      "#oo#ooooo#oo#"
      "#oo#ooooo#oo#"
      "#ooooopooooo#"
      "#oooo#o#oooo#"
      " #ooooooooo# "
      "  #########  "))
*PETE*

* (defparameter *colours*
    '((#\Space . #xADD8E6) (#\# . #x202020) (#\o . #xFF8000) (#\p . #xFFC0CB)))
*COLOURS*

* (defparameter *file* (picture:encode-picture *pete* *colours* :scale 20))
*FILE*

* (octets:hex-dump (subseq *file* 0 64))
000000  42 4D 86 9E 02 00 00 00 00 00 36 00 00 00 28 00  BM........6...(.
000010  00 00 04 01 00 00 24 FF FF FF 01 00 18 00 00 00  ......$.........
000020  00 00 50 9E 02 00 00 00 00 00 00 00 00 00 00 00  ..P.............
000030  00 00 00 00 00 00 E6 D8 AD E6 D8 AD E6 D8 AD E6  ................
NIL

* (octets:save-octets *file* "pete.bmp")
171654
```

<!-- To be verified by the author (2026-12-23): Pete's colour.  The orange fur is a guess.  If the book describes him, change #xFF8000 in *colours* and the words "orange cat" below, and check the paragraph about #xFF8000. -->

Now find `pete.bmp` in your folder, and open it.  You should see an orange cat, on a light blue background.  If you do, then you've followed the specification, down to the last octet.

`little` does two jobs.  Most of its numbers are ordinary, but the height is negative, and as you learned in Exercise 1.25.5, taking its lowest 32 bits gives you two's complement.  Find it in the dump: the height starts at `16`, and it's `24 FF FF FF`, for -220.

It does the colours for you as well.  `#xFF8000` has red at the big end, and the file wants blue first.  That's the same as writing it little end first.

If your picture doesn't open, don't stare at the code.  Look at the hex dump, with the table beside it, and go through it one line at a time.  Nearly always, it's a size that's wrong, or an octet too many somewhere near the beginning, which has pushed everything after it out of place.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-14-reading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-16-computer/">Next &raquo;</a><li>
</ul>
