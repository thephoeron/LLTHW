<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Grovelling, and a System</li>
</ol>

## Exercise 2.28.4

# Grovelling, and a System


Exercise 2.28.3 described `gsl_sf_result` to CFFI by hand, from reading its header, and trusted that the C compiler lays it out the same way.  For two `double`s that's a safe guess, but structures with mixed types, padding, or fields that differ by platform aren't, and neither are the values of constants, which a header can define in terms of other headers, or differently on each system.  *Grovelling* takes the guesswork out: `cffi-grovel` writes a small C program that includes the library's headers and prints what it needs to know, the values of constants and the size and offset of every structure field, compiles it with your C compiler, runs it, and turns the output into CFFI definitions.  The binding then describes the library as this system's compiler sees it, on every system it's built on.

A grovel file is written in the grovel language: `include` names the headers, `constant` reads a constant, and `cstruct` describes a structure, naming its C type and each field's C name and CFFI type.  ASDF runs the grovel file as one of a system's components, `:cffi-grovel-file`, once `cffi-grovel` is loaded by `:defsystem-depends-on`, so the binding becomes a system here, with its package, its libraries, and its grovel file, in that order.  If your compiler can't find GSL's headers, as with Homebrew on Apple silicon, a `(cc-flags "-I/opt/homebrew/include")` form before the `include` adds the directory `gsl-config --cflags` names.

The grovel file asks for four constants: GSL's version, the precision mode its elliptic integrals take, and `GSL_EDOM`, the domain error of Exercise 2.28.3.

Create `little-gsl.asd`:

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
               (:cffi-grovel-file "grovel")))
```

Create `grovel.lisp`:

```lisp
(in-package :little-gsl)

(include "gsl/gsl_version.h" "gsl/gsl_mode.h" "gsl/gsl_errno.h" "gsl/gsl_sf_result.h")

(constant (+major-version+ "GSL_MAJOR_VERSION"))

(constant (+minor-version+ "GSL_MINOR_VERSION"))

(constant (+prec-double+ "GSL_PREC_DOUBLE"))

(constant (+edom+ "GSL_EDOM"))

(cstruct sf-result "gsl_sf_result"
  (val "val" :type :double)
  (err "err" :type :double))
```

### In the REPL

```lisp
(asdf:load-asd (merge-pathnames "gsl/little-gsl.asd" (user-homedir-pathname)))

(let ((warnings '()))
  (handler-bind ((warning (lambda (warning)
                            (push (princ-to-string warning) warnings)
                            (muffle-warning warning))))
    (ql:quickload "little-gsl" :silent t))
  (nreverse warnings))

(list little-gsl::+major-version+ little-gsl::+minor-version+ little-gsl::+prec-double+)

(cffi:foreign-type-size '(:struct little-gsl::sf-result))

(cffi:foreign-slot-offset '(:struct little-gsl::sf-result) 'little-gsl::err)

(boundp 'little-gsl::+edom+)
```

### What You Should See

```lisp
* (asdf:load-asd (merge-pathnames "gsl/little-gsl.asd" (user-homedir-pathname)))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {1206D8A613}>

* (let ((warnings '()))
    (handler-bind ((warning (lambda (warning)
                              (push (princ-to-string warning) warnings)
                              (muffle-warning warning))))
      (ql:quickload "little-gsl" :silent t))
    (nreverse warnings))
; cc -o /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel-tmpF7AV3V1U.o -c -g -Wall -Wundef -Wsign-compare -Wpointer-arith -O3 -D_LARGEFILE_SOURCE -D_LARGEFILE64_SOURCE -D_FILE_OFFSET_BITS=64 -Wunused-parameter -fno-omit-frame-pointer -momit-leaf-frame-pointer -fPIC -I/home/you/quicklisp/dists/quicklisp/software/cffi-20261129-git/ /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel.c
; cc -o /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel-tmp3U86WM3C -g -Wl,--export-dynamic /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel.o
; /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel /home/you/.cache/common-lisp/sbcl-2.6.11-linux-x64/home/you/gsl/grovel__grovel.grovel-tmp.lisp
NIL

* (list little-gsl::+major-version+ little-gsl::+minor-version+ little-gsl::+prec-double+)
(2 7 0)

* (cffi:foreign-type-size '(:struct little-gsl::sf-result))
16

* (cffi:foreign-slot-offset '(:struct little-gsl::sf-result) 'little-gsl::err)
8

* (boundp 'little-gsl::+edom+)
NIL
```

The system loaded, compiling and running a C program on the way: the groveller printed the three commands it ran, compiling its C program, linking it, and running it to write out the Lisp definitions, in a cache directory of ASDF's, where you can read the C it wrote if you're curious.  Three of the four constants came through: GSL 2.7, and double precision is mode 0.  The structure is 16 octets with `err` at offset 8, just as Exercise 2.28.3 guessed, but now the compiler has said so.

`GSL_EDOM` didn't come through: the groveller warned that it was missing, and defined nothing.  It isn't missing from the header, though; it's defined differently.  `constant` reads *preprocessor macros*, names defined with `#define`, and checks that each is defined with `#ifdef` before reading it, but GSL's error codes are members of a C `enum`, which the preprocessor never sees.  The groveller's warning is worth reading for that reason: a constant that isn't there is how a binding finds out that a header isn't what it looked like.  The next exercise grovels the enumeration as one.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-03-status/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-05-enums/">Next &raquo;</a><li>
</ul>
