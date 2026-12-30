<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Status Codes</li>
</ol>

## Exercise 2.28.3

# Status Codes


GSL reports errors two ways.  Its plain functions, like `gsl_sf_bessel_J0`, return their answer, and can only report an error by calling GSL's *error handler*, a function GSL calls with a reason, a file, a line and an error code.  Its `_e` functions return a status code, an `int` that's zero for success and one of GSL's error codes otherwise, and write their answer into a structure you pass them, a `gsl_sf_result`, which holds a value and an estimate of its absolute error.

The `_e` functions call the error handler too.  And GSL's default error handler, as GSL's documentation says, prints a message and calls C's `abort`, which ends the process: your whole Lisp, with everything in it, unsaved.  That's a reasonable default for a C program, which has nothing better to do with an error it didn't check for, and a disaster for a Lisp image.  So the first thing a binding to GSL must do, before it calls anything that can fail, is replace the handler; `gsl_set_error_handler_off` installs one that does nothing, so that the status code is all you get.  It returns the handler it replaced, which is a null pointer when that was GSL's default.

It has to do it every time it loads GSL, too, not just once.  The handler is a variable inside `libgsl`, and when `use-foreign-library` loads a library that's already loaded, CFFI closes it and opens it again, which can unload it from the process altogether and bring it back as new, with GSL's default handler.  Loading a system again after changing it, as you will all through this chapter, does exactly that, so the binding turns the handler off in `library.lisp`, right after it loads GSL, where nothing can come between.

Add to the end of `library.lisp`:

```lisp
(cffi:defcfun ("gsl_set_error_handler_off" %set-error-handler-off) :pointer
  "Turn GSL's error handler off, and return the handler it replaced.")

(%set-error-handler-off)
```

`gsl_sf_result` is a structure of two `double`s, `val` and `err`; `cffi:defcstruct` describes it to CFFI here, by hand, and `cffi:with-foreign-object` allocates one for the duration of a form, on the stack where it can.  Exercise 2.28.4 has the C compiler describe it instead.

### In the REPL

```lisp
(cffi:defcfun ("gsl_set_error_handler_off" set-error-handler-off) :pointer
  "Turn GSL's error handler off, and return the handler it replaced.")

(cffi:null-pointer-p (set-error-handler-off))

(cffi:null-pointer-p (set-error-handler-off))

(cffi:use-foreign-library little-gsl::libgsl)

(cffi:null-pointer-p (set-error-handler-off))

(load (merge-pathnames "gsl/library.lisp" (user-homedir-pathname)))

(cffi:null-pointer-p (set-error-handler-off))

(cffi:defcstruct sf-result
  (val :double)
  (err :double))

(cffi:foreign-type-size '(:struct sf-result))

(cffi:defcfun ("gsl_sf_bessel_J0_e" bessel-j0-e) :int
  "Compute J0(X) into RESULT, and return GSL's status code."
  (x :double)
  (result (:pointer (:struct sf-result))))

(cffi:with-foreign-object (result '(:struct sf-result))
  (list (bessel-j0-e 5d0 result)
        (cffi:foreign-slot-value result '(:struct sf-result) 'val)
        (cffi:foreign-slot-value result '(:struct sf-result) 'err)))

(cffi:defcfun ("gsl_sf_lngamma_e" lngamma-e) :int
  "Compute the logarithm of the gamma function at X into RESULT, and return GSL's status code."
  (x :double)
  (result (:pointer (:struct sf-result))))

(cffi:with-foreign-object (result '(:struct sf-result))
  (lngamma-e -1d0 result))
```

### What You Should See

```lisp
* (cffi:defcfun ("gsl_set_error_handler_off" set-error-handler-off) :pointer
    "Turn GSL's error handler off, and return the handler it replaced.")
SET-ERROR-HANDLER-OFF

* (cffi:null-pointer-p (set-error-handler-off))
T

* (cffi:null-pointer-p (set-error-handler-off))
NIL

* (cffi:use-foreign-library little-gsl::libgsl)
#<CFFI:FOREIGN-LIBRARY LIBGSL "libgsl.so.27">

* (cffi:null-pointer-p (set-error-handler-off))
T

* (load (merge-pathnames "gsl/library.lisp" (user-homedir-pathname)))
T

* (cffi:null-pointer-p (set-error-handler-off))
NIL

* (cffi:defcstruct sf-result
    (val :double)
    (err :double))
(:STRUCT SF-RESULT)

* (cffi:foreign-type-size '(:struct sf-result))
16

* (cffi:defcfun ("gsl_sf_bessel_J0_e" bessel-j0-e) :int
    "Compute J0(X) into RESULT, and return GSL's status code."
    (x :double)
    (result (:pointer (:struct sf-result))))
BESSEL-J0-E

* (cffi:with-foreign-object (result '(:struct sf-result))
    (list (bessel-j0-e 5d0 result)
          (cffi:foreign-slot-value result '(:struct sf-result) 'val)
          (cffi:foreign-slot-value result '(:struct sf-result) 'err)))
(0 -0.17759677131433826d0 1.9302109579684196d-16)

* (cffi:defcfun ("gsl_sf_lngamma_e" lngamma-e) :int
    "Compute the logarithm of the gamma function at X into RESULT, and return GSL's status code."
    (x :double)
    (result (:pointer (:struct sf-result))))
LNGAMMA-E

* (cffi:with-foreign-object (result '(:struct sf-result))
    (lngamma-e -1d0 result))
1
```

The handler GSL had been using was its default, a null pointer, and turning it off a second time returned the do-nothing handler the first call installed.  Loading `libgsl` again brought the default back, just as described; loading `library.lisp`, which loads GSL and turns the handler off in one go, left it off, as every load of the binding will from now on.

Without that, a binding that turned the handler off once, at the REPL, and was then reloaded after a change, would meet its next domain error with GSL's default handler: a message from GSL, then SBCL's own report of a fatal `SIGABRT`, with a backtrace through `abort`, and no Lisp left to report it to.  The structure is 16 octets, two `double`s of 8 each with no padding between them, which is what the C compiler makes of `gsl_sf_result` too, as Exercise 2.28.4 confirms.

J0(5) came back with status 0, success, the same value as Exercise 2.28.1's, and an error estimate of about 2 × 10<sup>-16</sup>: GSL promises the answer to within that, which is about one unit in the last place of the value.  The gamma function has poles at zero and the negative integers, so its logarithm at -1 has no value, and `gsl_sf_lngamma_e` returned 1, GSL's code for a domain error, `GSL_EDOM`.  With GSL's default handler still in place, that call would have ended the Lisp process.

A bare `1` doesn't say much, though, and nothing about it says *why*: the reason went to the handler, which is now off.  The next three exercises fix both, by naming the codes, and by writing a handler of our own, in Lisp.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-02-header/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-04-grovelling/">Next &raquo;</a><li>
</ul>
