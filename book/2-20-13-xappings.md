<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Xappings</li>
</ol>

## Exercise 2.20.13

# Xappings


Connection Machine Lisp, described by Guy Steele and Danny Hillis in 1986, was the more ambitious design that *Lisp stood in for.  Its central data structure is the *xapping*, pronounced "zapping": a set of pairs, each of an *index* and a *value*, written in braces with arrows, `{boss→70 friday→30 janet→23}`.  It's like a hash table, but meant to be spread across the machine, one pair to a processor, and operated on all at once.  An xapping whose indices are 0, 1, 2 and so on is an array, written more simply in square brackets, `[a b c]`, so xappings generalize both arrays and tables.

This exercise gives xappings a class, a constructor, a printer in the paper's notation, with `->` for the arrow, and an accessor.  The pairs live in a hash table with an `equal` test, so indices can be symbols, numbers or lists, and the printer shows them sorted by their printed form, so that an xapping prints the same way every time.

Create `xapping.lisp`:

```lisp
;;;; xapping.lisp --- the xappings of Connection Machine Lisp

(defclass xapping ()
  ((table :initform (make-hash-table :test 'equal) :reader xapping-table
          :documentation "A hash table from each of the xapping's indices to its value."))
  (:documentation "A xapping, from Connection Machine Lisp: a set of pairs of an index and a value."))

(defun xapping (&rest indices-and-values)
  "Return a xapping of INDICES-AND-VALUES, given in pairs."
  (let ((xapping (make-instance 'xapping)))
    (loop for (index value) on indices-and-values by #'cddr
          do (setf (gethash index (xapping-table xapping)) value))
    xapping))

(defun xvector (&rest values)
  "Return a xapping of VALUES with the indices 0, 1, 2 and so on: Connection Machine Lisp's arrays."
  (apply #'xapping (loop for value in values for index from 0 collect index collect value)))

(defun xref (xapping index &optional default)
  "Return the value at INDEX in XAPPING, or DEFAULT if it has none."
  (gethash index (xapping-table xapping) default))

(defun xapping-pairs (xapping)
  "Return a list of XAPPING's pairs, as conses of index and value, sorted by the indices' printed forms."
  (sort (loop for index being the hash-keys of (xapping-table xapping) using (hash-value value)
              collect (cons index value))
        (lambda (a b)
          (if (and (realp a) (realp b)) (< a b) (string< (prin1-to-string a) (prin1-to-string b))))
        :key #'car))

(defmethod print-object ((xapping xapping) stream)
  (format stream "{~{~A~^ ~}}"
          (mapcar (lambda (pair) (format nil "~S->~S" (car pair) (cdr pair))) (xapping-pairs xapping))))
```

### In the REPL

```lisp
(load "xapping.lisp")

(defparameter *ages* (xapping 'friday 30 'janet 23 'boss 70 'georges 35))

*ages*

(xref *ages* 'boss)

(xref *ages* 'ian :unknown)

(xvector 'ice 'wheat 'steel)

(xapping '(0 0) 'black '(0 1) 'white '(1 0) 'white)

(xref (xvector 'ice 'wheat 'steel) 1)
```

### What You Should See

```lisp
* (load "xapping.lisp")
T

* (defparameter *ages* (xapping 'friday 30 'janet 23 'boss 70 'georges 35))
*AGES*

* *ages*
{BOSS->70 FRIDAY->30 GEORGES->35 JANET->23}

* (xref *ages* 'boss)
70
T

* (xref *ages* 'ian :unknown)
:UNKNOWN
NIL

* (xvector 'ice 'wheat 'steel)
{0->ICE 1->WHEAT 2->STEEL}

* (xapping '(0 0) 'black '(0 1) 'white '(1 0) 'white)
{(0 0)->BLACK (0 1)->WHITE (1 0)->WHITE}

* (xref (xvector 'ice 'wheat 'steel) 1)
WHEAT
T
```

The xapping prints in index order, whatever order its pairs were given in, with arrows from index to value; asking for an index it doesn't have returns the default.  A vector is an xapping whose indices are integers, and lists make good indices too, as coordinates on a board, which is how a xapping can stand for an array of any number of dimensions, or a sparse one, with only some of its places filled.

On the Connection Machine, each pair would be in a processor of its own, and an operation on a xapping would happen in every pair at once.  Here it's a hash table, and operations loop over it, as the simulator loops over processors; what makes xappings data-parallel is the operations defined on them, which the next exercise adds.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-12-starlisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-14-alpha-beta/">Next &raquo;</a><li>
</ul>
