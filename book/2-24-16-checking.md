<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Checking at Macroexpansion Time</li>
</ol>

## Exercise 2.24.16

# Checking at Macroexpansion Time


`compare` sees its whole form at macroexpansion time, before any version runs, and most of the ways to write one wrong are visible there: options that aren't a list of `:runs` and `:warmup` with sensible numbers, a run count of zero, fewer than two versions to compare, a version without a name or without any forms, and two versions with the same name, which would make the table ambiguous.  Each is caught by `check-comparison`, which signals a `comparison-error` naming the part of the form at fault, and the macro calls it before building its expansion.

Whether the versions compute the same thing can't be checked there, since it depends on what they return, and Exercise 2.23.18 showed that no check can decide it in general, so that stays a run-time check, made on one run of each version.

Add to the end of `compare.lisp`:

```lisp
(define-condition comparison-error (error)
  ((form :initarg :form :reader comparison-error-form
         :documentation "The part of the COMPARE form that's wrong.")
   (problem :initarg :problem :reader comparison-error-problem
            :documentation "What's wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (comparison-error-problem condition) (comparison-error-form condition)))))

(defun check-comparison (options versions)
  "Check the OPTIONS and VERSIONS of a COMPARE form, signalling a COMPARISON-ERROR for the first
problem found."
  (flet ((complain (form problem)
           (error 'comparison-error :form form :problem problem)))
    (unless (and (listp options) (evenp (length options)))
      (complain options "The options must be a list of keywords and values"))
    (loop for (option value) on options by #'cddr
          do (case option
               (:runs (unless (typep value '(integer 1))
                        (complain options ":RUNS must be a positive integer")))
               (:warmup (unless (typep value '(integer 0))
                          (complain options ":WARMUP must be a non-negative integer")))
               (t (complain options "The only options are :RUNS and :WARMUP"))))
    (unless (= (length options) (* 2 (length (remove-duplicates (loop for (option) on options by #'cddr collect option)))))
      (complain options "An option is given twice"))
    (when (< (length versions) 2)
      (complain versions "There must be at least two versions to compare"))
    (dolist (version versions)
      (unless (and (consp version) (keywordp (first version)) (consp (rest version)))
        (complain version "A version is a keyword naming it, and the forms that compute it")))
    (let ((names (mapcar #'first versions)))
      (unless (= (length names) (length (remove-duplicates names)))
        (complain names "Two versions have the same name")))))
```

Replace `compare` in `compare.lisp` with:

```lisp
(defmacro compare (options &body versions)
  "Compare VERSIONS, each a name and the forms that compute it, with COMPARE-VERSIONS, given
OPTIONS, a list of :RUNS and :WARMUP for MEASURE.  The form is checked at macroexpansion time,
signalling a COMPARISON-ERROR if it's malformed."
  (check-comparison options versions)
  `(compare-versions (list ,@(loop for (name . body) in versions
                                   collect `(cons ,name (lambda () ,@body))))
                     ,@options))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

(load "compare.lisp")

(macroexpand-1 '(compare (:runs 0) (:a 1) (:b 1)))

(macroexpand-1 '(compare (:runs 3 :repeat 2) (:a 1) (:b 1)))

(macroexpand-1 '(compare (:runs 3 :runs 4) (:a 1) (:b 1)))

(macroexpand-1 '(compare () (:only (best-angle 100))))

(macroexpand-1 '(compare () (:a 1) (b 1)))

(macroexpand-1 '(compare () (:a 1) (:b)))

(macroexpand-1 '(compare () (:a 1) (:a 2)))

(handler-case (macroexpand-1 '(compare :runs (:a 1) (:b 1)))
  (comparison-error (condition) (list :form (comparison-error-form condition))))

(compare (:runs 3 :warmup 0)
  (:integer (+ 1 2))
  (:float (round (+ 1.0 2.0))))
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* (load "compare.lisp")
T

* (macroexpand-1 '(compare (:runs 0) (:a 1) (:b 1)))
;; Error (ERROR): :RUNS must be a positive integer: (:RUNS 0)

* (macroexpand-1 '(compare (:runs 3 :repeat 2) (:a 1) (:b 1)))
;; Error (ERROR): The only options are :RUNS and :WARMUP: (:RUNS 3 :REPEAT 2)

* (macroexpand-1 '(compare (:runs 3 :runs 4) (:a 1) (:b 1)))
;; Error (ERROR): An option is given twice: (:RUNS 3 :RUNS 4)

* (macroexpand-1 '(compare () (:only (best-angle 100))))
;; Error (ERROR): There must be at least two versions to compare: ((:ONLY (BEST-ANGLE 100)))

* (macroexpand-1 '(compare () (:a 1) (b 1)))
;; Error (ERROR): A version is a keyword naming it, and the forms that compute it: (B 1)

* (macroexpand-1 '(compare () (:a 1) (:b)))
;; Error (ERROR): A version is a keyword naming it, and the forms that compute it: (:B)

* (macroexpand-1 '(compare () (:a 1) (:a 2)))
;; Error (ERROR): Two versions have the same name: (:A :A)

* (handler-case (macroexpand-1 '(compare :runs (:a 1) (:b 1)))
    (comparison-error (condition) (list :form (comparison-error-form condition))))
(:FORM :RUNS)

* (compare (:runs 3 :warmup 0)
    (:integer (+ 1 2))
    (:float (round (+ 1.0 2.0))))
;; Error (SIMPLE-ERROR): The version :FLOAT returned (3 0.0), but :INTEGER returned (3).
```

Each mistake was caught before anything ran, naming the part of the form at fault: a run count of zero, an unknown option, an option given twice, a comparison of one version, a version named by a symbol that isn't a keyword, a version with no forms, and two versions with the same name.  Options given as a bare keyword, not a list, were caught as well, by the first check.

The last comparison was well formed, and passed the check, and its versions still didn't agree, which only running them could show.  Both compute 3, but `round` returns two values, the quotient and the remainder, and `compare-versions` compares every value a version returns, so the float version's 3 and 0.0 weren't the integer version's 3 alone.  That's strict, and deliberately so: a caller using `multiple-value-bind` would see the difference, so the two versions aren't interchangeable, however alike they look at the REPL.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-15-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-17-gc/">Next &raquo;</a><li>
</ul>
