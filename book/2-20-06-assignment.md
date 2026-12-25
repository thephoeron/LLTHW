<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Assignment</li>
</ol>

## Exercise 2.20.6

# Assignment


Every operation so far has made a new pvar.  `*set` changes one: it copies a source pvar's values into a destination pvar, in the active processors only, and leaves the inactive processors' values as they were.  With `*when`, it's how a data-parallel program updates part of its data: switch off the processors that shouldn't change, and assign.  *Lisp's `*defvar` defines a global pvar, as `defvar` defines a global variable; here, `defparameter` and `make-pvar` do the same job without a definer of their own.

`*set` counts one step, like any parallel operation, and returns `nil`, as *Lisp's does, since its point is the change it makes.

Add to the end of `para.lisp`:

```lisp
(defun *set (destination source)
  "Copy the values of SOURCE, a pvar or constant, into the pvar DESTINATION, in the active processors only; return NIL."
  (incf *steps*)
  (let ((values (pvar-values (if (pvar-p source) source (!! source)))))
    (dotimes (i *processors*)
      (when (active-p i)
        (setf (svref (pvar-values destination) i) (svref values i)))))
  nil)
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *address* (self-address!!))

(defparameter *ration* (make-pvar 10))

(ppp *ration*)

(*when (<!! *address* 4)
  (*set *ration* 25))

(ppp *ration*)

(*when (evenp!! *address*)
  (*set *ration* (+!! *ration* 1)))

(ppp *ration*)

(*set *ration* (if!! (>!! *ration* 20) 20 *ration*))

(ppp *ration*)
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *address* (self-address!!))
*ADDRESS*

* (defparameter *ration* (make-pvar 10))
*RATION*

* (ppp *ration*)
10 10 10 10 10 10 10 10 10 10 10 10 10 10 10 10

* (*when (<!! *address* 4)
    (*set *ration* 25))
NIL

* (ppp *ration*)
25 25 25 25 10 10 10 10 10 10 10 10 10 10 10 10

* (*when (evenp!! *address*)
    (*set *ration* (+!! *ration* 1)))
NIL

* (ppp *ration*)
26 25 26 25 11 10 11 10 11 10 11 10 11 10 11 10

* (*set *ration* (if!! (>!! *ration* 20) 20 *ration*))
NIL

* (ppp *ration*)
20 20 20 20 11 10 11 10 11 10 11 10 11 10 11 10
```

The first four processors got a ration of 25, and the rest kept 10.  The even processors each added one to their own ration, so the even ones among the first four went to 26, and the even ones after to 11.  The last assignment capped every ration at 20, in every processor, by choosing elementwise with `if!!`, which is the other way to treat processors differently: compute the choice everywhere, instead of switching processors off.

Which way to choose is a matter of cost.  `*when` makes the inactive processors idle, so if most are off, most of the machine is wasted; `if!!` keeps them all busy, but computes both branches.  On the Connection Machine, as on a modern graphics processor, both choices waste something, and a program that branches a great deal runs at a fraction of the machine's speed.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-05-contexts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-07-reductions/">Next &raquo;</a><li>
</ul>
