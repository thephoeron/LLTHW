<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Profiling with SB-SPROF</li>
</ol>

## Exercise 2.24.4

# Profiling with SB-SPROF


A *statistical* profiler doesn't wrap anything.  It interrupts the program at a regular interval, a thousand times a second here, and records which function was running, and which functions called it; when the program finishes, the function that was running in the most samples is the one taking the most time.  The numbers are estimates, better the more samples there are, and the profiler's cost is low and the same for every function, so it can watch everything, Common Lisp's own internal functions included, which is exactly what `sb-profile` couldn't.

SBCL's statistical profiler is the contrib module `sb-sprof`, loaded with `require`.  `sb-sprof:with-profiling` runs its body with sampling turned on, and with `:report :flat`, prints a table of functions by the samples taken in each.  The table is long, so `hot-spots` keeps only the names of the functions at the top of it.  `bench.lisp` now starts by requiring the module, so that it can be loaded into a fresh image; `require` runs before the reader reaches the forms that name `sb-sprof`'s symbols, since `load` reads and evaluates a source file one form at a time.  LispWorks' profiler, set up with `hcl:set-up-profiler` and run with `hcl:profile`, also works by sampling the stack.

Add to the end of `bench.lisp`:

```lisp
(require :sb-sprof)

(defun words (line)
  "Return the words of LINE, separated by spaces, as a list of strings."
  (let ((words '())
        (start 0))
    (loop
      (setf start (position #\Space line :start start :test-not #'char=))
      (unless start
        (return (nreverse words)))
      (let ((end (or (position #\Space line :start start) (length line))))
        (push (subseq line start end) words)
        (setf start end)))))

(defun hot-spots (thunk &key (count 5) (repeat 5))
  "Call THUNK REPEAT times under SB-SPROF, and return the names of the COUNT functions it sampled
most often, most first, as strings."
  (let* ((report (with-output-to-string (*standard-output*)
                   (sb-sprof:with-profiling (:max-samples 100000 :sample-interval 0.001
                                             :mode :cpu :report :flat)
                     (dotimes (i repeat)
                       (funcall thunk)))))
         (start (search (format nil "------~%") report))
         (table (subseq report (+ start (length (format nil "------~%"))))))
    (with-input-from-string (in table)
      (loop repeat count
            for line = (read-line in nil)
            while (and line (digit-char-p (char (string-left-trim " " line) 0)))
            collect (format nil "~{~A~^ ~}" (nthcdr 8 (words line)))))))
```

### In the REPL

```lisp
(require :sb-sprof)

(load "catapult.lisp")

(load "bench.lisp")

(hot-spots (lambda () (best-angle 100)))
```

### What You Should See

```lisp
* (require :sb-sprof)
("SB-SPROF")

* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (hot-spots (lambda () (best-angle 100)))
("SB-KERNEL:TWO-ARG-*" "SB-KERNEL::DOUBLE-FLOAT-RATIO" "STEP-STATE"
 "SB-C::CHECK-DS-LIST" "SB-KERNEL:TWO-ARG--")
```

The functions at the top are SBCL's own: the generic arithmetic functions, such as `sb-kernel:two-arg-*`, that `+`, `-` and `*` call when the compiler doesn't know what kind of numbers it has, and, near the top, `sb-kernel::double-float-ratio`.  That one is a surprise worth the whole profile.  The time step is the ratio 1/100, and every step multiplies a float by it, and Common Lisp's rules of floating-point contagion, which SBCL follows carefully, make each of those multiplications convert the ratio to a float first, rounded correctly, which takes SBCL longer than the multiplication itself.  The order of the list depends on the samples, so yours may differ, but the generic arithmetic and the ratio will be in it.

So the time isn't in anything the program does on purpose: it's in arithmetic on numbers whose types the compiler doesn't know, and in a ratio that a float would replace.  That's two things to fix, and neither shows up in the source, which is why to profile before optimizing.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-03-sb-profile/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-05-consing/">Next &raquo;</a><li>
</ul>
