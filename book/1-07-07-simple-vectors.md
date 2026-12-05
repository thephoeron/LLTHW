<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Simple Vectors</li>
</ol>

## Exercise 1.7.7

# Simple Vectors

An array that has no fill-pointer, isn't displaced---you'll meet displaced arrays in the next exercise---and wasn't made adjustable on request is a *simple array*.  A simple array of rank 1 with the element-type `t` is a *simple vector*, and it has an accessor of its own, `svref`.  Because a simple vector has no fill-pointer to check and no other array to look through, an implementation can make `svref` very fast; how fast depends on the implementation and on how you compile your code.

### In the REPL

```lisp
(defparameter *couriers* (vector "Friday" "Ian" "Janet"))

(simple-vector-p *couriers*)

(svref *couriers* 0)

(setf (svref *couriers* 0) "Marjorie Baldwin")

*couriers*

(simple-vector-p (make-array 3 :fill-pointer 3))

(simple-vector-p (make-array 3 :adjustable t))

(simple-vector-p "Friday")

(typep "Friday" 'simple-array)

(svref "Friday" 0)

(svref (make-array 3 :fill-pointer 3 :initial-element 0) 0)
```

### What You Should See

```lisp
* (defparameter *couriers* (vector "Friday" "Ian" "Janet"))
*COURIERS*

* (simple-vector-p *couriers*)
T

* (svref *couriers* 0)
"Friday"

* (setf (svref *couriers* 0) "Marjorie Baldwin")
"Marjorie Baldwin"

* *couriers*
#("Marjorie Baldwin" "Ian" "Janet")

* (simple-vector-p (make-array 3 :fill-pointer 3))
NIL

* (simple-vector-p (make-array 3 :adjustable t))
NIL

* (simple-vector-p "Friday")
NIL

* (typep "Friday" 'simple-array)
T

* (svref "Friday" 0)
;; Error (TYPE-ERROR): The value "Friday" is not of type SIMPLE-VECTOR

* (svref (make-array 3 :fill-pointer 3 :initial-element 0) 0)
;; Error (TYPE-ERROR): The value #(0 0 0) is not of type SIMPLE-VECTOR
```

`vector` always returns a simple vector, so `svref` works on `*couriers*`, and `setf` on an `svref` form changes an element just as it does with `aref`.

The vectors made with a fill-pointer or with `:adjustable t` are not simple vectors in SBCL.  Strictly speaking, the Standard only promises one direction: an array with none of those features is simple, while one that has them may or may not be, depending on the implementation.  In practice, you should treat such vectors as not simple everywhere.  A string isn't a simple vector either.  It is a simple array, but its element-type is `character`, not `t`, and the name *simple vector* is reserved for general vectors that can hold anything.

`svref` is identical to `aref` except that it requires a simple vector, so the last two forms are mistakes.  The Standard doesn't say what happens then; SBCL checks and signals an error, but code compiled for maximum speed may skip the check.  So use `svref` only when you know you're holding a simple vector, and `aref`, which is always correct, everywhere else.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-06-adjustable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-08-displaced/">Next &raquo;</a><li>
</ul>
