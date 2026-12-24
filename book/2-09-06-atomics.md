<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Atomic Operations</li>
</ol>

## Exercise 2.9.6

# Atomic Operations


Some updates are so common that processors can do them in one indivisible step: add to a number in memory, or replace a value only if it's still what you expect.  The Atomics library gives Common Lisp portable access to them.  `atomics:atomic-incf` adds to a place atomically, and `atomics:cas`, *compare-and-swap*, takes a place, the value you expect it to have, and a new value, and replaces the old with the new only if the place still holds what you expected, returning true if it did.

The places they work on are limited to the ones the hardware can update in one step: a structure slot of type `sb-ext:word`, an element of a simple vector, or the `car` or `cdr` of a cons, among others.  A global variable isn't one of them on every implementation, so the counter lives in a struct.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "atomics") :silent t)

(defstruct visit-counter
  "A counter that can be updated atomically."
  (value 0 :type sb-ext:word))

(defparameter *counter* (make-visit-counter))

(defun log-visits-atomically (counter n)
  "Count N visits in COUNTER, with an atomic increment for each."
  (dotimes (i n)
    (atomics:atomic-incf (visit-counter-value counter))))

(time (let ((threads (loop repeat 4
                           collect (bt:make-thread
                                    (lambda () (log-visits-atomically *counter* 1000000))))))
        (mapc #'bt:join-thread threads)
        (visit-counter-value *counter*)))

(defparameter *slots* (vector :empty :empty))

(list (atomics:cas (svref *slots* 0) :empty :johann)
      (atomics:cas (svref *slots* 0) :empty :eunice)
      *slots*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "atomics") :silent t)
("bordeaux-threads" "atomics")

* (defstruct visit-counter
    "A counter that can be updated atomically."
    (value 0 :type sb-ext:word))
VISIT-COUNTER

* (defparameter *counter* (make-visit-counter))
*COUNTER*

* (defun log-visits-atomically (counter n)
    "Count N visits in COUNTER, with an atomic increment for each."
    (dotimes (i n)
      (atomics:atomic-incf (visit-counter-value counter))))
LOG-VISITS-ATOMICALLY

* (time (let ((threads (loop repeat 4
                             collect (bt:make-thread
                                      (lambda () (log-visits-atomically *counter* 1000000))))))
          (mapc #'bt:join-thread threads)
          (visit-counter-value *counter*)))
Evaluation took:
  0.116 seconds of real time
  0.220537 seconds of total run time (0.219744 user, 0.000793 system)
  190.52% CPU
  246,611,402 processor cycles
  262,016 bytes consed

4000000

* (defparameter *slots* (vector :empty :empty))
*SLOTS*

* (list (atomics:cas (svref *slots* 0) :empty :johann)
        (atomics:cas (svref *slots* 0) :empty :eunice)
        *slots*)
(T NIL #(:JOHANN :EMPTY))
```

The atomic counter comes out at exactly four million, like the locked one in Exercise 2.9.4, and faster, because there's no lock to take or wait for: each increment is a single instruction that the processors agree to do one at a time.  It's still slower than four threads each counting a private variable would be, because the processors have to pass the counter's memory between them, which is a cost no algorithm can remove.

`atomics:cas` on the vector's first slot succeeds once, putting Johann in it, because the slot held `:empty` as expected.  The second attempt, for Eunice, fails, because the slot no longer holds `:empty`, and the vector keeps Johann.  Compare-and-swap is the building block of every lock-free algorithm: read a value, compute a new one, and swap it in only if nobody changed it in the meantime, trying again if they did.  Extra Credit Exercise 2.9.20 builds a whole data structure that way.

The `sb-ext:word` type in the struct is SBCL's unsigned machine word; Atomics needs the slot's type to be one that the processor can update atomically, and other implementations name that type differently, which the library's documentation lists.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-05-deadlock/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-07-condition-variables/">Next &raquo;</a><li>
</ul>
