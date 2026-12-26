<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Specialized Arrays</li>
</ol>

## Exercise 2.6.8

# Specialized Arrays


Exercise 1.7.3 introduced arrays with an `:element-type`.  When the implementation has a compact way to store that type, the array is *specialized*: its elements are stored as raw numbers or characters, not as pointers to objects, which saves memory and lets compiled code use them directly.  Which element types get specialized storage is up to the implementation; asking for any other type gives you the nearest one it has, and `upgraded-array-element-type` tells you which.

### In the REPL

```lisp
(deftype percentage ()
  "A whole number from 0 to 100."
  '(integer 0 100))

(mapcar #'upgraded-array-element-type
        '(bit (unsigned-byte 4) (unsigned-byte 8) (integer 0 1000)
          double-float character string))

(upgraded-array-element-type 'percentage)

(defparameter *fuel* (make-array 4 :element-type 'double-float :initial-element 0d0))

(array-element-type *fuel*)

(typep *fuel* '(simple-array double-float (*)))

(setf (aref *fuel* 0) 12.5d0)

(setf (aref *fuel* 1) 7)

(defparameter *gauges* (make-array 3 :element-type 'percentage :initial-element 50))

(list (array-element-type *gauges*) (setf (aref *gauges* 0) 200))
```

### What You Should See

```lisp
* (deftype percentage ()
    "A whole number from 0 to 100."
    '(integer 0 100))
PERCENTAGE

* (mapcar #'upgraded-array-element-type
          '(bit (unsigned-byte 4) (unsigned-byte 8) (integer 0 1000)
            double-float character string))
(BIT (UNSIGNED-BYTE 4) (UNSIGNED-BYTE 8) (UNSIGNED-BYTE 15) DOUBLE-FLOAT
     CHARACTER T)

* (upgraded-array-element-type 'percentage)
(UNSIGNED-BYTE 7)

* (defparameter *fuel* (make-array 4 :element-type 'double-float :initial-element 0d0))
*FUEL*

* (array-element-type *fuel*)
DOUBLE-FLOAT

* (typep *fuel* '(simple-array double-float (*)))
T

* (setf (aref *fuel* 0) 12.5d0)
12.5d0

* (setf (aref *fuel* 1) 7)
;; Error (TYPE-ERROR): The value 7 is not of type DOUBLE-FLOAT

* (defparameter *gauges* (make-array 3 :element-type 'percentage :initial-element 50))
*GAUGES*

* (list (array-element-type *gauges*) (setf (aref *gauges* 0) 200))
;; Error (TYPE-ERROR): The value 200 is not of type (UNSIGNED-BYTE 7)
```

SBCL keeps bits, unsigned integers of several sizes, double floats and characters in specialized arrays, and rounds `(integer 0 1000)` up to `(unsigned-byte 15)`, the smallest of its sizes that holds 1000; `string` isn't a type it can store compactly, so it upgrades to `t`, an ordinary array of pointers.  `percentage` upgrades to `(unsigned-byte 7)`, the smallest type SBCL has that holds 0 to 100.

`*fuel*` is a `(simple-array double-float (*))`: one dimension, no fill pointer, not adjustable, and every element a double float, which is the type numerical code declares so that the compiler can work on the raw numbers.  Storing an integer in it is an error, because 7 isn't a double float, and the array can't hold anything else.

`*gauges*` asked for percentages, and got the upgraded type, `(unsigned-byte 7)`, so storing 200 fails, but the error names the upgraded type, not `percentage`.  Storing 120 would succeed, though it's no percentage, because the array checks against what it can store, not against the type you asked for.  That's why the element type of an array is a statement about storage, not a check on its contents; to keep the contents in range, check them with `check-type` before you store them.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-07-declaring/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-09-sets-lists/">Next &raquo;</a><li>
</ul>
