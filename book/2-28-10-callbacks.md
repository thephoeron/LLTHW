<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Callbacks</li>
</ol>

## Exercise 2.28.10

# Callbacks


GSL's integration, root-finding, minimization and differential equation routines all take the function they work on as a `gsl_function`: a structure holding a pointer to a C function of a `double` and a `void *`, and the `void *` to pass it, `params`, so that one C function can serve many uses.  A CFFI callback is a C function, so the function can be written in Lisp; the callback here, `function-callback`, calls whatever Lisp function is the value of `*callback-function*`, and returns its value as a `double`.

`gsl_integration_qags` integrates a function over an interval adaptively: it divides the interval wherever the function is hard to integrate, and keeps dividing until its estimate of the error is small enough, or it runs out of room.  The room is a *workspace*, which you allocate before the call, with the number of subintervals it can hold, and free after it.  `integrate` frees it in an `unwind-protect`, so that an error, in GSL or in the Lisp function, can't leak it.

The `gsl_function` structure is grovelled, like `gsl_sf_result`, from the header that declares it.

Add to the end of `grovel.lisp`:

```lisp
(include "gsl/gsl_math.h")

(cstruct gsl-function "gsl_function"
  (callback "function" :type :pointer)
  (parameters "params" :type :pointer))
```

Create `integration.lisp`:

```lisp
(in-package :little-gsl)

(defvar *callback-function* nil
  "The Lisp function of one double-float that FUNCTION-CALLBACK calls for GSL.")

(cffi:defcallback function-callback :double ((x :double) (parameters :pointer))
  (declare (ignore parameters))
  (float (funcall *callback-function* x) 1d0))

(cffi:defcfun ("gsl_integration_workspace_alloc" %workspace-alloc) :pointer
  "Return a new integration workspace for SIZE subintervals, or a null pointer."
  (size :size))

(cffi:defcfun ("gsl_integration_workspace_free" %workspace-free) :void
  "Free WORKSPACE."
  (workspace :pointer))

(cffi:defcfun ("gsl_integration_qags" %qags) status
  "Integrate F from A to B adaptively, to within EPSABS or EPSREL, into RESULT and ABSERR."
  (f (:pointer (:struct gsl-function)))
  (a :double)
  (b :double)
  (epsabs :double)
  (epsrel :double)
  (limit :size)
  (workspace :pointer)
  (result (:pointer :double))
  (abserr (:pointer :double)))

(defun integrate (function a b &key (relative-error 1d-10) (limit 1000))
  "Return the integral of FUNCTION from A to B, by GSL's QAGS, and an estimate of its absolute error."
  (let ((*callback-function* function)
        (workspace (%workspace-alloc limit)))
    (unwind-protect
         (cffi:with-foreign-objects ((f '(:struct gsl-function)) (result :double) (abserr :double))
           (setf (cffi:foreign-slot-value f '(:struct gsl-function) 'callback) (cffi:callback function-callback)
                 (cffi:foreign-slot-value f '(:struct gsl-function) 'parameters) (cffi:null-pointer))
           (check-status (%qags f (float a 1d0) (float b 1d0) 0d0 relative-error limit workspace result abserr))
           (values (cffi:mem-ref result :double) (cffi:mem-ref abserr :double)))
      (%workspace-free workspace))))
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
               (:file "integration")))
```

Add to the exports in `package.lisp`:

```lisp
#:integrate
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(little-gsl:integrate #'sin 0 pi)

(little-gsl:integrate (lambda (x) (exp (- (* x x)))) -10 10)

(sqrt pi)

(little-gsl:integrate (lambda (x) (/ (log x) (sqrt x))) 0 1)

(little-gsl:integrate (lambda (x) (/ (sin x) x)) 0 1000 :limit 5)

(little-gsl:integrate (lambda (x) (if (> x 1/2) (error "Can't evaluate at ~F." x) x)) 0 1)
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (little-gsl:integrate #'sin 0 pi)
2.0d0
2.220446049250313d-14

* (little-gsl:integrate (lambda (x) (exp (- (* x x)))) -10 10)
1.772453850905516d0
3.695852112137264d-13

* (sqrt pi)
1.7724538509055159d0

* (little-gsl:integrate (lambda (x) (/ (log x) (sqrt x))) 0 1)
-4.000000000000085d0
1.354472090042691d-13

* (little-gsl:integrate (lambda (x) (/ (sin x) x)) 0 1000 :limit 5)
;; Error (ERROR): GSL error :EMAXITER: number of iterations was insufficient (qags.c:543)

* (little-gsl:integrate (lambda (x) (if (> x 1/2) (error "Can't evaluate at ~F." x) x)) 0 1)
;; Error (SIMPLE-ERROR): Can't evaluate at 0.9869532642585859.
```

The integral of sine from 0 to π is 2, and of `exp(-x²)` over a range wide enough to stand for the whole line, the square root of π; each came with GSL's estimate of its error.  The integral of `log(x)/√x` from 0 to 1 is -4, though the function is infinite at 0: QAGS divided the interval nearer and nearer to 0, and extrapolated, which is what the S in its name is for, *singularities*.

Five subintervals weren't enough room for `sin(x)/x` over a thousand units, nearly 160 periods of sine, and GSL said so, through the error handler and its status: the error is a `gsl-error`, with GSL's reason, which is the whole of Exercise 2.28.6's work paying off.

The last integrand signalled a Lisp error itself, from inside the callback, inside GSL's integration routine, and the debugger got it, with Lisp's own message.  Getting there meant unwinding through GSL's C frames, which SBCL does, and which leaves the C code in between unfinished; QAGS keeps all its state in the workspace, and `integrate`'s `unwind-protect` freed that on the way out, so nothing leaked here.  A C library that allocates memory of its own, between calls to your callback, would leak it, which is the reason Exercise 2.28.6's error handler records its errors instead of signalling them.  The same care applies to every callback: catch what you can in Lisp before it crosses C.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-09-blas/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-11-roots/">Next &raquo;</a><li>
</ul>
