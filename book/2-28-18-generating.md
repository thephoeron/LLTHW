<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Generating Bindings</li>
</ol>

## Extra Credit Exercise 2.28.18

# Generating Bindings


GSL has hundreds of special functions, and most of them have the same shape: an `_e` function of a `double` named `x`, writing a `gsl_sf_result`.  Writing each of their `gsl-call`s by hand would be the least interesting part of the binding, and the most likely to have a typo in it; reading them out of the headers is a job for a program, and a short one, since the declarations follow a pattern a regular expression can match.  The program writes Lisp forms, `defun`s around `gsl-call`, which can be evaluated, or printed into a file, reviewed, and loaded like the rest of the binding.  Each Lisp name comes from the C name, with GSL's prefix and its `_e` taken away, and its underscores made hyphens.

### In the REPL

```lisp
(ql:quickload '("little-gsl" "cl-ppcre") :silent t)

(use-package :little-gsl)

(defparameter *gsl-include*
  (let ((flags (uiop:run-program '("gsl-config" "--cflags") :output '(:string :stripped t))))
    (uiop:ensure-directory-pathname (subseq flags 2)))
  "The directory GSL's headers are installed under, from gsl-config.")

(defparameter *one-double-pattern*
  "(?m)^int\\s+(gsl_sf_\\w+)_e\\s*\\(\\s*(?:const\\s+)?double\\s+x\\s*,\\s*gsl_sf_result\\s*\\*\\s*result\\s*\\)\\s*;"
  "A regular expression matching a special function's declaration whose only argument is a double named x.")

(defun one-double-functions (header)
  "Return the C names, without _e, of HEADER's special functions of one double."
  (let ((text (uiop:read-file-string (merge-pathnames header *gsl-include*)))
        (names '()))
    (cl-ppcre:do-register-groups (name) (*one-double-pattern* text)
      (push name names))
    (nreverse names)))

(defun lisp-name (c-name)
  "Return the Lisp name, as a string, for the GSL special function C-NAME."
  (string-upcase (substitute #\- #\_ (subseq c-name (length "gsl_sf_")))))

(defun binding-form (c-name)
  "Return a DEFUN form for the GSL special function C-NAME, of one double."
  `(defun ,(intern (lisp-name c-name)) (x)
     ,(format nil "Return ~A(X), and an estimate of its absolute error, by GSL." c-name)
     (gsl-call ,(format nil "~A_e" c-name) :status (:double x) (:out :sf-result))))

(defparameter *bessel* (one-double-functions "gsl/gsl_sf_bessel.h"))

(length *bessel*)

(subseq *bessel* 0 6)

(binding-form (first *bessel*))

(length (remove-duplicates (mapcar #'lisp-name *bessel*) :test #'string=))

(remove-if-not (lambda (c-name) (string= (lisp-name c-name) "BESSEL-J0")) *bessel*)

(defun lisp-name (c-name)
  "Return the Lisp name, as a string, for the GSL special function C-NAME, naming GSL's spherical Bessel functions, whose letters are lower case, as such."
  (string-upcase (substitute #\- #\_ (cl-ppcre:regex-replace "^bessel_(?=[a-z])" (subseq c-name (length "gsl_sf_"))
                                                          "spherical_bessel_"))))

(length (remove-duplicates (mapcar #'lisp-name *bessel*) :test #'string=))

(mapc (lambda (c-name) (eval (binding-form c-name))) *bessel*)

(list (bessel-j1 1) (spherical-bessel-j1 1) (bessel-y0 1) (spherical-bessel-y0 1))

(defparameter *all* (loop for path in (directory (merge-pathnames "gsl/gsl_sf_*.h" *gsl-include*))
                          append (one-double-functions path)))

(length *all*)

(length (remove-duplicates (mapcar #'lisp-name *all*) :test #'string=))
```

### What You Should See

```lisp
* (ql:quickload '("little-gsl" "cl-ppcre") :silent t)
("little-gsl" "cl-ppcre")

* (use-package :little-gsl)
T

* (defparameter *gsl-include*
    (let ((flags (uiop:run-program '("gsl-config" "--cflags") :output '(:string :stripped t))))
      (uiop:ensure-directory-pathname (subseq flags 2)))
    "The directory GSL's headers are installed under, from gsl-config.")
*GSL-INCLUDE*

* (defparameter *one-double-pattern*
    "(?m)^int\\s+(gsl_sf_\\w+)_e\\s*\\(\\s*(?:const\\s+)?double\\s+x\\s*,\\s*gsl_sf_result\\s*\\*\\s*result\\s*\\)\\s*;"
    "A regular expression matching a special function's declaration whose only argument is a double named x.")
*ONE-DOUBLE-PATTERN*

* (defun one-double-functions (header)
    "Return the C names, without _e, of HEADER's special functions of one double."
    (let ((text (uiop:read-file-string (merge-pathnames header *gsl-include*)))
          (names '()))
      (cl-ppcre:do-register-groups (name) (*one-double-pattern* text)
        (push name names))
      (nreverse names)))
ONE-DOUBLE-FUNCTIONS

* (defun lisp-name (c-name)
    "Return the Lisp name, as a string, for the GSL special function C-NAME."
    (string-upcase (substitute #\- #\_ (subseq c-name (length "gsl_sf_")))))
LISP-NAME

* (defun binding-form (c-name)
    "Return a DEFUN form for the GSL special function C-NAME, of one double."
    `(defun ,(intern (lisp-name c-name)) (x)
       ,(format nil "Return ~A(X), and an estimate of its absolute error, by GSL." c-name)
       (gsl-call ,(format nil "~A_e" c-name) :status (:double x) (:out :sf-result))))
BINDING-FORM

* (defparameter *bessel* (one-double-functions "gsl/gsl_sf_bessel.h"))
*BESSEL*

* (length *bessel*)
24

* (subseq *bessel* 0 6)
("gsl_sf_bessel_J0" "gsl_sf_bessel_J1" "gsl_sf_bessel_Y0" "gsl_sf_bessel_Y1"
 "gsl_sf_bessel_I0" "gsl_sf_bessel_I1")

* (binding-form (first *bessel*))
(DEFUN BESSEL-J0 (X)
  "Return gsl_sf_bessel_J0(X), and an estimate of its absolute error, by GSL."
  (GSL-CALL "gsl_sf_bessel_J0_e" :STATUS (:DOUBLE X) (:OUT :SF-RESULT)))

* (length (remove-duplicates (mapcar #'lisp-name *bessel*) :test #'string=))
16

* (remove-if-not (lambda (c-name) (string= (lisp-name c-name) "BESSEL-J0")) *bessel*)
("gsl_sf_bessel_J0" "gsl_sf_bessel_j0")

* (defun lisp-name (c-name)
    "Return the Lisp name, as a string, for the GSL special function C-NAME, naming GSL's spherical Bessel functions, whose letters are lower case, as such."
    (string-upcase (substitute #\- #\_ (cl-ppcre:regex-replace "^bessel_(?=[a-z])" (subseq c-name (length "gsl_sf_"))
                                                            "spherical_bessel_"))))
LISP-NAME

* (length (remove-duplicates (mapcar #'lisp-name *bessel*) :test #'string=))
24

* (mapc (lambda (c-name) (eval (binding-form c-name))) *bessel*)
("gsl_sf_bessel_J0" "gsl_sf_bessel_J1" "gsl_sf_bessel_Y0" "gsl_sf_bessel_Y1"
 "gsl_sf_bessel_I0" "gsl_sf_bessel_I1" "gsl_sf_bessel_I0_scaled"
 "gsl_sf_bessel_I1_scaled" "gsl_sf_bessel_K0" "gsl_sf_bessel_K1"
 "gsl_sf_bessel_K0_scaled" "gsl_sf_bessel_K1_scaled" "gsl_sf_bessel_j0"
 "gsl_sf_bessel_j1" "gsl_sf_bessel_j2" "gsl_sf_bessel_y0" "gsl_sf_bessel_y1"
 "gsl_sf_bessel_y2" "gsl_sf_bessel_i0_scaled" "gsl_sf_bessel_i1_scaled"
 "gsl_sf_bessel_i2_scaled" "gsl_sf_bessel_k0_scaled" "gsl_sf_bessel_k1_scaled"
 "gsl_sf_bessel_k2_scaled")

* (list (bessel-j1 1) (spherical-bessel-j1 1) (bessel-y0 1) (spherical-bessel-y0 1))
(0.4400505857449335d0 0.30116867893975674d0 0.08825696421567691d0
 -0.5403023058681398d0)

* (defparameter *all* (loop for path in (directory (merge-pathnames "gsl/gsl_sf_*.h" *gsl-include*))
                            append (one-double-functions path)))
*ALL*

* (length *all*)
92

* (length (remove-duplicates (mapcar #'lisp-name *all*) :test #'string=))
92
```

The Bessel header alone has two dozen functions of one `double` with an error estimate, and the first generated form is the `defun` you'd have written by hand, documented with the C name it calls.  But the 24 C names made only 16 Lisp names.  C's names are case-sensitive, and GSL uses that: `gsl_sf_bessel_J0` is the cylindrical Bessel function J0, and `gsl_sf_bessel_j0`, with a lower-case *j*, is the spherical Bessel function j0, a different function altogether.  The Lisp reader upcases what you type, so both became `BESSEL-J0`, and evaluating the forms in order would have defined each name twice, the spherical function silently replacing the cylindrical one.  A generator has to know the library's naming conventions, or at least check that its names don't collide, and this one now knows GSL's: a lower-case letter after `bessel_` means a spherical function, and its Lisp name says so.

With 24 names for 24 functions, evaluating the forms bound every one of them, each checked by `gsl-call` as it was expanded, so a declaration the pattern misread would have been caught then.  J1(1) and j1(1), and Y0(1) and y0(1), are four different numbers, as they should be.  Across all of GSL's special-function headers, the same pattern finds 92 functions, with 92 different Lisp names.

A regular expression only sees text, though, and only the declarations it was written for: it can't follow a `typedef`, expand a macro, or see a declaration split differently across lines.  Tools that bind whole libraries use a C compiler's own parser instead.  `c2ffi`, a program built on Clang, reads a header the way the compiler does and writes out every declaration in it as data, and `cl-autowrap` and `claw`, both in Quicklisp, turn that into CFFI definitions, for a library of any size, which you then wrap by hand, as Exercise 2.28.7 did, where a Lisp interface needs more than the C one gives.  They need `c2ffi` built against your Clang, which is more setup than this chapter can assume.  SWIG, a generator of bindings for many languages from C and C++ headers, once had a CFFI module, but has since disabled it, which leaves the Clang-based tools as the way to generate a large binding today, and hand-written ones like this chapter's as the way to write a careful one.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-17-by-value/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-00-packaging-libs/">Next &raquo;</a><li>
</ul>
