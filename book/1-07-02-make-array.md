<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">MAKE-ARRAY and AREF</li>
</ol>

## Exercise 1.7.2

# MAKE-ARRAY and AREF

`vector` is handy when you already know the elements, but most of the time you'll build arrays with `make-array`.  Its one required argument is the size---for a vector, a single non-negative integer.  Keyword arguments fill it in: `:initial-element` puts the same object in every position, and `:initial-contents` takes a sequence of the elements you want, in order.  To read an element, call `aref` with the array and the element's index; to change one, use `setf` on the `aref` form, just as you used `setf` on the places in a list in Chapter 1.4.

### In the REPL

```lisp
(make-array 4)

(defparameter *davidsons* (make-array 4 :initial-element "unknown"))

*davidsons*

(defparameter *family* (make-array 4 :initial-contents '("Anita" "Brian" "Douglas" "Vickie")))

(aref *family* 2)

(setf (aref *family* 2) "Bertie")

*family*

(aref *family* 4)

(make-array 3 :initial-contents '("Anita" "Brian"))
```

### What You Should See

```lisp
* (make-array 4)
#(0 0 0 0)

* (defparameter *davidsons* (make-array 4 :initial-element "unknown"))
*DAVIDSONS*

* *davidsons*
#("unknown" "unknown" "unknown" "unknown")

* (defparameter *family* (make-array 4 :initial-contents '("Anita" "Brian" "Douglas" "Vickie")))
*FAMILY*

* (aref *family* 2)
"Douglas"

* (setf (aref *family* 2) "Bertie")
"Bertie"

* *family*
#("Anita" "Brian" "Bertie" "Vickie")

* (aref *family* 4)
;; Error (TYPE-ERROR): Invalid index 4 for (SIMPLE-VECTOR 4), should be a non-negative integer below 4.

* (make-array 3 :initial-contents '("Anita" "Brian"))
;; Error (SIMPLE-ERROR): There are 2 elements in the :INITIAL-CONTENTS, but the vector length is 3.
```

With no initial value at all, `make-array` gave back a vector of four zeros.  Don't count on that: the Standard says the consequences of reading an element you never initialized are undefined, so SBCL's zeros are only what it happens to put there.  Always give an initial value.

`*family*` holds four of the Davidsons.  Indices start at zero, so `(aref *family* 2)` is the third element, `"Douglas"`.  After the `setf`, the vector holds `"Bertie"` in his place---arrays are mutable, and `setf` changes the array itself rather than making a changed copy.

The last two forms break the rules.  Index 4 is out of bounds for a vector of four elements, and a vector of three can't be filled from a list of two.  The Standard requires valid indices and contents of the right shape, but it doesn't say what has to happen when you get them wrong.  SBCL signals an error at its default safety settings, as most implementations do, but the type and wording of the error vary.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-01-arrays-sequences/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-03-element-types/">Next &raquo;</a><li>
</ul>
