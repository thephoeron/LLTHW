<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Vector Lisps</li>
</ol>

## Exercise 2.18.1

# Vector Lisps


Lisp's code is made of lists, and a Lisp program can take its own code apart with `car` and `cdr`, build new code with `cons` and `list`, and hand it to `eval`.  That's the property that matters: code is data, in a structure the language's own functions work on.  The structure doesn't have to be a chain of conses.  A *vector*, a block of elements in consecutive places, numbered from zero, can hold the parts of `(f x y)` just as well: the operator at index 0, the arguments after it.

Common Lisp already has vectors, written `#(...)`, and can take a vector form apart as easily as a list.  What it can't do is run one: in Common Lisp, a vector is a self-evaluating object, so evaluating `#(+ 1 2)` returns the vector unchanged.  A vector Lisp is a language where that form would add one and two.  This exercise only looks at the difference; the rest of the chapter builds such a language.

### In the REPL

```lisp
(defparameter *as-list* '(+ 1 (* 2 3)))

(defparameter *as-vector* #(+ 1 #(* 2 3)))

(list (first *as-list*) (second *as-list*) (third *as-list*))

(list (aref *as-vector* 0) (aref *as-vector* 1) (aref *as-vector* 2))

(eval *as-list*)

(eval *as-vector*)

(defun count-symbols (form)
  "Return how many symbols there are in FORM, a tree of lists or vectors."
  (cond ((symbolp form) 1)
        ((and (vectorp form) (not (stringp form))) (reduce #'+ form :key #'count-symbols))
        ((consp form) (reduce #'+ form :key #'count-symbols))
        (t 0)))

(list (count-symbols *as-list*) (count-symbols *as-vector*))
```

### What You Should See

```lisp
* (defparameter *as-list* '(+ 1 (* 2 3)))
*AS-LIST*

* (defparameter *as-vector* #(+ 1 #(* 2 3)))
*AS-VECTOR*

* (list (first *as-list*) (second *as-list*) (third *as-list*))
(+ 1 (* 2 3))

* (list (aref *as-vector* 0) (aref *as-vector* 1) (aref *as-vector* 2))
(+ 1 #(* 2 3))

* (eval *as-list*)
7

* (eval *as-vector*)
#(+ 1 #(* 2 3))

* (defun count-symbols (form)
    "Return how many symbols there are in FORM, a tree of lists or vectors."
    (cond ((symbolp form) 1)
          ((and (vectorp form) (not (stringp form))) (reduce #'+ form :key #'count-symbols))
          ((consp form) (reduce #'+ form :key #'count-symbols))
          (t 0)))
COUNT-SYMBOLS

* (list (count-symbols *as-list*) (count-symbols *as-vector*))
(2 2)
```

The two forms hold the same structure, and taking them apart gives the same parts, with `first`, `second` and `third` for the list and `aref` for the vector.  `eval` runs the list, and returns the vector as it is.  `count-symbols` walks either, since both are trees: a function that works on code doesn't care which kind of sequence holds it, so long as it can get at the parts.

The choice still matters, because conses and vectors have different costs.  Getting the tenth element of a list follows ten pointers; getting the tenth element of a vector is one step.  Taking the rest of a list after its first element is free, the `cdr`; taking the rest of a vector needs a new vector.  Adding an element to the front of a list is one new cons; adding one to the front of a vector means making a bigger vector.  How a vector Lisp handles those three operations decides what it's like to program in.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-00-vector-lisps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-02-reading/">Next &raquo;</a><li>
</ul>
