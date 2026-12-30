<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">A Simulated Machine</li>
</ol>

## Exercise 2.20.2

# A Simulated Machine


A data-parallel machine has a fixed number of processors, and a *parallel variable*, or *pvar*, in *Lisp's terms, holds one value in each of them: a pvar on a machine of sixteen processors is sixteen values, one per processor, which the machine treats as one thing.  The simulator here, like Thinking Machines' STARSIM, runs on an ordinary computer, one processor at a time, and keeps a pvar as a simple vector with one element per simulated processor, which is what Chapter 2.19 showed vectors are good at: every processor's value is one index away.

The machine is *booted* with its shape: a list of dimensions, such as `(16)` for a row of sixteen processors, or `(8 4)` for a grid of eight by four.  Booting sets the number of processors and resets everything else, including a count of the machine's *steps*: one for each operation it does in parallel, however many processors take part, which is how the chapter measures what parallel programs cost.  *Lisp's printer for pvars is `ppp`, for "pretty print pvar", which prints the values in processor order, or as a grid.

Make a folder called `friday`, and start your Lisp there.

Create `para.lisp`:

```lisp
;;;; para.lisp --- a simulated data-parallel machine, in the style of *Lisp

(defvar *dimensions* '(16)
  "The shape of the machine's grid of processors, as a list of dimensions.")

(defvar *processors* 16
  "How many processors the machine has: the product of its dimensions.")

(defvar *context* (make-array 16 :element-type 'bit :initial-element 1)
  "A bit for each processor: 1 if it's active, and takes part in parallel operations, and 0 if not.")

(defvar *steps* 0
  "How many parallel steps the machine has taken since it was booted.")

(defclass pvar ()
  ((values :initarg :values :reader pvar-values
           :documentation "A simple vector of the pvar's value in each processor."))
  (:documentation "A parallel variable: one value in every processor of the machine."))

(defmethod print-object ((pvar pvar) stream)
  (print-unreadable-object (pvar stream :type t)
    (let ((values (coerce (pvar-values pvar) 'list)))
      (format stream "~{~S~^ ~}~:[~; ...~]" (subseq values 0 (min 8 (length values))) (> (length values) 8)))))

(defun boot (&rest dimensions)
  "Start the machine afresh with a grid of DIMENSIONS, every processor active and no steps taken; return the number of processors."
  (setf *dimensions* dimensions
        *processors* (reduce #'* dimensions)
        *context* (make-array *processors* :element-type 'bit :initial-element 1)
        *steps* 0)
  *processors*)

(defun make-pvar (&optional initial)
  "Return a new pvar with the value INITIAL in every processor."
  (make-instance 'pvar :values (make-array *processors* :initial-element initial)))

(defun active-p (processor)
  "Return true if PROCESSOR is active."
  (= 1 (sbit *context* processor)))

(defun ppp (pvar &key (end *processors*) (mode :line))
  "Print PVAR's values, up to processor END, in a line, or with MODE :GRID as rows of the grid's first
dimension; an inactive processor's value prints as a dash."
  (flet ((value (i) (if (active-p i) (svref (pvar-values pvar) i) '-)))
    (if (eq mode :grid)
        (let ((width (first *dimensions*)))
          (dotimes (row (floor *processors* width))
            (format t "~{~3@A~}~%" (loop for column below width collect (value (+ column (* row width)))))))
        (format t "~{~S~^ ~}~%" (loop for i below end collect (value i)))))
  (values))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *zeros* (make-pvar 0))

*zeros*

(ppp *zeros*)

(boot 8 4)

(ppp (make-pvar 'friday) :end 5)

(ppp (make-pvar 0) :mode :grid)

(list *processors* *dimensions* *steps*)
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *zeros* (make-pvar 0))
*ZEROS*

* *zeros*
#<PVAR 0 0 0 0 0 0 0 0 ...>

* (ppp *zeros*)
0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0

* (boot 8 4)
32

* (ppp (make-pvar 'friday) :end 5)
FRIDAY FRIDAY FRIDAY FRIDAY FRIDAY

* (ppp (make-pvar 0) :mode :grid)
  0  0  0  0  0  0  0  0
  0  0  0  0  0  0  0  0
  0  0  0  0  0  0  0  0
  0  0  0  0  0  0  0  0

* (list *processors* *dimensions* *steps*)
(32 (8 4) 0)
```

A pvar prints its first eight values, and `ppp` prints them all, or as many as asked for; on the eight-by-four machine there are 32 processors, printed as four rows of eight.  A pvar made before the machine is booted again has the wrong number of values for the new machine, which is why *Lisp programs make their pvars after `*cold-boot`, its name for booting, and why this one should too.

The grid is laid out row by row here: processor `(+ x (* y width))` is at column `x`, row `y`.  The real Connection Machine could be configured with grids of many shapes, which is why *Lisp let a program choose its dimensions when it booted; the processors were the same, and only the way their addresses mapped to grid positions changed.  Printing the grid uses `~3@A`, which pads each value to three columns, so the rows line up.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-01-data-parallel/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-03-parallel-values/">Next &raquo;</a><li>
</ul>
