<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">SUBTYPEP</li>
</ol>

## Exercise 2.6.5

# SUBTYPEP


`subtypep` asks whether one type is a subtype of another: whether every object of the first type belongs to the second.  It returns two values.  The first is the answer; the second says whether `subtypep` is sure of it.  When the second value is `NIL`, the first means nothing, and the honest reading is "I don't know".

For types made from classes, ranges and `and`, `or`, `not` and `member`, `subtypep` can usually work the answer out.  For `satisfies`, it can't, because it can't see inside a predicate.

### In the REPL

```lisp
(deftype percentage ()
  "A whole number from 0 to 100."
  '(integer 0 100))

(subtypep 'percentage 'integer)

(subtypep 'percentage '(unsigned-byte 8))

(subtypep 'integer 'percentage)

(subtypep '(member 1 2 3) 'percentage)

(subtypep '(or (integer 0 9) (integer 10 20)) '(integer 0 20))

(defun small-p (object)
  "Return true if OBJECT is an integer below 10."
  (and (integerp object) (< object 10)))

(subtypep '(satisfies small-p) 'integer)

(subtypep '(and integer (satisfies small-p)) 'integer)

(subtypep 'fixnum 'integer)

(subtypep 'string 'vector)
```

### What You Should See

```lisp
* (deftype percentage ()
    "A whole number from 0 to 100."
    '(integer 0 100))
PERCENTAGE

* (subtypep 'percentage 'integer)
T
T

* (subtypep 'percentage '(unsigned-byte 8))
T
T

* (subtypep 'integer 'percentage)
NIL
T

* (subtypep '(member 1 2 3) 'percentage)
T
T

* (subtypep '(or (integer 0 9) (integer 10 20)) '(integer 0 20))
T
T

* (defun small-p (object)
    "Return true if OBJECT is an integer below 10."
    (and (integerp object) (< object 10)))
SMALL-P

* (subtypep '(satisfies small-p) 'integer)
NIL
NIL

* (subtypep '(and integer (satisfies small-p)) 'integer)
T
T

* (subtypep 'fixnum 'integer)
T
T

* (subtypep 'string 'vector)
T
T
```

A percentage is an integer, and it fits in a byte, since 100 is below 256, so the first two answers are `T T`: yes, and sure.  An integer isn't a percentage, and `subtypep` is sure of that too.  The set `(member 1 2 3)` lies inside the range, and so does the union of the two ranges.

`(satisfies small-p)` gives `NIL NIL`: not "no", but "I can't tell", because every object passed to `small-p` that it accepts is an integer, but `subtypep` has no way to know that.  Combining it with `integer` in an `and` gives `T T`, because the `and` type is plainly inside `integer`, whatever the predicate does.  The last two answers come from the class hierarchy: a fixnum is an integer, and a string is a vector of characters.

Code that relies on `subtypep` has to take its second value seriously, and treat "not sure" as a third answer, not as "no".  The compiler does exactly that: when it can't prove a type, it keeps the check in, which is what the next two exercises are about.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-04-deftype/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-06-checking/">Next &raquo;</a><li>
</ul>
