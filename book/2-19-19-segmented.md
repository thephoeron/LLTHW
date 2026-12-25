<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Segmented Scans</li>
</ol>

## Extra Credit Exercise 2.19.19

# Segmented Scans


A *segmented scan* does many scans at once, one in each *segment* of the processors, where a segment starts at every processor marked by a pvar of flags and runs up to the next mark.  A segmented sum of ones over segments of four numbers the processors 1, 2, 3, 4 within each segment, as *Lisp's guide shows, and a segmented sum of values gives each group its own running total.  Segmented scans let a data-parallel machine work on many lists of different lengths at once, laid end to end across the processors, which is how the Connection Machine handled irregular data: graphs, sparse matrices, and groups of records.

The same doubling algorithm works, with one change: a processor only combines the value from `distance` places back if no segment starts between that processor and itself.  Carrying a flag along with each value, "a segment started somewhere in here", makes that a test of one bit per round, so a segmented scan takes the same logarithmic number of steps as a plain one.

Replace `scan!!` in `para.lisp` with:

```lisp
(defun scan!! (pvar name &key (include-self t) segment-pvar)
  "Return a pvar in which each processor holds the combination, by the elementwise operation NAME, of
PVAR's values in every processor up to and including itself, or, if INCLUDE-SELF is NIL, before it,
computed in logarithmic rounds of doubling distance; if SEGMENT-PVAR is given, a new scan starts at
every processor where it's true."
  (let ((function (elementwise-function name))
        (values (copy-seq (pvar-values pvar)))
        (starts (if segment-pvar
                    (map 'simple-vector (lambda (flag) (and flag t)) (pvar-values segment-pvar))
                    (make-array *processors* :initial-element nil))))
    (setf (svref starts 0) t)
    (loop for distance = 1 then (* 2 distance)
          while (< distance *processors*)
          do (incf *steps*)
             (let ((before (copy-seq values))
                   (before-starts (copy-seq starts)))
               (loop for i from distance below *processors*
                     unless (svref before-starts i)
                       do (setf (svref values i) (funcall function (svref before (- i distance)) (svref before i))
                                (svref starts i) (svref before-starts (- i distance))))))
    (unless include-self
      (let ((shifted (make-array *processors*))
            (identity (case name (+!! 0) (*!! 1) (t nil))))
        (dotimes (i *processors*)
          (setf (svref shifted i)
                (if (or (zerop i) (and segment-pvar (svref (pvar-values segment-pvar) i)))
                    identity
                    (svref values (1- i)))))
        (setf values shifted)))
    (make-instance 'pvar :values values)))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *segments* (zerop!! (mod!! (self-address!!) 4)))

(ppp *segments*)

(ppp (scan!! (!! 1) '+!! :segment-pvar *segments*))

(defparameter *crews* (=!! (self-address!!) (!! 0)))

(*set *crews* (or!! *crews* (=!! (self-address!!) 5) (=!! (self-address!!) 11)))

(ppp *crews*)

(defparameter *hours* (+!! 1 (mod!! (*!! (self-address!!) 3) 4)))

(ppp *hours*)

(ppp (scan!! *hours* '+!! :segment-pvar *crews*))

(ppp (scan!! *hours* '+!! :segment-pvar *crews* :include-self nil))

(let ((before *steps*))
  (scan!! *hours* '+!! :segment-pvar *crews*)
  (- *steps* before))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *segments* (zerop!! (mod!! (self-address!!) 4)))
*SEGMENTS*

* (ppp *segments*)
T NIL NIL NIL T NIL NIL NIL T NIL NIL NIL T NIL NIL NIL

* (ppp (scan!! (!! 1) '+!! :segment-pvar *segments*))
1 2 3 4 1 2 3 4 1 2 3 4 1 2 3 4

* (defparameter *crews* (=!! (self-address!!) (!! 0)))
*CREWS*

* (*set *crews* (or!! *crews* (=!! (self-address!!) 5) (=!! (self-address!!) 11)))
NIL

* (ppp *crews*)
T NIL NIL NIL NIL T NIL NIL NIL NIL NIL T NIL NIL NIL NIL

* (defparameter *hours* (+!! 1 (mod!! (*!! (self-address!!) 3) 4)))
*HOURS*

* (ppp *hours*)
1 4 3 2 1 4 3 2 1 4 3 2 1 4 3 2

* (ppp (scan!! *hours* '+!! :segment-pvar *crews*))
1 5 8 10 11 4 7 9 10 14 17 2 3 7 10 12

* (ppp (scan!! *hours* '+!! :segment-pvar *crews* :include-self nil))
0 1 5 8 10 0 4 7 9 10 14 0 2 3 7 10

* (let ((before *steps*))
    (scan!! *hours* '+!! :segment-pvar *crews*)
    (- *steps* before))
4
```

Segments of four restart the count at every fourth processor, exactly as in *Lisp's guide.  Three crews, starting at processors 0, 5 and 11, each get their own running total of hours, restarting at each crew's first processor, and the version without the processors' own values gives each member the hours worked before them in their own crew, starting from zero.  The segmented scan took four steps, like the plain one.

In the doubling loop, a processor stops combining once a segment start lies between it and the processor `distance` back: its own `starts` flag records whether the range it already covers began at a segment start, and once it has, nothing further back belongs to its segment.  The `:include-self nil` version shifts the inclusive result one place right, as before, but puts the identity at the start of every segment, not just at processor 0, so that no total leaks from one segment into the next.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-18-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-20-real/">Next &raquo;</a><li>
</ul>
