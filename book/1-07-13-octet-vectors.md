<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Extra Credit: Octet Vectors</li>
</ol>

## Extra Credit Exercise 1.7.13

# Octet Vectors

An *octet* is eight bits: a whole number from 0 to 255, which is exactly what the type `(unsigned-byte 8)` describes.  A vector specialized to that type is an *octet vector*, and it's how Lisp programs hold raw binary data, like network packets and the contents of files.  This exercise is only a first look; you'll work with octet vectors, bit-vectors and binary streams in depth in Chapter 1.25.

### In the REPL

```lisp
(defparameter *packet* (make-array 6 :element-type '(unsigned-byte 8) :initial-element 0))

*packet*

(array-element-type *packet*)

(setf (aref *packet* 0) 255)

(setf (aref *packet* 0) 256)

(map-into *packet* #'char-code "Friday")

(map 'string #'code-char *packet*)

(typep 256 '(unsigned-byte 8))

(typep -1 '(unsigned-byte 8))
```

### What You Should See

```lisp
* (defparameter *packet* (make-array 6 :element-type '(unsigned-byte 8) :initial-element 0))
*PACKET*

* *packet*
#(0 0 0 0 0 0)

* (array-element-type *packet*)
(UNSIGNED-BYTE 8)

* (setf (aref *packet* 0) 255)
255

* (setf (aref *packet* 0) 256)
;; Error (TYPE-ERROR): The value 256 is not of type (UNSIGNED-BYTE 8)

* (map-into *packet* #'char-code "Friday")
#(70 114 105 100 97 121)

* (map 'string #'code-char *packet*)
"Friday"

* (typep 256 '(unsigned-byte 8))
NIL

* (typep -1 '(unsigned-byte 8))
NIL
```

`*packet*` holds six octets.  Most implementations, SBCL included, really do provide a specialized array for `(unsigned-byte 8)`, so `array-element-type` reports it back, but the Standard allows an implementation to upgrade it to a larger type instead.  255 fits in eight bits, but 256 needs nine, and SBCL refuses to store it, though the Standard doesn't require that check.  `typep` shows the boundary on both sides: 256 is too big, and -1 is negative.

`map-into` fills an existing sequence with the results of calling a function on the elements of another, so here it stores the character code of each character in `"Friday"` in `*packet*`; you met `char-code` and `code-char` in Exercise 1.2.6.  `map`, with the result type `'string`, turns the codes back into characters.

Don't mistake this trick for a way to store text in binary.  It works here only because every character in `"Friday"` has a code below 256, and character codes themselves are implementation-dependent, though most implementations, SBCL included, use Unicode code points.  To turn real text into octets, you have to *encode* it with an external format, such as UTF-8, as Exercise 1.2.3 explained; Exercise 1.25.9 shows you how.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-12-matrix-multiplication/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-00-variables/">Next &raquo;</a><li>
</ul>
