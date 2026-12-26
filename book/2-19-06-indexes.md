<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Indexes as Primitives</li>
</ol>

## Exercise 2.19.6

# Indexes as Primitives


A Lisp built on conses can, in principle, get by without numbers.  McCarthy's original Lisp had atoms and conses, and the length of a list could be represented as another list, of that many elements, with "add one" as `cons` and "subtract one" as `cdr`.  Nobody programs that way, but nothing in the list structure needs numbers to work.

A vector Lisp can't do without them.  A vector's elements are reached by index, an integer, so integers, and the arithmetic to compute them, are part of the data structure itself: `car` is "the element at index 0", and `cdr` is "displaced at index 1".  Vel makes three index operations primitive: the length of a list, its element at an index, and a *slice*, the elements from one index up to another, displaced like a `cdr`, without copying.  With them, a Vel program can reach any element in one step, and walk a list by counting instead of by `cdr`.

Add to the end of `vel.lisp`:

```lisp
(defun vel-length (list)
  "Return the number of elements of LIST, a Vel list."
  (length list))

(defun vel-nth (index list)
  "Return the element of LIST at INDEX, counting from 0."
  (aref list index))

(defun vel-slice (list start &optional (end (length list)))
  "Return a Vel list of the elements of LIST from START up to, but not including, END, sharing them, without copying."
  (multiple-value-bind (base offset) (array-displacement list)
    (make-array (- end start) :displaced-to (or base list) :displaced-index-offset (+ start offset))))
```

### In the REPL

```lisp
(load "vel.lisp")

(defparameter *family* (vector 'lazarus 'ira 'hamadryad 'galahad 'ishtar 'lapis 'lorelei))

(vel-length *family*)

(vel-nth 4 *family*)

(vel-slice *family* 5)

(vel-slice *family* 1 3)

(array-displacement (vel-slice (vel-slice *family* 2) 3 5))

(defun nth-by-cdr (index list)
  "Return the element of LIST at INDEX, found by taking the CDR INDEX times."
  (if (zerop index)
      (vel-car list)
      (nth-by-cdr (1- index) (vel-cdr list))))

(nth-by-cdr 4 *family*)

(vel-nth 9 *family*)
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (defparameter *family* (vector 'lazarus 'ira 'hamadryad 'galahad 'ishtar 'lapis 'lorelei))
*FAMILY*

* (vel-length *family*)
7

* (vel-nth 4 *family*)
ISHTAR

* (vel-slice *family* 5)
#(LAPIS LORELEI)

* (vel-slice *family* 1 3)
#(IRA HAMADRYAD)

* (array-displacement (vel-slice (vel-slice *family* 2) 3 5))
#(LAZARUS IRA HAMADRYAD GALAHAD ISHTAR LAPIS LORELEI)
5

* (defun nth-by-cdr (index list)
    "Return the element of LIST at INDEX, found by taking the CDR INDEX times."
    (if (zerop index)
        (vel-car list)
        (nth-by-cdr (1- index) (vel-cdr list))))
NTH-BY-CDR

* (nth-by-cdr 4 *family*)
ISHTAR

* (vel-nth 9 *family*)
;; Error (TYPE-ERROR): Invalid index 9 for (SIMPLE-VECTOR 7), should be a non-negative integer below 7.
```

The slice of a slice is displaced to the original vector at offset 5, the sum of the two starts, for the same reason `vel-cdr` points every `cdr` at the original: one level of displacement, however many slices deep.  Finding the fifth element by taking the `cdr` four times works, as it would in any Lisp, but makes four displaced vectors to get there, where `vel-nth` takes one step.

Indexing past the end is an error, as it is for `aref`, signalled by Common Lisp, since Vel's primitives are Common Lisp's functions underneath; `vel-cdr` could now be written as `(vel-slice list 1)`, and in a larger Vel it would be.  `array-displacement` returns 0 as its offset for an array that isn't displaced, which is why `vel-slice` can add it without checking first.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-05-cons/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-07-environments/">Next &raquo;</a><li>
</ul>
