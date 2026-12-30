<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Foreign Resources</li>
</ol>

## Exercise 2.28.12

# Foreign Resources


`integrate` and `find-root` repeat themselves: each allocates something from GSL, frees it in an `unwind-protect`, and fills in a `gsl_function` on the way.  That's the place for macros in the `with-` style of the standard's own `with-open-file`, which name a resource for the duration of a body and clean it up however the body exits.  `with-foreign-resource` binds a variable to what an allocation returns, signals a `gsl-error` if it's a null pointer, which is how GSL's allocators say they're out of memory, and calls a function to free it afterwards.  `with-gsl-function` binds `*callback-function*` and fills in a `gsl_function` on the stack.

The binding also counts its live resources, in `*live-resources*`, which is the simplest way to check that nothing leaks: after any amount of work, it should be back to zero.  The count isn't safe to update from two threads at once, which is fine for a check you run while developing, and a reason not to rely on it for anything else.

The macros go in a file of their own, loaded before the code that uses them, and `integrate` and `find-root` are rewritten with them.

Create `resources.lisp`:

```lisp
(in-package :little-gsl)

(defvar *live-resources* 0
  "The number of foreign resources WITH-FOREIGN-RESOURCE has allocated and not yet freed.")

(defmacro with-foreign-resource ((variable allocation free) &body body)
  "Evaluate BODY with VARIABLE bound to the pointer ALLOCATION returns, and call FREE on it however BODY exits."
  `(let ((,variable ,allocation))
     (when (cffi:null-pointer-p ,variable)
       (error 'gsl-error :status :enomem :reason (format nil "~S returned a null pointer" ',allocation)))
     (incf *live-resources*)
     (unwind-protect (progn ,@body)
       (funcall ,free ,variable)
       (decf *live-resources*))))

(defmacro with-gsl-function ((pointer function) &body body)
  "Evaluate BODY with POINTER bound to a gsl_function on the stack whose calls call FUNCTION."
  `(let ((*callback-function* ,function))
     (cffi:with-foreign-object (,pointer '(:struct gsl-function))
       (setf (cffi:foreign-slot-value ,pointer '(:struct gsl-function) 'callback) (cffi:callback function-callback)
             (cffi:foreign-slot-value ,pointer '(:struct gsl-function) 'parameters) (cffi:null-pointer))
       ,@body)))
```

Replace `integrate` in `integration.lisp` with:

```lisp
(defun integrate (function a b &key (relative-error 1d-10) (limit 1000))
  "Return the integral of FUNCTION from A to B, by GSL's QAGS, and an estimate of its absolute error."
  (with-foreign-resource (workspace (%workspace-alloc limit) #'%workspace-free)
    (with-gsl-function (f function)
      (cffi:with-foreign-objects ((result :double) (abserr :double))
        (check-status (%qags f (float a 1d0) (float b 1d0) 0d0 relative-error limit workspace result abserr))
        (values (cffi:mem-ref result :double) (cffi:mem-ref abserr :double))))))
```

Replace `find-root` in `integration.lisp` with:

```lisp
(defun find-root (function lower upper &key (relative-error 1d-12) (max-iterations 100) (solver :brent))
  "Return a root of FUNCTION between LOWER and UPPER, by GSL's root SOLVER, :BRENT or :BISECTION, and the number of iterations it took."
  (with-foreign-resource (solver (%fsolver-alloc (ecase solver
                                                   (:brent brent-solver-type)
                                                   (:bisection bisection-solver-type)))
                                 #'%fsolver-free)
    (with-gsl-function (f function)
      (check-status (%fsolver-set solver f (float lower 1d0) (float upper 1d0)))
      (loop for iteration from 1 to max-iterations
            do (check-status (%fsolver-iterate solver))
            when (eq (%test-interval (%fsolver-lower solver) (%fsolver-upper solver) 0d0 relative-error)
                     :success)
              return (values (%fsolver-root solver) iteration)
            finally (error 'gsl-error :status :emaxiter
                                      :reason (format nil "no root within ~D iterations" max-iterations))))))
```

Replace `"little-gsl"` in `little-gsl.asd` with:

```lisp
(defsystem "little-gsl"
  :description "A small binding to the GNU Scientific Library, written by hand with CFFI."
  :author "You"
  :license "MIT"
  :version "0.1.0"
  :defsystem-depends-on ("cffi-grovel")
  :depends-on ("cffi")
  :serial t
  :components ((:file "package")
               (:file "library")
               (:cffi-grovel-file "grovel")
               (:file "errors")
               (:file "functions")
               (:file "arrays")
               (:file "resources")
               (:file "integration")))
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

little-gsl::*live-resources*

(little-gsl:integrate #'cos 0 (/ pi 2))

(little-gsl:find-root (lambda (x) (- (little-gsl:integrate #'sin 0 x) 1)) 0.1 3)

little-gsl::*live-resources*

(handler-case (little-gsl:integrate (lambda (x) (/ (sin x) x)) 0 1000 :limit 5)
  (little-gsl:gsl-error (condition) (little-gsl:gsl-error-status condition)))

(handler-case (little-gsl:find-root (lambda (x) (- (little-gsl:integrate #'sin 0 x) 3)) 0.1 3)
  (little-gsl:gsl-error (condition) (little-gsl:gsl-error-reason condition)))

little-gsl::*live-resources*

(macroexpand-1 '(little-gsl::with-foreign-resource (workspace (%workspace-alloc 100) #'%workspace-free)
                 (work workspace)))
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* little-gsl::*live-resources*
0

* (little-gsl:integrate #'cos 0 (/ pi 2))
0.9999999999999999d0
1.1102230246251564d-14

* (little-gsl:find-root (lambda (x) (- (little-gsl:integrate #'sin 0 x) 1)) 0.1 3)
1.5707963267948968d0
6

* little-gsl::*live-resources*
0

* (handler-case (little-gsl:integrate (lambda (x) (/ (sin x) x)) 0 1000 :limit 5)
    (little-gsl:gsl-error (condition) (little-gsl:gsl-error-status condition)))
:EMAXITER

* (handler-case (little-gsl:find-root (lambda (x) (- (little-gsl:integrate #'sin 0 x) 3)) 0.1 3)
    (little-gsl:gsl-error (condition) (little-gsl:gsl-error-reason condition)))
"endpoints do not straddle y=0"

* little-gsl::*live-resources*
0

* (macroexpand-1 '(little-gsl::with-foreign-resource (workspace (%workspace-alloc 100) #'%workspace-free)
                   (work workspace)))
(LET ((WORKSPACE (%WORKSPACE-ALLOC 100)))
  (WHEN (CFFI-SYS:NULL-POINTER-P WORKSPACE)
    (ERROR 'LITTLE-GSL:GSL-ERROR :STATUS :ENOMEM :REASON
           (FORMAT NIL "~S returned a null pointer" '(%WORKSPACE-ALLOC 100))))
  (INCF LITTLE-GSL::*LIVE-RESOURCES*)
  (UNWIND-PROTECT (PROGN (WORK WORKSPACE))
    (FUNCALL #'%WORKSPACE-FREE WORKSPACE)
    (DECF LITTLE-GSL::*LIVE-RESOURCES*)))
T
```

Both functions work as before, in fewer lines, and every resource they allocated was freed: the count is back to zero after the nested root-finder, which allocated a solver and, for each of its function's calls, a workspace.  It's still zero after two errors, one from GSL in the middle of an integration, and one from a root-finder whose function never reaches 3, since the integral of sine never exceeds 2, so its bracket didn't straddle a root.

The expansion shows the pattern the macro writes out each time: allocate, check, count, and an `unwind-protect` whose cleanup forms free and uncount.  The allocation is quoted into the error's reason, so that an allocation that fails says which one it was.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-11-roots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-13-language/">Next &raquo;</a><li>
</ul>
