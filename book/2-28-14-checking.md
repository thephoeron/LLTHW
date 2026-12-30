<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-28-00-ffi/">Extra Credit: Write a Foreign Function Interface</a></li>
  <li class="active">Checking at Macroexpansion Time</li>
</ol>

## Exercise 2.28.14

# Checking at Macroexpansion Time


A description written in a language can be checked before it runs, and `gsl-call`'s descriptions are worth checking: a misspelled function name, a type C doesn't have, or an output of a type the language can't read back, would otherwise turn up as an error from CFFI at best, and as a crash or a wrong answer at worst.  All of them can be found when the form is expanded, which is when the code is compiled, or typed at the REPL: a macro's expander is an ordinary Lisp function, and it can look at anything Lisp can, including whether the function it names exists.  The binding's libraries are loaded before any code that uses `gsl-call` is compiled, since the binding's system loads them first, so `cffi:foreign-symbol-pointer` can ask the running process whether `"gsl_sf_besel_J0_e"`, with one *s*, is a symbol any loaded library defines.

`check-gsl-call` checks a description, part by part, and signals a `gsl-call-error`, naming the form and what's wrong with it, at the first mistake it finds; `gsl-call` calls it before it expands.

Add to the end of `language.lisp`:

```lisp
(define-condition gsl-call-error (error)
  ((form :initarg :form :reader gsl-call-error-form
         :documentation "The GSL-CALL form with the mistake.")
   (problem :initarg :problem :reader gsl-call-error-problem
            :documentation "A description of the mistake."))
  (:report (lambda (condition stream)
             (format stream "~A~%in ~S" (gsl-call-error-problem condition) (gsl-call-error-form condition))))
  (:documentation "A mistake in a GSL-CALL form, found when it was expanded."))

(defun check-gsl-call (form)
  "Signal a GSL-CALL-ERROR if FORM, a GSL-CALL form, describes a call that can't be made."
  (flet ((fail (control &rest arguments)
           (error 'gsl-call-error :form form :problem (apply #'format nil control arguments))))
    (destructuring-bind (name returns &rest arguments) (rest form)
      (unless (and (stringp name) (plusp (length name))
                   (every (lambda (c) (or (alphanumericp c) (char= c #\_))) name))
        (fail "The function's name, ~S, isn't a C identifier." name))
      (unless (cffi:foreign-symbol-pointer name)
        (fail "No loaded library defines a function named ~S." name))
      (unless (member returns *return-types*)
        (fail "~S isn't a return type; use one of ~{~S~^, ~}." returns *return-types*))
      (dolist (argument arguments)
        (unless (and (consp argument) (= (length argument) 2))
          (fail "The argument ~S isn't (TYPE FORM) or (:OUT TYPE)." argument))
        (if (output-type-p argument)
            (unless (member (second argument) *output-types*)
              (fail "~S isn't an output type; use one of ~{~S~^, ~}." (second argument) *output-types*))
            (unless (member (first argument) *input-types*)
              (fail "~S isn't an input type; use one of ~{~S~^, ~}." (first argument) *input-types*)))))))
```

Replace `gsl-call` in `language.lisp` with:

```lisp
(defmacro gsl-call (&whole form name returns &rest arguments)
  "Call the GSL function NAME, which RETURNS :STATUS, :DOUBLE, :INT or :VOID, with ARGUMENTS, each (TYPE FORM) or (:OUT TYPE); return its value and its outputs."
  (check-gsl-call form)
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

Add to the exports in `package.lisp`:

```lisp
#:gsl-call-error #:gsl-call-error-form #:gsl-call-error-problem
```

### In the REPL

```lisp
(ql:quickload "little-gsl" :silent t)

(use-package :little-gsl)

(gsl-call "gsl_sf_bessel_J0_e" :status (:double 5) (:out :sf-result))

(macroexpand-1 '(gsl-call "gsl_sf_besel_J0_e" :status (:double 5) (:out :sf-result)))

(macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status (:float 5) (:out :sf-result)))

(macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status (:double 5) (:out :string)))

(macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :result (:double 5) (:out :sf-result)))

(macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status x (:out :sf-result)))

(macroexpand-1 '(gsl-call gsl_sf_bessel_J0_e :status (:double 5) (:out :sf-result)))

(handler-case (macroexpand-1 '(gsl-call "gsl_sf_besel_J0_e" :status (:double 5) (:out :sf-result)))
  (gsl-call-error (condition) (gsl-call-error-problem condition)))

(defun broken-bessel (x)
  "Return J0(X), by a misspelled name."
  (gsl-call "gsl_sf_besel_J0_e" :status (:double x) (:out :sf-result)))

(broken-bessel 5)
```

### What You Should See

```lisp
* (ql:quickload "little-gsl" :silent t)
("little-gsl")

* (use-package :little-gsl)
T

* (gsl-call "gsl_sf_bessel_J0_e" :status (:double 5) (:out :sf-result))
-0.17759677131433826d0
1.9302109579684196d-16

* (macroexpand-1 '(gsl-call "gsl_sf_besel_J0_e" :status (:double 5) (:out :sf-result)))
;; Error (ERROR): No loaded library defines a function named "gsl_sf_besel_J0_e". in (GSL-CALL "gsl_sf_besel_J0_e" :STATUS (:DOUBLE 5) (:OUT :SF-RESULT))

* (macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status (:float 5) (:out :sf-result)))
;; Error (ERROR): :FLOAT isn't an input type; use one of :DOUBLE, :INT, :UNSIGNED-INT, :SIZE, :POINTER. in (GSL-CALL "gsl_sf_bessel_J0_e" :STATUS (:FLOAT 5) (:OUT :SF-RESULT))

* (macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status (:double 5) (:out :string)))
;; Error (ERROR): :STRING isn't an output type; use one of :DOUBLE, :INT, :SIZE, :SF-RESULT. in (GSL-CALL "gsl_sf_bessel_J0_e" :STATUS (:DOUBLE 5) (:OUT :STRING))

* (macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :result (:double 5) (:out :sf-result)))
;; Error (ERROR): :RESULT isn't a return type; use one of :STATUS, :DOUBLE, :INT, :VOID. in (GSL-CALL "gsl_sf_bessel_J0_e" :RESULT (:DOUBLE 5) (:OUT :SF-RESULT))

* (macroexpand-1 '(gsl-call "gsl_sf_bessel_J0_e" :status x (:out :sf-result)))
;; Error (ERROR): The argument X isn't (TYPE FORM) or (:OUT TYPE). in (GSL-CALL "gsl_sf_bessel_J0_e" :STATUS X (:OUT :SF-RESULT))

* (macroexpand-1 '(gsl-call gsl_sf_bessel_J0_e :status (:double 5) (:out :sf-result)))
;; Error (ERROR): The function's name, GSL_SF_BESSEL_J0_E, isn't a C identifier. in (GSL-CALL GSL_SF_BESSEL_J0_E :STATUS (:DOUBLE 5) (:OUT :SF-RESULT))

* (handler-case (macroexpand-1 '(gsl-call "gsl_sf_besel_J0_e" :status (:double 5) (:out :sf-result)))
    (gsl-call-error (condition) (gsl-call-error-problem condition)))
"No loaded library defines a function named \"gsl_sf_besel_J0_e\"."

* (defun broken-bessel (x)
    "Return J0(X), by a misspelled name."
    (gsl-call "gsl_sf_besel_J0_e" :status (:double x) (:out :sf-result)))
BROKEN-BESSEL

* (broken-bessel 5)
;; Error (PROGRAM-ERROR): Execution of a form compiled with errors. Form: (GSL-CALL "gsl_sf_besel_J0_e" :STATUS (:DOUBLE X) (:OUT :SF-RESULT)) Compile-time error: during macroexpansion of (GSL-CALL "gsl_sf_besel_J0_e" :STATUS ...). Use *BREAK-ON-SIGNALS* to intercept. No loaded library defines a function named "gsl_sf_besel_J0_e". in (GSL-CALL "gsl_sf_besel_J0_e" :STATUS (:DOUBLE X) (:OUT :SF-RESULT))
```

The correct call still works, and each mistake was found at expansion, before anything was called, with a message saying what was wrong and the form it was wrong in: a misspelled function no library defines, `:float` where the language has `:double`, `:string` as an output, which C would write but `gsl-call` couldn't safely read back, `:result` for `:status`, an argument that's a bare variable, and the name as a symbol, which Lisp read as `GSL_SF_BESSEL_J0_E`, not a C identifier at all.

`broken-bessel` shows what SBCL does with a macro that signals an error while a function is being compiled: rather than stopping, the compiler reports the error as a compile-time problem, and compiles the form into code that signals an error when it runs, saying that it was compiled with errors and what the error was.  At the REPL, the definition printed its name as if nothing had happened, since its compiler warnings went to the REPL's error output; compiling a file, or loading a system, reports them, and ASDF treats them as a failed compilation.  Either way, the misspelling is caught where you wrote it, with your form in the message, not the first time someone calls the function.

<ul class="pager">
  <li class="previous"><a href="/book/2-28-13-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-28-15-testing/">Next &raquo;</a><li>
</ul>
