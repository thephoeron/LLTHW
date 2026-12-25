<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Touchstone: A Language for Benchmarks</li>
</ol>

## Exercise 2.24.15

# Touchstone: A Language for Benchmarks


Every comparison so far has been written by hand: a `measure` for each version, the results read off and compared by eye, and the answers checked, or not, separately.  Touchstone, the chapter's language, is a form, `compare`, that does all of it the same way every time.  It takes a list of options, for `measure`, and then the versions, each a name and the forms that compute it; it checks that every version gives the same results as the first, since a faster version that gives a different answer is a different program; it measures each one; and it prints a table of the fastest time, the bytes consed per run, and the speed-up over the first version, returning the names from fastest to slowest.

`compare` is a macro so that the versions can be written as code, and each turned into a closure, and so that its syntax can be checked before anything runs, which the next exercise adds.  The work is done by a function, `compare-versions`, which takes the versions as a list of names and closures.

Create `compare.lisp`:

```lisp
;;;; compare.lisp --- Touchstone: COMPARE, a language for comparing versions of a computation

(defun compare-versions (versions &key (runs 5) (warmup 1))
  "Check that every version in VERSIONS, a list of names and closures, returns the same values as
the first, measure each with MEASURE, print a table, and return the names from fastest to slowest."
  (let ((expected (multiple-value-list (funcall (cdr (first versions)))))
        (rows '()))
    (loop for (name . thunk) in (rest versions)
          for values = (multiple-value-list (funcall thunk))
          unless (equalp values expected)
            do (error "The version ~S returned ~S, but ~S returned ~S."
                      name values (car (first versions)) expected))
    (loop for (name . thunk) in versions
          do (push (cons name (multiple-value-list (measure thunk :runs runs :warmup warmup))) rows))
    (setf rows (nreverse rows))
    (let ((base (second (first rows))))
      (format t "~&~12A ~10@A ~15@A ~9@A~%" "version" "seconds" "bytes per run" "speed-up")
      (loop for (name fastest nil bytes) in rows
            do (format t "~12A ~10,4F ~15:D ~9@A~%"
                       (string-downcase name) fastest bytes
                       (if (zerop fastest) "-" (format nil "~,1Fx" (/ base fastest))))))
    (mapcar #'first (sort (copy-list rows) #'< :key #'second))))

(defmacro compare (options &body versions)
  "Compare VERSIONS, each a name and the forms that compute it, with COMPARE-VERSIONS, given
OPTIONS, a list of :RUNS and :WARMUP for MEASURE."
  `(compare-versions (list ,@(loop for (name . body) in versions
                                   collect `(cons ,name (lambda () ,@body))))
                     ,@options))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

(load "lighter.lisp")

(load "vectors.lisp")

(load "compare.lisp")

(macroexpand-1 '(compare (:runs 3) (:prototype (best-angle 100)) (:lighter (best-angle 100 #'range!))))

(defparameter *speeds* '(50 60 70 80 90 100 110 120 130 140))

(compare (:runs 5)
  (:prototype (loop for speed in *speeds* collect (multiple-value-list (best-angle speed))))
  (:lighter (loop for speed in *speeds* collect (multiple-value-list (best-angle speed #'range!))))
  (:vector (loop for speed in *speeds* collect (multiple-value-list (best-angle speed #'range-vector)))))

(compare ()
  (:prototype (best-angle 100))
  (:slower-catapult (best-angle 50)))
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (load "lighter.lisp")
T

* (load "vectors.lisp")
T

* (load "compare.lisp")
T

* (macroexpand-1 '(compare (:runs 3) (:prototype (best-angle 100)) (:lighter (best-angle 100 #'range!))))
(COMPARE-VERSIONS
 (LIST (CONS :PROTOTYPE (LAMBDA () (BEST-ANGLE 100)))
       (CONS :LIGHTER (LAMBDA () (BEST-ANGLE 100 #'RANGE!))))
 :RUNS 3)
T

* (defparameter *speeds* '(50 60 70 80 90 100 110 120 130 140))
*SPEEDS*

* (compare (:runs 5)
    (:prototype (loop for speed in *speeds* collect (multiple-value-list (best-angle speed))))
    (:lighter (loop for speed in *speeds* collect (multiple-value-list (best-angle speed #'range!))))
    (:vector (loop for speed in *speeds* collect (multiple-value-list (best-angle speed #'range-vector)))))
version         seconds   bytes per run  speed-up
prototype        0.5320   1,172,657,382      1.0x
lighter          0.4160     639,673,133      1.3x
vector           0.0240         144,131     22.2x
(:VECTOR :LIGHTER :PROTOTYPE)

* (compare ()
    (:prototype (best-angle 100))
    (:slower-catapult (best-angle 50)))
;; Error (SIMPLE-ERROR): The version :SLOWER-CATAPULT returned (45 1543.6141033302465d0), but :PROTOTYPE returned (45 6173.749306540294d0).
```

A speed-up is printed as a dash for a version too fast to time, rather than as a division by zero.  The expansion is a call to `compare-versions` with a closure for each version, and the options spliced in as keyword arguments.  The versions search for the best angle at ten speeds, so that the fastest takes long enough to time, and the table puts the three versions of the simulator side by side, the way the last few exercises compared them one at a time: each version faster than the last, and the vector version consing a tiny fraction of the prototype's bytes.  Your times will differ, and the order and the rough size of the speed-ups won't.

The second comparison refused to measure anything: a catapult throwing at half the speed has the same best angle and a quarter of the range, and `compare` noticed the different results before timing a version that doesn't compute the same thing.  It caught that at run time, since it can't know what a version returns without running it.  What it could have caught earlier, from the form alone, is the subject of the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-14-inlining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-16-checking/">Next &raquo;</a><li>
</ul>
