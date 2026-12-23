<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Octet Vectors</li>
</ol>

## Exercise 1.25.7

# Octet Vectors

Files and networks don't deal in single bits.  They deal in octets, and in Lisp, you keep those in a vector whose element type is `(unsigned-byte 8)`.  Everything in the rest of this chapter is done with octet vectors, so begin by making a small library for them.

Create a folder named `binary`, and start Lisp there.

### In the File

Create `octets.lisp`.  You'll write the rest of the functions that it exports over the next few exercises:

```lisp
(defpackage :octets
  (:use :cl)
  (:export #:octet #:octets #:make-octets #:join
           #:integer-to-octets #:octets-to-integer
           #:string-to-octets #:octets-to-string
           #:save-octets #:load-octets
           #:hex-dump #:checksum #:crc-32)
  (:documentation "Work with vectors of octets."))

(in-package :octets)

(deftype octet ()
  "Eight bits, as an integer from 0 to 255."
  '(unsigned-byte 8))

(deftype octets ()
  "A vector of octets."
  '(simple-array octet (*)))

(defun make-octets (size)
  "Return a vector of SIZE octets, all of them zero."
  (make-array size :element-type 'octet :initial-element 0))

(defun octets (&rest values)
  "Return a vector that holds VALUES, which must be octets."
  (coerce values 'octets))

(defun join (pieces)
  "Return one vector with the octets from all of PIECES, in order."
  (let ((whole (make-octets (reduce #'+ pieces :key #'length)))
        (start 0))
    (dolist (piece pieces whole)
      (replace whole piece :start1 start)
      (incf start (length piece)))))
```

### In the REPL

```lisp
(load "octets.lisp")

(octets:make-octets 4)

(defparameter *frank* (octets:octets 70 114 97 110 107))

(aref *frank* 0)

(array-element-type *frank*)

(typep *frank* 'octets:octets)

(typep #(70 114 97 110 107) 'octets:octets)

(octets:join (list (octets:octets 1 2) *frank* (octets:octets 3)))

(subseq *frank* 1 3)

(equal *frank* (octets:octets 70 114 97 110 107))

(equalp *frank* (octets:octets 70 114 97 110 107))

(octets:octets 255 256)
```

### What You Should See

```lisp
* (load "octets.lisp")
T

* (octets:make-octets 4)
#(0 0 0 0)

* (defparameter *frank* (octets:octets 70 114 97 110 107))
*FRANK*

* (aref *frank* 0)
70

* (array-element-type *frank*)
(UNSIGNED-BYTE 8)

* (typep *frank* 'octets:octets)
T

* (typep #(70 114 97 110 107) 'octets:octets)
NIL

* (octets:join (list (octets:octets 1 2) *frank* (octets:octets 3)))
#(1 2 70 114 97 110 107 3)

* (subseq *frank* 1 3)
#(114 97)

* (equal *frank* (octets:octets 70 114 97 110 107))
NIL

* (equalp *frank* (octets:octets 70 114 97 110 107))
T

* (octets:octets 255 256)
;; Error (TYPE-ERROR): The value 256 is not of type (UNSIGNED-BYTE 8)
```

An octet vector prints just like any other vector, so you can't tell by looking.  `array-element-type` can tell, and so can `typep`.  The vector that you typed with `#(...)` has the same numbers in it, and it's still not an octet vector, because it could hold anything.  That matters when you hand it to a function that writes to a file.

It's a vector, so `aref`, `subseq`, `replace` and `length` all do what you'd expect.  `replace` is the one that you may not have used much.  It copies one sequence on top of another, starting at `:start1`, and it makes `join` very short.

When you compare two of them, use `equalp`.  As you learned in Exercise 1.13.5, `equal` looks inside strings and bit-vectors, but for any other vector, it only asks if they're the very same object.

`octets` is the name of a type, and also of a function that makes one.  They don't get in each other's way, any more than the type `list` and the function `list` do.  It refuses 256, in SBCL, at least.  The Standard doesn't promise that you'll be caught.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-06-bit-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-08-endian/">Next &raquo;</a><li>
</ul>
