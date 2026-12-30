<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Consing</li>
</ol>

## Exercise 2.24.5

# Consing


*Consing*, in Lisp, means allocating memory on the heap, after `cons`, the oldest allocator in the language.  Every allocation costs time to make, and time again for the garbage collector to find it unused and take it back, so a program that conses less usually runs faster, and a program that conses nothing in its inner loop doesn't make the collector run at all.

Some of the consing is obvious: `list`, `cons`, `make-array`, `copy-list`.  Some of it isn't.  A *fixnum*, a small integer, fits in a machine word with room for a tag that says it's a fixnum, so it's stored as itself, *immediately*, and arithmetic on fixnums conses nothing.  A `double-float` needs all sixty-four bits of a word for itself, with no room for a tag, so wherever Lisp might find any kind of object, in a list, a variable of unknown type, an argument or a return value, the float is stored in a *box*, a small object on the heap, and every float computed by generic arithmetic gets a new box.  A `&rest` parameter conses a fresh list of the arguments on every call.

Counting the bytes a single call conses needs many calls, since SBCL counts allocation in chunks.

Add to the end of `bench.lisp`:

```lisp
(defun bytes-per-call (thunk &optional (calls 1000000))
  "Call THUNK CALLS times, and return the bytes it consed per call, rounded."
  (let ((bytes (sb-ext:get-bytes-consed)))
    (dotimes (i calls)
      (funcall thunk))
    (values (round (- (sb-ext:get-bytes-consed) bytes) calls))))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

(defparameter *state* (launch 100 45))

(defparameter *speed* 100)

(defparameter *velocity* 70.7d0)

(bytes-per-call (lambda () (* *speed* 2)))

(bytes-per-call (lambda () (* *velocity* 2)))

(bytes-per-call (lambda () (list 1 2 3 4)))

(bytes-per-call (lambda () (step-state *state* 1/100)))

(defun total (&rest loads)
  "Return the sum of LOADS."
  (reduce #'+ loads))

(bytes-per-call (lambda () (total 1 2 3 4 5)))
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (defparameter *state* (launch 100 45))
*STATE*

* (defparameter *speed* 100)
*SPEED*

* (defparameter *velocity* 70.7d0)
*VELOCITY*

* (bytes-per-call (lambda () (* *speed* 2)))
0

* (bytes-per-call (lambda () (* *velocity* 2)))
16

* (bytes-per-call (lambda () (list 1 2 3 4)))
64

* (bytes-per-call (lambda () (step-state *state* 1/100)))
160

* (defun total (&rest loads)
    "Return the sum of LOADS."
    (reduce #'+ loads))
TOTAL

* (bytes-per-call (lambda () (total 1 2 3 4 5)))
80
```

Doubling an integer consed nothing, and doubling a float consed sixteen bytes, the box for the result: a word for the box's header and a word for the float.  A list of four elements consed sixty-four, four conses of two words each.  `step-state` consed the four conses of its new state and a box for each float it computed, and `total` consed a cons for each argument, for its `&rest` list, which it threw away as soon as it returned.

None of these is large, and all of them are in the inner loop of the simulator, where every byte is multiplied by hundreds of thousands of steps.  The next two exercises take them away, one kind at a time.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-04-sb-sprof/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-06-less-consing/">Next &raquo;</a><li>
</ul>
