<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">DEFTYPE</li>
</ol>

## Exercise 2.6.4

# DEFTYPE


`deftype` gives a type specifier a name.  It looks like `defmacro`, and works like one: its body returns a type specifier, and wherever the name appears as a type, it's expanded into that specifier.  A `deftype` can take parameters, so that one definition covers a family of types, and its optional parameters default to `*`, which in type specifiers means "unspecified".

A `deftype` makes a name for a type, not a class: there are no instances of it, only objects that belong to the type it expands into.

### In the REPL

```lisp
(deftype percentage ()
  "A whole number from 0 to 100."
  '(integer 0 100))

(deftype reading ()
  "A sensor reading, or a sign that the sensor is offline."
  '(or (real 0 *) (member :offline)))

(deftype vector-of (element-type &optional (length '*))
  "A vector whose elements are of ELEMENT-TYPE, with LENGTH of them."
  `(vector ,element-type ,length))

(list (typep 55 'percentage) (typep 120 'percentage) (typep :offline 'reading))

(typep (make-array 3 :element-type 'double-float :initial-element 0d0)
       '(vector-of double-float 3))

(typep (vector 1 2 3) '(vector-of t))

(typep (vector 1 2 3) '(vector-of t 4))

(defun fuel-percentage (fuel capacity)
  "Return FUEL as a percentage of CAPACITY."
  (let ((result (round (* 100 fuel) capacity)))
    (check-type result percentage)
    result))

(fuel-percentage 30 40)

(make-instance 'percentage)
```

### What You Should See

```lisp
* (deftype percentage ()
    "A whole number from 0 to 100."
    '(integer 0 100))
PERCENTAGE

* (deftype reading ()
    "A sensor reading, or a sign that the sensor is offline."
    '(or (real 0 *) (member :offline)))
READING

* (deftype vector-of (element-type &optional (length '*))
    "A vector whose elements are of ELEMENT-TYPE, with LENGTH of them."
    `(vector ,element-type ,length))
VECTOR-OF

* (list (typep 55 'percentage) (typep 120 'percentage) (typep :offline 'reading))
(T NIL T)

* (typep (make-array 3 :element-type 'double-float :initial-element 0d0)
         '(vector-of double-float 3))
T

* (typep (vector 1 2 3) '(vector-of t))
T

* (typep (vector 1 2 3) '(vector-of t 4))
NIL

* (defun fuel-percentage (fuel capacity)
    "Return FUEL as a percentage of CAPACITY."
    (let ((result (round (* 100 fuel) capacity)))
      (check-type result percentage)
      result))
FUEL-PERCENTAGE

* (fuel-percentage 30 40)
75

* (make-instance 'percentage)
;; Error (CELL-ERROR): There is no class named COMMON-LISP-USER::PERCENTAGE.
```

`percentage` and `reading` name the types from the last two exercises, so that code can say what it means: a percentage, a reading.  `vector-of` takes parameters, an element type and an optional length, and builds a `vector` type specifier from them, so `(vector-of double-float 3)` is a vector of three double floats, and `(vector-of t)` any vector of any length.

`fuel-percentage` uses the new name in `check-type`, which expands it like any other type.  `make-instance` fails, because `percentage` is a type, not a class; there's nothing to make an instance of.

`deftype` is the right tool for naming a combination of existing types, which is what the style guide in Exercise 1.1.7 allows it for.  To define a new kind of object, with slots and an identity, you need `defstruct` or `defclass`, and to define a type that's a fixed set of variants, you'll build `define-data` later in this chapter, on top of `defclass`.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-03-satisfies/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-05-subtypep/">Next &raquo;</a><li>
</ul>
