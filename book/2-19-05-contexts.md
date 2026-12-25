<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-19-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Contexts</li>
</ol>

## Exercise 2.19.5

# Contexts


A data-parallel machine runs one instruction at a time, in every processor, so to treat some processors differently, it switches the others off.  The set of processors that are on is the *context*, and *Lisp's `*when` runs its body with the context narrowed to the processors where a test pvar is true, among those already active; when the body finishes, the old context comes back.  `*when` forms nest, each narrowing further, and `*all` makes every processor active again for its body, whatever the context outside.

The context is a bit vector, one bit per processor, and narrowing it is `bit-and` with the test's truth values, from Chapter 1.7's bit vectors.  `*when` and `*all` are macros, since they wrap a body, and they bind `*context*` with `let`, so the old context is restored on any exit, normal or not.  `*when` can't use `let` to bind `*context*` to the result of computing the test before the binding is made, so it computes the test first, in the current context, which is the point: a processor can only switch itself off if it's on.

Add to the end of `para.lisp`:

```lisp
(defun truth-bits (pvar)
  "Return a bit vector with a 1 for each active processor where PVAR is true, and a 0 elsewhere."
  (let ((bits (make-array *processors* :element-type 'bit :initial-element 0)))
    (dotimes (i *processors* bits)
      (when (and (active-p i) (svref (pvar-values pvar) i))
        (setf (sbit bits i) 1)))))

(defmacro *when (test &body body)
  "Evaluate BODY with only the active processors where the pvar TEST is true active."
  `(let ((*context* (bit-and *context* (truth-bits ,test))))
     ,@body))

(defmacro *all (&body body)
  "Evaluate BODY with every processor active."
  `(let ((*context* (make-array *processors* :element-type 'bit :initial-element 1)))
     ,@body))

(defun active-count ()
  "Return how many processors are active."
  (count 1 *context*))
```

### In the REPL

```lisp
(load "para.lisp")

(boot 16)

(defparameter *address* (self-address!!))

(*when (evenp!! *address*)
  (ppp *address*))

(*when (evenp!! *address*)
  (*when (<!! *address* 8)
    (list (active-count) (progn (ppp (*!! *address* 10)) 'done))))

(*when (>!! *address* 11)
  (*all (active-count)))

(active-count)

(*when (evenp!! *address*)
  (ppp (+!! *address* 1)))
```

### What You Should See

```lisp
* (load "para.lisp")
T

* (boot 16)
16

* (defparameter *address* (self-address!!))
*ADDRESS*

* (*when (evenp!! *address*)
    (ppp *address*))
0 - 2 - 4 - 6 - 8 - 10 - 12 - 14 -

* (*when (evenp!! *address*)
    (*when (<!! *address* 8)
      (list (active-count) (progn (ppp (*!! *address* 10)) 'done))))
0 - 20 - 40 - 60 - - - - - - - - -
(4 DONE)

* (*when (>!! *address* 11)
    (*all (active-count)))
16

* (active-count)
16

* (*when (evenp!! *address*)
    (ppp (+!! *address* 1)))
1 - 3 - 5 - 7 - 9 - 11 - 13 - 15 -
```

Inside `*when`, the odd processors print as dashes: they're off, and whatever operations run, they take no part.  Nesting a second `*when` left only the even processors below 8, four of them, and only they multiplied.  `*all` turned every processor back on, inside a context of four, and the context outside was restored afterwards, to all sixteen.

The last form shows what "inactive" means for a result: the `+!!` ran only in the active processors, so the odd ones' values in its pvar are `nil`, but `ppp` printed them as dashes, since it prints in the same context.  A pvar's values in inactive processors are, in *Lisp's words, undefined, and a program that reads them outside the context that made them is relying on nothing.

<ul class="pager">
  <li class="previous"><a href="/book/2-19-04-elementwise/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-06-assignment/">Next &raquo;</a><li>
</ul>
