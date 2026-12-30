<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Your Own Binding</li>
</ol>

## Exercise 2.28.1

# Your Own Binding


Chapter 2.27 used bindings other people had written: someone had read the C library's headers, decided what each declaration meant in Lisp, and packaged the result for Quicklisp.  Sooner or later you'll need a C library nobody has bound yet, or one whose binding has fallen behind the library, and then the binding is yours to write.  This chapter writes one, by hand, for the GNU Scientific Library, GSL: a large C library of numerical routines, from special functions to integration, root-finding, statistics and linear algebra.  Lisp has a binding to it already, GSLL, but it no longer loads against GSL 2.7, as Exercise 2.27.18 found, which leaves GSL in exactly the position this chapter is about.

Writing a binding starts with the library's documentation and its headers, the `.h` files that declare each function's name, the types of its arguments, and the type of its result.  GSL installs a program, `gsl-config`, that reports its version and where its headers and libraries are, so you don't have to guess where your system put them.  The header for Bessel functions declares J0, the regular cylindrical Bessel function of order zero, in two forms; the simpler takes a `double` and returns one, which is all `cffi:defcfun` needs to know.

### In the REPL

```lisp
(ql:quickload '("cffi" "cl-ppcre") :silent t)

(uiop:run-program '("gsl-config" "--version") :output '(:string :stripped t))

(defparameter *gsl-include*
  (let ((flags (uiop:run-program '("gsl-config" "--cflags") :output '(:string :stripped t))))
    (uiop:ensure-directory-pathname (subseq flags 2)))
  "The directory GSL's headers are installed under, from gsl-config.")

(with-open-file (in (merge-pathnames "gsl/gsl_sf_bessel.h" *gsl-include*))
  (loop for line = (read-line in nil)
        while line
        when (search "gsl_sf_bessel_J0" line)
          collect line))

(cffi:load-foreign-library '(:or "libgsl.so.27" "libgsl.so" "libgsl.27.dylib" "libgsl-27.dll"))

(cffi:defcfun ("gsl_sf_bessel_J0" bessel-j0) :double
  "Return J0(X), the regular cylindrical Bessel function of order zero, by GSL."
  (x :double))

(bessel-j0 0d0)

(bessel-j0 5d0)

(bessel-j0 2.404825557695773d0)

(bessel-j0 5)
```

### What You Should See

```lisp
* (ql:quickload '("cffi" "cl-ppcre") :silent t)
("cffi" "cl-ppcre")

* (uiop:run-program '("gsl-config" "--version") :output '(:string :stripped t))
"2.7.1"
NIL
0

* (defparameter *gsl-include*
    (let ((flags (uiop:run-program '("gsl-config" "--cflags") :output '(:string :stripped t))))
      (uiop:ensure-directory-pathname (subseq flags 2)))
    "The directory GSL's headers are installed under, from gsl-config.")
*GSL-INCLUDE*

* (with-open-file (in (merge-pathnames "gsl/gsl_sf_bessel.h" *gsl-include*))
    (loop for line = (read-line in nil)
          while line
          when (search "gsl_sf_bessel_J0" line)
            collect line))
("int gsl_sf_bessel_J0_e(const double x,  gsl_sf_result * result);"
 "double gsl_sf_bessel_J0(const double x);")

* (cffi:load-foreign-library '(:or "libgsl.so.27" "libgsl.so" "libgsl.27.dylib" "libgsl-27.dll"))
#<CFFI:FOREIGN-LIBRARY OR-792 "libgsl.so.27">

* (cffi:defcfun ("gsl_sf_bessel_J0" bessel-j0) :double
    "Return J0(X), the regular cylindrical Bessel function of order zero, by GSL."
    (x :double))
BESSEL-J0

* (bessel-j0 0d0)
1.0d0

* (bessel-j0 5d0)
-0.17759677131433826d0

* (bessel-j0 2.404825557695773d0)
-4.163336342344337d-17

* (bessel-j0 5)
;; Error (TYPE-ERROR): The value 5 is not of type DOUBLE-FLOAT
```

`gsl-config` reported version 2.7.1, and its `--cflags` named the directory to look for headers in, after the two characters `-I` of the compiler flag.  The header declares both forms of the function: `gsl_sf_bessel_J0` returns its answer, and `gsl_sf_bessel_J0_e` returns a status and writes its answer, with an error estimate, into a structure you pass it, which Exercise 2.28.3 takes up.

`cffi:defcfun` took two names this time, in a list: the C name, `"gsl_sf_bessel_J0"`, and the Lisp name to give it, `bessel-j0`, since CFFI's own translation of the C name would have been `gsl-sf-bessel-j0`.  J0(0) is exactly 1, J0(5) is about -0.178, and 2.404825557695773 is the first zero of J0, to the precision of a double-float, so the result there is almost zero but not quite, as it should be: the true zero lies between two double-floats.

The last call passed an integer where the declaration said `:double`, and CFFI refused it, with a type error, rather than converting it: a binding converts what its declarations say and no more.  A Lisp wrapper that accepts any real number and converts it before calling C is part of a binding's job, and Exercise 2.28.7 writes them.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-00-ffi/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-02-header/">Next &raquo;</a><li>
</ul>
