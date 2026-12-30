<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Compound Type Specifiers</li>
</ol>

## Exercise 2.6.2

# Compound Type Specifiers


A type specifier can be a list, whose first element says how to build a type out of the rest.  Numbers take ranges: `(integer 0 100)` is the integers from 0 to 100, `(float 0.0 1.0)` the floats between them, and a bound in a list, like `(integer (0) *)`, is exclusive, while `*` means unbounded.  `(mod 256)` is the integers from 0 below 256, and `(unsigned-byte 8)` and `(signed-byte 8)` are the integers that fit in eight bits, as in Chapter 1.25.

Three operators combine types as sets: `(and a b)` is the objects in both, `(or a b)` in either, and `(not a)` in everything but `a`.  `(member x y z)` is the set of exactly those objects, compared with `eql`, and `(eql x)` is the set of one.

### In the REPL

```lisp
(defparameter *readings* '(98 103 -4 0.5 :offline 255 256 "n/a")
  "Some readings from the ship's sensors.")

(mapcar (lambda (reading) (typep reading '(integer 0 100))) *readings*)

(mapcar (lambda (reading) (typep reading '(unsigned-byte 8))) *readings*)

(mapcar (lambda (reading) (typep reading '(or (real 0 *) (member :offline)))) *readings*)

(mapcar (lambda (reading) (typep reading '(and integer (not (eql 0))))) *readings*)

(remove-if-not (lambda (reading) (typep reading '(float 0.0 1.0))) *readings*)

(typep 100 '(integer 0 (100)))

(typep 5 '(mod 5))
```

### What You Should See

```lisp
* (defparameter *readings* '(98 103 -4 0.5 :offline 255 256 "n/a")
    "Some readings from the ship's sensors.")
*READINGS*

* (mapcar (lambda (reading) (typep reading '(integer 0 100))) *readings*)
(T NIL NIL NIL NIL NIL NIL NIL)

* (mapcar (lambda (reading) (typep reading '(unsigned-byte 8))) *readings*)
(T T NIL NIL NIL T NIL NIL)

* (mapcar (lambda (reading) (typep reading '(or (real 0 *) (member :offline)))) *readings*)
(T T NIL T T T T NIL)

* (mapcar (lambda (reading) (typep reading '(and integer (not (eql 0))))) *readings*)
(T T T NIL NIL T T NIL)

* (remove-if-not (lambda (reading) (typep reading '(float 0.0 1.0))) *readings*)
(0.5)

* (typep 100 '(integer 0 (100)))
NIL

* (typep 5 '(mod 5))
NIL
```

Each `mapcar` sorts the same readings by a different type.  98 is in range and 103 isn't; 255 fits in a byte, and 256 doesn't; the third type takes every non-negative real number or the keyword `:offline`, which is a type for "a reading, or a sign that the sensor is off"; and the fourth takes every integer except zero.

The last two show the edges.  `(integer 0 (100))` excludes 100, because the upper bound is in a list, and `(mod 5)` means 0 to 4, so 5 isn't in it.

Compound type specifiers say in one expression what would otherwise take a predicate function with several tests, and because they're data, the compiler, `check-type` and `subtypep` can all read them.  The next exercise covers the one specifier that can say anything at all, at the price of saying it in code instead.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-01-types-classes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-03-satisfies/">Next &raquo;</a><li>
</ul>
