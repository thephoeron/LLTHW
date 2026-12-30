<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-27-00-foreign-libs/">Foreign Libraries in Lisp</a></li>
  <li class="active">Loading Libraries</li>
</ol>

## Exercise 2.27.2

# Loading Libraries


Code outside `libc` lives in *shared libraries*, files the operating system can map into a running process: `.so` files on Linux and the BSDs, `.dylib` files on macOS, and `.dll` files on Windows, each with its own naming conventions and its own places to look.  CFFI's `cffi:define-foreign-library` names a library and says what its file is called on each platform, with `(:or ...)` for alternatives to try in order, and `cffi:use-foreign-library` loads it, trying each name until one opens.  Once it's loaded, `cffi:defcfun` defines a Lisp function that calls one of its functions, with typed arguments, so it can be called like any Lisp function.

The maths library, `libm`, is a convenient first library: it's on every system, and its functions take and return `double`s, which makes the conversions easy to see.  Loading it may change nothing, on a system where SBCL's runtime already uses it, which is harmless: loading a library that's already loaded only finds it.

A library that can't be found signals a `cffi:load-foreign-library-error`, naming the files it tried.

### In the REPL

```lisp
(ql:quickload "cffi" :silent t)

(cffi:define-foreign-library libm
  (:darwin "libm.dylib")
  (:unix (:or "libm.so.6" "libm.so"))
  (:windows "msvcrt.dll"))

(cffi:use-foreign-library libm)

(cffi:defcfun "cbrt" :double
  "Return the cube root of X, by the C library's cbrt."
  (x :double))

(cbrt 27d0)

(cbrt 2d0)

(mapcar #'cffi:foreign-library-name (cffi:list-foreign-libraries))

(handler-case (cffi:load-foreign-library "libno-such-library.so")
  (cffi:load-foreign-library-error (condition) (princ-to-string condition)))
```

### What You Should See

```lisp
* (ql:quickload "cffi" :silent t)
("cffi")

* (cffi:define-foreign-library libm
    (:darwin "libm.dylib")
    (:unix (:or "libm.so.6" "libm.so"))
    (:windows "msvcrt.dll"))
LIBM

* (cffi:use-foreign-library libm)
#<CFFI:FOREIGN-LIBRARY LIBM "libm.so.6">

* (cffi:defcfun "cbrt" :double
    "Return the cube root of X, by the C library's cbrt."
    (x :double))
CBRT

* (cbrt 27d0)
3.0000000000000004d0

* (cbrt 2d0)
1.2599210498948734d0

* (mapcar #'cffi:foreign-library-name (cffi:list-foreign-libraries))
(LIBM)

* (handler-case (cffi:load-foreign-library "libno-such-library.so")
    (cffi:load-foreign-library-error (condition) (princ-to-string condition)))
"Unable to load foreign library (LIBNO-SUCH-LIBRARY.SO-690).
  Error opening shared object \"libno-such-library.so\":
  libno-such-library.so: cannot open shared object file: No such file or directory."
```

The cube root of 27 came back a hair over 3, wrong in the last digit: the C library's `cbrt` promises an answer within a unit or so of the last place, not the closest double-float to the true root, and for 27 it's one off.  The cube root of 2 is computed the same way.  Lisp's own `(expt 27d0 1/3)` makes no better promise, which is worth remembering whenever a foreign library's numbers are compared with Lisp's.  `defcfun` turned the C name `cbrt` into the Lisp name `cbrt`, with its documentation, so nothing about the call says it isn't Lisp.  The libraries CFFI knows about include `libm` now, by the name the definition gave it.

The missing library was reported with the file CFFI tried and the system's own reason, which is the error a user sees when your program needs a library their computer doesn't have; Exercise 2.27.14 makes that error come early, and say clearly what's missing.

<ul class="pager">
  <li class="previous"><a href="/book/2-27-01-foreign-code/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-03-types/">Next &raquo;</a><li>
</ul>
