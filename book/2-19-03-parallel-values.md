<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Parallel Values</li>
</ol>

## Exercise 2.19.3

# Parallel Values


Three operations make pvars.  `!!` makes a pvar with the same value in every processor, which is how *Lisp writes a constant: `(!! 3)` is a three in every processor.  `self-address!!` gives each processor its own address, a number from zero up, which is the one thing that differs between otherwise identical processors, and the starting point for every computation that treats processors differently.  And `map!!` applies a function in every processor at once, to that processor's values of its pvar arguments, giving a pvar of the results.  The `!!` at the end of a name is *Lisp's convention for "returns a pvar", pronounced "bang-bang".

`map!!` accepts ordinary values among its arguments too, and treats each as a constant in every processor, as `!!` would make it.  It counts one step, however many processors there are: in the simulator, the work is done by a loop, but on a data-parallel machine, every processor would do its part at the same moment.  A processor that isn't active does nothing, and its value in the result is left as `nil`, which the next exercises put to use.

Add to the end of `para.lisp`:

```lisp
(defun pvar-p (object)
  "Return true if OBJECT is a pvar."
  (typep object 'pvar))

(defun !! (value)
  "Return a pvar with VALUE in every processor."
  (make-pvar value))

(defun self-address!! ()
  "Return a pvar holding each processor's own address."
  (incf *steps*)
  (let ((pvar (make-pvar)))
    (dotimes (i *processors* pvar)
      (setf (svref (pvar-values pvar) i) i))))

(defun map!! (function &rest arguments)
  "Return a pvar of FUNCTION applied, in every active processor, to that processor's values of
ARGUMENTS, which are pvars or constants; inactive processors get NIL."
  (incf *steps*)
  (let ((vectors (mapcar (lambda (argument)
                           (pvar-values (if (pvar-p argument) argument (!! argument))))
                         arguments))
        (result (make-pvar)))
    (dotimes (i *processors* result)
      (when (active-p i)
        (setf (svref (pvar-values result) i)
              (apply function (mapcar (lambda (vector) (svref vector i)) vectors)))))))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(ppp (!! 3))

(ppp (self-address!!))

(ppp (map!! #'* (self-address!!) (self-address!!)))

(ppp (map!! #'+ (self-address!!) 100))

(ppp (map!! (lambda (x) (if (evenp x) 'even 'odd)) (self-address!!)))

*steps*
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (ppp (!! 3))
3 3 3 3 3 3 3 3 3 3 3 3 3 3 3 3

* (ppp (self-address!!))
0 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15

* (ppp (map!! #'* (self-address!!) (self-address!!)))
0 1 4 9 16 25 36 49 64 81 100 121 144 169 196 225

* (ppp (map!! #'+ (self-address!!) 100))
100 101 102 103 104 105 106 107 108 109 110 111 112 113 114 115

* (ppp (map!! (lambda (x) (if (evenp x) 'even 'odd)) (self-address!!)))
EVEN ODD EVEN ODD EVEN ODD EVEN ODD EVEN ODD EVEN ODD EVEN ODD EVEN ODD

* *steps*
8
```

Each processor squared its own address, added a hundred to it, or decided whether it was even, and each of those was one step for the machine, for all sixteen processors at once.  The step count is 8: each `self-address!!` is a step, and each `map!!` another; `!!` costs nothing here, since a constant can be broadcast to every processor as it's used.

`map!!` turns any Common Lisp function into a parallel one, which is the whole of data parallelism in one function.  It's also the part of *Lisp that this simulator generalizes most: *Lisp provided parallel versions of specific functions, with names ending in `!!`, and compiled them to the Connection Machine's instructions, while here any function will do, because the simulator just calls it, once for each processor.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-02-machine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-04-elementwise/">Next &raquo;</a><li>
</ul>
