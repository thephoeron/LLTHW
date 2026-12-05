<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">More Arrays: Element-Types</li>
</ol>

## Exercise 1.7.3

# More Arrays: Element-Types

Every array has an *element-type*: the type of object it can hold.  An ordinary array has the element-type `t`, so it can hold anything.  Pass `:element-type` to `make-array` and you get a *specialized array*, which can hold only objects of that type---and in exchange, the implementation can store them more compactly and work with them faster.  Strings are specialized vectors whose element-type is `character`, and vectors of bits, printed with the `#*` syntax, are called *bit-vectors*.

### In the REPL

```lisp
(array-element-type (make-array 3))

(array-element-type (make-array 3 :element-type 'character :initial-element #\F))

(make-array 6 :element-type 'character :initial-contents "Friday")

(make-array 8 :element-type 'bit :initial-element 0)

(array-element-type "Friday")

(upgraded-array-element-type '(integer 0 200))

(upgraded-array-element-type 'symbol)

(make-array 2 :element-type 'character :initial-contents '(#\O 75))
```

### What You Should See

```lisp
* (array-element-type (make-array 3))
T

* (array-element-type (make-array 3 :element-type 'character :initial-element #\F))
CHARACTER

* (make-array 6 :element-type 'character :initial-contents "Friday")
"Friday"

* (make-array 8 :element-type 'bit :initial-element 0)
#*00000000

* (array-element-type "Friday")
CHARACTER

* (upgraded-array-element-type '(integer 0 200))
(UNSIGNED-BYTE 8)

* (upgraded-array-element-type 'symbol)
T

* (make-array 2 :element-type 'character :initial-contents '(#\O 75))
;; Error (TYPE-ERROR): The value 75 is not of type CHARACTER
```

A plain `make-array` gives an array of element-type `t`.  Asking for `character` gives you a string---look at how the printer shows it---and asking for `bit` gives you a bit-vector, printed as a row of zeros and ones after `#*`.

An implementation doesn't have to provide a specialized array for every type you ask for.  It *upgrades* the element-type you request to the nearest one it does provide, and `upgraded-array-element-type` tells you which one that is.  In SBCL, integers from 0 to 200 are stored as `(unsigned-byte 8)`, one octet per element, while symbols get no special storage, so they go in an array of element-type `t`.  Your implementation may upgrade differently; the Standard only requires specialized vectors for characters and for bits.

Specialization is where the memory savings promised in this chapter's introduction come from.  In SBCL on a 64-bit machine, a thousand small integers take 16,000 bytes as a list and about 8,000 as an ordinary vector, but only about 1,000 as an `(unsigned-byte 8)` vector, and a thousand bits take 144 bytes as a bit-vector.

The last form tries to put the integer `75` in a string, which can hold only characters.  SBCL signals an error, though the Standard doesn't promise one here.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-02-make-array/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-04-dimensions/">Next &raquo;</a><li>
</ul>
