<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Sets as Bits</li>
</ol>

## Exercise 2.6.10

# Sets as Bits


When the possible members of a set are a small, fixed collection, each one can be a bit, and the whole set an integer: bit 0 for the first member, bit 1 for the second, and so on.  Then union is `logior`, intersection is `logand`, difference is `logandc2`, membership is `logbitp`, and the size of the set is `logcount`, all from Chapter 1.25, and each is a single machine instruction or close to it.  Bit vectors, with `bit-ior`, `bit-and` and `bit-andc2`, are the same idea for sets too large for one integer.

Here's the watch rota on the ship that takes Lummox home, with one bit for each member of the crew.

### In the REPL

```lisp
(defparameter *crew* #("John Thomas" "Betty" "Lummox" "Ftaeml" "Greenberg")
  "The crew, in bit order.")

(defun crew-set (&rest names)
  "Return the set of NAMES as an integer, one bit for each member of *CREW*."
  (reduce #'logior
          (mapcar (lambda (name) (ash 1 (position name *crew* :test #'string=))) names)
          :initial-value 0))

(defun crew-names (set)
  "Return the names of the members of SET."
  (loop for i from 0 below (length *crew*)
        when (logbitp i set)
          collect (aref *crew* i)))

(defparameter *morning* (crew-set "John Thomas" "Lummox"))

(defparameter *evening* (crew-set "Lummox" "Ftaeml" "Greenberg"))

(list *morning* *evening*)

(crew-names (logior *morning* *evening*))

(crew-names (logand *morning* *evening*))

(crew-names (logandc2 *evening* *morning*))

(list (logcount *evening*) (logbitp 0 *morning*) (logbitp 0 *evening*))

(bit-ior #*10100 #*00111)
```

### What You Should See

```lisp
* (defparameter *crew* #("John Thomas" "Betty" "Lummox" "Ftaeml" "Greenberg")
    "The crew, in bit order.")
*CREW*

* (defun crew-set (&rest names)
    "Return the set of NAMES as an integer, one bit for each member of *CREW*."
    (reduce #'logior
            (mapcar (lambda (name) (ash 1 (position name *crew* :test #'string=))) names)
            :initial-value 0))
CREW-SET

* (defun crew-names (set)
    "Return the names of the members of SET."
    (loop for i from 0 below (length *crew*)
          when (logbitp i set)
            collect (aref *crew* i)))
CREW-NAMES

* (defparameter *morning* (crew-set "John Thomas" "Lummox"))
*MORNING*

* (defparameter *evening* (crew-set "Lummox" "Ftaeml" "Greenberg"))
*EVENING*

* (list *morning* *evening*)
(5 28)

* (crew-names (logior *morning* *evening*))
("John Thomas" "Lummox" "Ftaeml" "Greenberg")

* (crew-names (logand *morning* *evening*))
("Lummox")

* (crew-names (logandc2 *evening* *morning*))
("Ftaeml" "Greenberg")

* (list (logcount *evening*) (logbitp 0 *morning*) (logbitp 0 *evening*))
(3 T NIL)

* (bit-ior #*10100 #*00111)
#*10111
```

The morning watch is bits 0 and 2, which is the integer 5, and the evening watch is bits 2, 3 and 4, which is 28.  `logior` makes the union, everyone on either watch; `logand` the intersection, Lummox, the only one on both; and `logandc2` the difference, the evening watch without the morning's.  `logcount` counts the evening watch's members, and `logbitp` asks whether John Thomas, bit 0, is on each.

The bit vector at the end is the same union, written as two bit vectors with the first member on the left, which makes the order easier to read than the bits of an integer, whose first member is on the right.

These sets are values: integers are immutable, so every operation makes a new set, and the pure frame from Chapter 2.4 comes for free.  They're also as compact as a set can be, which is why compilers, databases and chess programs use them for sets of a few dozen members.  The price is that the members have to be numbered in advance, and the numbering, `*crew*` here, has to be kept with them.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-09-sets-lists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-11-function-types/">Next &raquo;</a><li>
</ul>
