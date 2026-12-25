<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Neighbours</li>
</ol>

## Exercise 2.19.9

# Neighbours


Processors on a grid can talk to their neighbours cheaply, along the grid's lines, and *Lisp's `news!!`, for north, east, west and south, uses that: `(news!! pvar dx)` gives every processor the value of `pvar` in the processor `dx` places along the first dimension, and `(news!! pvar dx dy)` the one `dx` across and `dy` down on a grid of two dimensions.  The grid wraps around at its edges, so the processor past the last one is the first, which makes the grid a ring in one dimension, and a torus in two.

Shifting every value by one, everywhere at once, takes one step, however large the grid, since every processor sends to its neighbour at the same moment.  The simulator computes each processor's neighbour from its grid coordinates, with `mod` to wrap them.

Add to the end of `para.lisp`:

```lisp
(defun coordinates (address)
  "Return the grid coordinates of the processor at ADDRESS, as a list, first dimension first."
  (loop for size in *dimensions*
        collect (mod address size)
        do (setf address (floor address size))))

(defun address (coordinates)
  "Return the address of the processor at the grid COORDINATES, which wrap around the grid's edges."
  (loop for coordinate in coordinates
        for size in *dimensions*
        for scale = 1 then (* scale previous)
        for previous = size
        sum (* scale (mod coordinate size))))

(defun news!! (pvar &rest offsets)
  "Return a pvar in which each active processor holds PVAR's value in the processor OFFSETS away
along the grid's dimensions, wrapping around its edges."
  (incf *steps*)
  (let ((result (make-pvar)))
    (dotimes (i *processors* result)
      (when (active-p i)
        (let ((from (address (mapcar #'+ (coordinates i)
                                     (append offsets (make-list (- (length *dimensions*) (length offsets))
                                                                :initial-element 0))))))
          (setf (svref (pvar-values result) i) (svref (pvar-values pvar) from)))))))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 8)

(ppp (self-address!!))

(ppp (news!! (self-address!!) 1))

(ppp (news!! (self-address!!) -1))

(ppp (-!! (news!! (self-address!!) 1) (self-address!!)))

(boot 4 3)

(ppp (self-address!!) :mode :grid)

(list (coordinates 6) (address '(2 1)) (address '(5 -1)))

(ppp (news!! (self-address!!) 1 0) :mode :grid)

(ppp (news!! (self-address!!) 0 1) :mode :grid)
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 8)
8

* (ppp (self-address!!))
0 1 2 3 4 5 6 7

* (ppp (news!! (self-address!!) 1))
1 2 3 4 5 6 7 0

* (ppp (news!! (self-address!!) -1))
7 0 1 2 3 4 5 6

* (ppp (-!! (news!! (self-address!!) 1) (self-address!!)))
1 1 1 1 1 1 1 -7

* (boot 4 3)
12

* (ppp (self-address!!) :mode :grid)
  0  1  2  3
  4  5  6  7
  8  9 10 11

* (list (coordinates 6) (address '(2 1)) (address '(5 -1)))
((2 1) 6 9)

* (ppp (news!! (self-address!!) 1 0) :mode :grid)
  1  2  3  0
  5  6  7  4
  9 10 11  8

* (ppp (news!! (self-address!!) 0 1) :mode :grid)
  4  5  6  7
  8  9 10 11
  0  1  2  3
```

`(news!! pvar 1)` gave every processor its right-hand neighbour's address, and the last processor, 7, got the first's, 0, by wrapping.  Subtracting each processor's own address from its neighbour's gives 1 everywhere except at the wrap, where the difference is -7, which is how a program finds the edge of a ring, if it needs to.  On the four-by-three grid, processor 6 is at column 2, row 1, and the coordinates `(5 -1)` wrap to column 1, row 2, address 9.  Shifting by one column, then by one row, moves every value at once.

The step loop in `address` multiplies the scale by each dimension in turn: the first coordinate counts in ones, the second in widths of the first dimension, and so on, which is the row-by-row layout of Exercise 2.19.2.  The real Connection Machine's grid communication was its fast kind; the next exercise has the slow, general kind.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-08-scans/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-10-communication/">Next &raquo;</a><li>
</ul>
