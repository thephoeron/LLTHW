<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Dragoman: A Language for GSL Calls</li>
</ol>

## Exercise 2.28.13

# Dragoman: A Language for GSL Calls


Every function in the binding so far has been written the same way: a `defcfun` for the foreign function, with its types; a `with-foreign-object` for each result GSL writes through a pointer; a call; `check-status` on the status; and `mem-ref` or `foreign-slot-value` to read each result back.  For a binding to a library of over a thousand functions, the pattern is the binding, and the pattern is worth a language of its own, as GSL's calls are described in GSL's manual: a function's name, what it returns, and each argument, with the ones it writes into marked as outputs.

Dragoman is that language, and `gsl-call` is a form in it that makes one call:

```lisp
(gsl-call "gsl_poly_solve_quadratic" :int (:double a) (:double b) (:double c) (:out :double) (:out :double))
```

* The first part is the C function's name, as GSL's manual and headers give it.
* The second is what it returns: `:status` for the status codes of the `_e` functions, which `gsl-call` checks, signalling a `gsl-error` for anything but success; or `:double`, `:int` or `:void`, which it returns as they are.
* Each argument after that is an input, a type and a Lisp form, `(:double x)`, whose value is converted for C, so `:double` takes any real number; or an output, `(:out type)`, which `gsl-call` allocates, passes as a pointer, and reads back after the call.  An output of type `:sf-result` returns two values, the result's value and its error estimate.
* The call returns the function's own value, unless it's a status or nothing, followed by its outputs, in order, as multiple values.

It isn't a definer: it defines nothing, and expands into a call, with `cffi:foreign-funcall`, which calls a foreign function by name without a `defcfun`, given the types of its arguments and result.  A wrapper that wants a name for a call can still be an ordinary `defun` around a `gsl-call`.  And because every call goes through it, it's where the binding's per-thread care belongs, too: it binds `*last-error*` around the call, so the reason a call's error carries is always its own, in its own thread.

Create `language.lisp`:

```lisp
(in-package :little-gsl)

(defparameter *input-types* '(:double :int :unsigned-int :size :pointer)
  "The types of GSL-CALL's input arguments.")

(defparameter *output-types* '(:double :int :size :sf-result)
  "The types of GSL-CALL's output arguments.")

(defparameter *return-types* '(:status :double :int :void)
  "The types GSL-CALL's functions can return.")

(defun output-type-p (argument)
  "Return true if ARGUMENT, one of GSL-CALL's arguments, is an output."
  (eq (first argument) :out))

(defun foreign-type (type)
  "Return the CFFI type an output of TYPE is allocated as."
  (if (eq type :sf-result) '(:struct sf-result) type))

(defun input-form (type form)
  "Return a form converting the value of FORM to the Lisp type CFFI expects for TYPE."
  (if (eq type :double) `(float ,form 1d0) form))

(defun output-forms (type pointer)
  "Return the forms reading an output of TYPE back from POINTER."
  (if (eq type :sf-result)
      `((cffi:foreign-slot-value ,pointer '(:struct sf-result) 'val)
        (cffi:foreign-slot-value ,pointer '(:struct sf-result) 'err))
      `((cffi:mem-ref ,pointer ,type))))

(defmacro gsl-call (name returns &rest arguments)
  "Call the GSL function NAME, which RETURNS :STATUS, :DOUBLE, :INT or :VOID, with ARGUMENTS, each (TYPE FORM) or (:OUT TYPE); return its value and its outputs."
  (let* ((pointers (loop for argument in arguments
                         collect (and (output-type-p argument) (gensym "OUTPUT"))))
         (value (gensym "VALUE"))
         (call `(cffi:foreign-funcall ,name
                                      ,@(loop for argument in arguments
                                              for pointer in pointers
                                              append (if pointer
                                                         `(:pointer ,pointer)
                                                         `(,(first argument) ,(input-form (first argument) (second argument)))))
                                      ,(case returns (:status 'status) (t returns))))
         (outputs (loop for argument in arguments
                        for pointer in pointers
                        when pointer
                          append (output-forms (second argument) pointer))))
    `(let ((*last-error* nil))
       (cffi:with-foreign-objects ,(loop for argument in arguments
                                         for pointer in pointers
                                         when pointer
                                           collect `(,pointer ',(foreign-type (second argument))))
         (let ((,value ,call))
           (declare (ignorable ,value))
           ,@(when (eq returns :status) `((check-status ,value)))
           (values ,@(when (member returns '(:double :int)) (list value)) ,@outputs))))))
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
               (:file "integration")
               (:file "language")))
```

Add to the exports in `package.lisp`:

```lisp
#:gsl-call
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(use-package :little-gsl)

(gsl-call "gsl_sf_bessel_Jn_e" :status (:int 2) (:double 5) (:out :sf-result))

(gsl-call "gsl_sf_airy_Ai_e" :status (:double 1) (:unsigned-int little-gsl::+prec-double+) (:out :sf-result))

(gsl-call "gsl_poly_solve_quadratic" :int (:double 1) (:double -3) (:double 2) (:out :double) (:out :double))

(gsl-call "gsl_poly_solve_quadratic" :int (:double 1) (:double 0) (:double 1) (:out :double) (:out :double))

(gsl-call "gsl_sf_hypot" :double (:double 3) (:double 4))

(gsl-call "gsl_sf_lngamma_e" :status (:double -2) (:out :sf-result))

(defun bessel-jn (n x)
  "Return Jn(X), the regular cylindrical Bessel function of order N, and an estimate of its absolute error."
  (gsl-call "gsl_sf_bessel_Jn_e" :status (:int n) (:double x) (:out :sf-result)))

(bessel-jn 0 5)

(macroexpand-1 '(gsl-call "gsl_sf_bessel_Jn_e" :status (:int n) (:double x) (:out :sf-result)))
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (use-package :little-gsl)
T

* (gsl-call "gsl_sf_bessel_Jn_e" :status (:int 2) (:double 5) (:out :sf-result))
0.04656511627775219d0
3.5335047851698513d-17

* (gsl-call "gsl_sf_airy_Ai_e" :status (:double 1) (:unsigned-int little-gsl::+prec-double+) (:out :sf-result))
0.13529241631288141d0
5.615177436830028d-17

* (gsl-call "gsl_poly_solve_quadratic" :int (:double 1) (:double -3) (:double 2) (:out :double) (:out :double))
2
1.0d0
2.0d0

* (gsl-call "gsl_poly_solve_quadratic" :int (:double 1) (:double 0) (:double 1) (:out :double) (:out :double))
0
3.511581775d-315
9.377d-321

* (gsl-call "gsl_sf_hypot" :double (:double 3) (:double 4))
5.0d0

* (gsl-call "gsl_sf_lngamma_e" :status (:double -2) (:out :sf-result))
;; Error (ERROR): GSL error :EDOM: error (gamma.c:769)

* (defun bessel-jn (n x)
    "Return Jn(X), the regular cylindrical Bessel function of order N, and an estimate of its absolute error."
    (gsl-call "gsl_sf_bessel_Jn_e" :status (:int n) (:double x) (:out :sf-result)))
BESSEL-JN

* (bessel-jn 0 5)
-0.17759677131433826d0
1.9302109579684196d-16

* (macroexpand-1 '(gsl-call "gsl_sf_bessel_Jn_e" :status (:int n) (:double x) (:out :sf-result)))
(LET ((LITTLE-GSL::*LAST-ERROR* NIL))
  (CFFI:WITH-FOREIGN-OBJECTS ((#:OUTPUT919 '(:STRUCT LITTLE-GSL::SF-RESULT)))
    (LET ((#:VALUE920
           (CFFI:FOREIGN-FUNCALL "gsl_sf_bessel_Jn_e" :INT N :DOUBLE
                                 (FLOAT X 1.0d0) :POINTER #:OUTPUT919
                                 LITTLE-GSL::STATUS)))
      (DECLARE (IGNORABLE #:VALUE920))
      (LITTLE-GSL::CHECK-STATUS #:VALUE920)
      (VALUES
       (CFFI:FOREIGN-SLOT-VALUE #:OUTPUT919 '(:STRUCT LITTLE-GSL::SF-RESULT)
                                'LITTLE-GSL::VAL)
       (CFFI:FOREIGN-SLOT-VALUE #:OUTPUT919 '(:STRUCT LITTLE-GSL::SF-RESULT)
                                'LITTLE-GSL::ERR)))))
T
```

Each call is one form, read the way GSL's manual describes the function: J2(5), with its error estimate, and the Airy function Ai(1), which takes a precision mode, both as two values.  `gsl_poly_solve_quadratic` returns the number of real roots it found, and writes them into its two outputs: x² - 3x + 2 has two, 1 and 2, and x² + 1 has none, so its outputs are whatever was in the memory `gsl-call` allocated for them, which GSL never wrote, and which mean nothing; a function's own documentation says which outputs it writes, and when.  `gsl_sf_hypot` returns a `double` and has no outputs at all.

The gamma function's pole at -2 came back as a `gsl-error`, with its reason, through the same `check-status` as every other call.  `bessel-jn` is a wrapper in one line, an ordinary `defun`, and agrees with `bessel-j0` at order 0.

The expansion shows what the language saves you writing: a fresh binding of `*last-error*`, an output allocated on the stack, the call by name with every type spelled out, the status checked, and two slots read back.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-12-resources/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-14-checking/">Next &raquo;</a><li>
</ul>
