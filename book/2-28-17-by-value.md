<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Structures by Value</li>
</ol>

## Extra Credit Exercise 2.28.17

# Structures by Value


Every structure the binding has passed so far has gone by pointer, which is how most C libraries pass them, and which CFFI's own calls handle with nothing more than an address.  GSL's complex numbers are different: `gsl_complex` is a structure of two `double`s, declared as an array of two, and its functions take and return it *by value*, the whole structure, as C does with a number.  How a structure is passed by value depends on each platform's calling convention, which may put its fields in registers, split it between registers and the stack, or pass it through a hidden pointer, according to rules that differ for every processor and operating system.  CFFI leaves that to `libffi`, a C library that knows each platform's rules, through the separate system `cffi-libffi`.  Without it, CFFI refuses a structure by value, rather than guess.

The structure here is described with two named `double` fields in place of an array of two, which is the same 16 octets in the same order; on x86-64 and ARM64, the calling conventions also treat a structure of two `double`s and a structure holding an array of two the same way, which is worth checking for any other platform you build for.  CFFI converts a structure passed by value to and from a property list by default, which works, but Lisp has complex numbers of its own, and a binding should use them.  Giving the structure a `:class` lets methods on CFFI's generic functions `translate-from-foreign` and `translate-into-foreign-memory` convert it to and from a Lisp complex instead.

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(cffi:defcstruct complex-double
  (real :double)
  (imaginary :double))

(cffi:foreign-type-size '(:struct complex-double))

(cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
  "Return the principal square root of Z, by GSL."
  (z (:struct complex-double)))

(complex-sqrt '(real -4d0 imaginary 0d0))

(ql:quickload "cffi-libffi" :silent t)

(cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
  "Return the principal square root of Z, by GSL."
  (z (:struct complex-double)))

(complex-sqrt '(real -4d0 imaginary 0d0))

(cffi:defcstruct (complex-double :class complex-double-type)
  (real :double)
  (imaginary :double))

(defmethod cffi:translate-from-foreign (pointer (type complex-double-type))
  (cffi:with-foreign-slots ((real imaginary) pointer (:struct complex-double))
    (complex real imaginary)))

(defmethod cffi:translate-into-foreign-memory (value (type complex-double-type) pointer)
  (cffi:with-foreign-slots ((real imaginary) pointer (:struct complex-double))
    (setf real (float (realpart value) 1d0)
          imaginary (float (imagpart value) 1d0))))

(cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
  "Return the principal square root of Z, by GSL."
  (z (:struct complex-double)))

(cffi:defcfun ("gsl_complex_log" complex-log) (:struct complex-double)
  "Return the principal logarithm of Z, by GSL."
  (z (:struct complex-double)))

(complex-sqrt -4)

(sqrt -4d0)

(complex-log -1)

(log -1d0)

(complex-sqrt #C(3 4))
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (cffi:defcstruct complex-double
    (real :double)
    (imaginary :double))
(:STRUCT COMPLEX-DOUBLE)

* (cffi:foreign-type-size '(:struct complex-double))
16

* (cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
    "Return the principal square root of Z, by GSL."
    (z (:struct complex-double)))
COMPLEX-SQRT

* (complex-sqrt '(real -4d0 imaginary 0d0))
;; Error (PROGRAM-ERROR): Execution of a form compiled with errors. Form: (CFFI:FOREIGN-FUNCALL ("gsl_complex_sqrt" :CONVENTION :CDECL :LIBRARY :DEFAULT) (:STRUCT COMPLEX-DOUBLE) Z (:STRUCT COMPLEX-DOUBLE)) Compile-time error: during macroexpansion of (CFFI:FOREIGN-FUNCALL ("gsl_complex_sqrt" :CONVENTION :CDECL ...) (:STRUCT COMPLEX-DOUBLE) ...). Use *BREAK-ON-SIGNALS* to intercept. Unable to call structures by value without cffi-libffi loaded.

* (ql:quickload "cffi-libffi" :silent t)
("cffi-libffi")

* (cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
    "Return the principal square root of Z, by GSL."
    (z (:struct complex-double)))
COMPLEX-SQRT

* (complex-sqrt '(real -4d0 imaginary 0d0))
(IMAGINARY 2.0d0 REAL 0.0d0)

* (cffi:defcstruct (complex-double :class complex-double-type)
    (real :double)
    (imaginary :double))
(:STRUCT COMPLEX-DOUBLE)

* (defmethod cffi:translate-from-foreign (pointer (type complex-double-type))
    (cffi:with-foreign-slots ((real imaginary) pointer (:struct complex-double))
      (complex real imaginary)))
#<STANDARD-METHOD CFFI:TRANSLATE-FROM-FOREIGN (T COMPLEX-DOUBLE-TYPE) {12036FC803}>

* (defmethod cffi:translate-into-foreign-memory (value (type complex-double-type) pointer)
    (cffi:with-foreign-slots ((real imaginary) pointer (:struct complex-double))
      (setf real (float (realpart value) 1d0)
            imaginary (float (imagpart value) 1d0))))
#<STANDARD-METHOD CFFI:TRANSLATE-INTO-FOREIGN-MEMORY (T COMPLEX-DOUBLE-TYPE T) {1203746AA3}>

* (cffi:defcfun ("gsl_complex_sqrt" complex-sqrt) (:struct complex-double)
    "Return the principal square root of Z, by GSL."
    (z (:struct complex-double)))
COMPLEX-SQRT

* (cffi:defcfun ("gsl_complex_log" complex-log) (:struct complex-double)
    "Return the principal logarithm of Z, by GSL."
    (z (:struct complex-double)))
COMPLEX-LOG

* (complex-sqrt -4)
#C(0.0d0 2.0d0)

* (sqrt -4d0)
#C(0.0d0 2.0d0)

* (complex-log -1)
#C(0.0d0 3.141592653589793d0)

* (log -1d0)
#C(0.0d0 3.141592653589793d0)

* (complex-sqrt #C(3 4))
#C(2.0d0 1.0d0)
```

The first `defcfun` was accepted, but calling it failed, in the way Exercise 2.28.14 showed: CFFI's expansion of the call refused a structure by value without `cffi-libffi`, at macroexpansion time, and SBCL compiled that refusal into the function, to signal when it ran.  The message, at its end, says why.  With it loaded, the same definition works, and the square root of -4 came back as a property list, with 2 as its imaginary part.

Redefined with a class, the structure converts to and from Lisp's complex numbers, in both directions, and the functions read as Lisp's own do: the square root of -4 is 2i, the logarithm of -1 is πi, and the square root of 3 + 4i is 2 + i, each the same principal value Lisp's own `sqrt` and `log` return.  Lisp printed its own answers as complex double-floats too, since it was given double-floats, and agreed with GSL to the last digit.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-16-pendulum/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-18-generating/">Next &raquo;</a><li>
</ul>
