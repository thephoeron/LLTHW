<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Errors as Conditions</li>
</ol>

## Exercise 2.28.6

# Errors as Conditions


GSL's error handler is a C function pointer, and CFFI's callbacks, from Exercise 2.27.5, are C function pointers to Lisp code, so the handler can be written in Lisp.  GSL calls it with a reason, a source file, a line, and the error code, before it returns the code to your call.

The handler shouldn't signal a Lisp error itself, though, tempting as it is.  Signalling an error that a handler outside the call takes would unwind the Lisp stack straight through GSL's C frames, which SBCL can do, but the C code between the handler and your call would never finish: whatever it meant to free, or reset, after its error, it wouldn't.  So the handler only records what it was told, in a special variable, and returns to GSL as C expects; once GSL has returned to Lisp, with its status, `check-status` turns the status and the recorded reason into a condition, `gsl-error`.  The handler is installed when the binding loads, so that no GSL call can ever reach GSL's default handler and its `abort`.

Create `errors.lisp`:

```lisp
(in-package :little-gsl)

(define-condition gsl-error (error)
  ((status :initarg :status :reader gsl-error-status
           :documentation "The keyword naming GSL's error code.")
   (reason :initarg :reason :initform nil :reader gsl-error-reason
           :documentation "GSL's explanation of the error, or NIL if it gave none.")
   (place :initarg :place :initform nil :reader gsl-error-place
          :documentation "The file and line in GSL's source the error came from, or NIL."))
  (:report (lambda (condition stream)
             (format stream "GSL error ~S~@[: ~A~]~@[ (~A)~]"
                     (gsl-error-status condition)
                     (gsl-error-reason condition)
                     (gsl-error-place condition))))
  (:documentation "An error GSL reported, by its status code and its error handler."))

(defvar *last-error* nil
  "The reason and place of the last error GSL's handler was given, or NIL.")

(cffi:defcallback error-handler :void ((reason :string) (file :string) (line :int) (code :int))
  (declare (ignore code))
  (setf *last-error* (list reason (format nil "~A:~D" file line))))

(cffi:defcfun ("gsl_set_error_handler" %set-error-handler) :pointer
  "Install HANDLER as GSL's error handler, and return the handler it replaces."
  (handler :pointer))

(%set-error-handler (cffi:callback error-handler))

(defun check-status (status)
  "Return T if STATUS is :SUCCESS, or else signal a GSL-ERROR with the reason GSL last gave."
  (if (eq status :success)
      t
      (destructuring-bind (&optional reason place) (shiftf *last-error* nil)
        (error 'gsl-error :status status :reason reason :place place))))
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
               (:file "errors")))
```

Add to the exports in `package.lisp`:

```lisp
#:gsl-error #:gsl-error-status #:gsl-error-reason #:gsl-error-place
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(cffi:defcfun ("gsl_sf_lngamma_e" lngamma-e) little-gsl::status
  "Compute the logarithm of the gamma function at X into RESULT, and return GSL's status."
  (x :double)
  (result (:pointer (:struct little-gsl::sf-result))))

(cffi:with-foreign-object (result '(:struct little-gsl::sf-result))
  (little-gsl::check-status (lngamma-e -1d0 result)))

(handler-case (cffi:with-foreign-object (result '(:struct little-gsl::sf-result))
                (little-gsl::check-status (lngamma-e -1d0 result)))
  (little-gsl:gsl-error (condition)
    (list (little-gsl:gsl-error-status condition)
          (little-gsl:gsl-error-reason condition)
          (little-gsl:gsl-error-place condition))))

little-gsl::*last-error*

(cffi:defcfun ("gsl_sf_lngamma" lngamma) :double
  "Return the logarithm of the gamma function at X."
  (x :double))

(lngamma -1d0)

little-gsl::*last-error*

(setf little-gsl::*last-error* nil)
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (cffi:defcfun ("gsl_sf_lngamma_e" lngamma-e) little-gsl::status
    "Compute the logarithm of the gamma function at X into RESULT, and return GSL's status."
    (x :double)
    (result (:pointer (:struct little-gsl::sf-result))))
LNGAMMA-E

* (cffi:with-foreign-object (result '(:struct little-gsl::sf-result))
    (little-gsl::check-status (lngamma-e -1d0 result)))
;; Error (ERROR): GSL error :EDOM: error (gamma.c:769)

* (handler-case (cffi:with-foreign-object (result '(:struct little-gsl::sf-result))
                  (little-gsl::check-status (lngamma-e -1d0 result)))
    (little-gsl:gsl-error (condition)
      (list (little-gsl:gsl-error-status condition)
            (little-gsl:gsl-error-reason condition)
            (little-gsl:gsl-error-place condition))))
(:EDOM "error" "gamma.c:769")

* little-gsl::*last-error*
NIL

* (cffi:defcfun ("gsl_sf_lngamma" lngamma) :double
    "Return the logarithm of the gamma function at X."
    (x :double))
LNGAMMA

* (lngamma -1d0)
0.0d0

* little-gsl::*last-error*
("gsl_sf_lngamma_e(x, &result)" "gamma.c:1654")

* (setf little-gsl::*last-error* nil)
NIL
```

The domain error is a Lisp error now, with GSL's code, its reason, and the file and line in GSL's source it came from, `gamma.c`, which is GSL's own business but useful when you report a bug to its authors.  The reason this time is only `error`, which is all `gamma.c` says at that line; most of GSL's reasons say more, as Exercise 2.28.10's will.  `check-status` took the recorded reason with `shiftf`, leaving `*last-error*` empty for the next error.

The plain function, `gsl_sf_lngamma`, can't return a status, so after calling the same handler, with a reason naming the `_e` function it calls, it returned a `double` anyway: 0.0, which is what its `_e` function left in the result, and which looks like an answer.  Nothing about it says it's wrong, and anything computed from it would be wrong too, quietly.  Its reason was left in `*last-error*` for nobody.  That's why this binding uses the `_e` functions wherever GSL has them; the last form cleared the reason by hand, so that a later error doesn't report this one's.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-05-enums/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-07-wrapping/">Next &raquo;</a><li>
</ul>
