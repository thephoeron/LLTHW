<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Reading a C Header</li>
</ol>

## Exercise 2.28.2

# Reading a C Header


Each declaration in a header has to be turned into CFFI's types by hand, and most of the work of writing a binding is deciding what each C type means.  For GSL, a handful of rules cover nearly everything:

* `double` is `:double`, and `int` is `:int`.  `const`, on an argument passed by value, is a promise the C function makes not to change its copy, and has no CFFI type of its own: `const double x` is still `(x :double)`.
* `size_t`, the C type for sizes and counts, is `:size`, which CFFI makes the right width on each platform.
* Any pointer is a `:pointer`, or `(:pointer type)` to say what it points to: `double *`, `const double data[]`, `gsl_sf_result *`, `gsl_function *`.  A pointer to a function, such as GSL's error handler, is a pointer too, and C neither knows nor checks what's at the other end.
* `typedef`s, like GSL's `gsl_mode_t`, have to be followed back to the type they name; `gsl_mode_t` is an `unsigned int`, which is `:unsigned-int`.
* Structures declared in the header, like `gsl_sf_result`, need their layout described to CFFI, which Exercises 2.28.3 and 2.28.4 do.

GSL's own documentation says to link programs with two libraries, `libgsl` and `libgslcblas`, the reference implementation of BLAS, the Basic Linear Algebra Subprograms, which GSL calls for its linear algebra.  GSL is built so that you can substitute a faster BLAS for its own, and so `libgsl` on some systems leaves BLAS's functions unresolved until another library provides them; loading it on its own there fails.  Debian and Ubuntu link the two together, but loading `libgslcblas` first, and globally, works everywhere.  The binding's first two files are a package and its libraries, each library named on each platform, with the first Lisp definition the binding keeps, its `%bessel-j0`, which is internal to the package, as its `%` says.

Create `package.lisp`:

```lisp
(defpackage :little-gsl
  (:use :cl)
  (:documentation "A small binding to the GNU Scientific Library, written by hand with CFFI.")
  (:export #:bessel-j0))
```

Create `library.lisp`:

```lisp
(in-package :little-gsl)

(cffi:define-foreign-library libgslcblas
  (:darwin (:or "libgslcblas.0.dylib" "libgslcblas.dylib"))
  (:unix (:or "libgslcblas.so.0" "libgslcblas.so"))
  (:windows (:or "libgslcblas-0.dll" "gslcblas.dll")))

(cffi:define-foreign-library libgsl
  (:darwin (:or "libgsl.27.dylib" "libgsl.dylib"))
  (:unix (:or "libgsl.so.27" "libgsl.so"))
  (:windows (:or "libgsl-27.dll" "gsl.dll")))

(cffi:use-foreign-library libgslcblas)

(cffi:use-foreign-library libgsl)

(cffi:defcfun ("gsl_sf_bessel_J0" %bessel-j0) :double
  "Return J0(X), the regular cylindrical Bessel function of order zero."
  (x :double))
```

### In the REPL

```lisp
(load (merge-pathnames "gsl/package.lisp" (user-homedir-pathname)))

(load (merge-pathnames "gsl/library.lisp" (user-homedir-pathname)))

(mapcar #'cffi:foreign-library-name (cffi:list-foreign-libraries))

(cffi:foreign-library-loaded-p 'little-gsl::libgslcblas)

(not (null (cffi:foreign-symbol-pointer "cblas_ddot")))

(little-gsl::%bessel-j0 1d0)

(cffi:foreign-type-size :size)

(cffi:foreign-type-size :unsigned-int)
```

### What You Should See

```lisp
* (load (merge-pathnames "gsl/package.lisp" (user-homedir-pathname)))
T

* (load (merge-pathnames "gsl/library.lisp" (user-homedir-pathname)))
T

* (mapcar #'cffi:foreign-library-name (cffi:list-foreign-libraries))
(LITTLE-GSL::LIBGSL LITTLE-GSL::LIBGSLCBLAS #:OR-792)

* (cffi:foreign-library-loaded-p 'little-gsl::libgslcblas)
T

* (not (null (cffi:foreign-symbol-pointer "cblas_ddot")))
T

* (little-gsl::%bessel-j0 1d0)
0.7651976865579666d0

* (cffi:foreign-type-size :size)
8

* (cffi:foreign-type-size :unsigned-int)
4
```

Both libraries loaded, under the names `define-foreign-library` gave them, and `cblas_ddot`, one of BLAS's functions, can now be found, so GSL's own calls to it will be.  The library list also shows the GSL library Exercise 2.28.1 loaded, under a name CFFI made up for it, since it was loaded by file name alone; a library loaded twice, under two names, is still one library in the process, and the second load only found the first.

`:size` is 8 octets here, as it is on any 64-bit system, and `:unsigned-int` is 4, which is what `gsl_mode_t` needs; on a 32-bit system `:size` is 4, which is why a binding says `:size` and lets CFFI decide, rather than `:uint64`.

The Windows names in `library.lisp`, the DLLs MSYS2's GSL package installs, and the macOS names, Homebrew's, are worth checking against your own installation if you use either; a library that's installed under another name only needs that name added to its `(:or ...)`.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-01-own-binding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-03-status/">Next &raquo;</a><li>
</ul>
