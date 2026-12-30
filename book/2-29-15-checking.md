<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Checking at Macroexpansion Time</li>
</ol>

## Exercise 2.29.15

# Checking at Macroexpansion Time


A release check that's written wrong fails when it runs, if it's lucky, with an error from deep inside a method: a misspelled `:verion` has no method, a `:files` given a symbol fails in `probe-file`, and some mistakes don't fail at all, like `(:files)` with no files, which checks nothing and passes.  All of them can be found when the form is expanded, before any check runs, because the language knows which checks exist and what each takes.

`check-release-checks` checks a `release-checks` form part by part, and signals a `release-checks-error`, naming the form and the mistake, for the first one it finds.  It knows the kinds of check by the methods on `check`, through the metaobject protocol, so a project that adds a kind of check with a method has it accepted by the checker too, without editing either.  It also asks ASDF whether the system exists, and refuses names of files outside the project, absolute or with `..`, since a release check looks inside the project, not around the computer.

Add to the end of `release.lisp`:

```lisp
(define-condition release-checks-error (error)
  ((form :initarg :form :reader release-checks-error-form
         :documentation "The RELEASE-CHECKS form with the mistake.")
   (problem :initarg :problem :reader release-checks-error-problem
            :documentation "A description of the mistake."))
  (:report (lambda (condition stream)
             (format stream "~A~%in ~S" (release-checks-error-problem condition) (release-checks-error-form condition))))
  (:documentation "A mistake in a RELEASE-CHECKS form, found when it was expanded."))

(defun check-kinds ()
  "Return the keywords naming the kinds of check, from the EQL specializers of CHECK's methods."
  (loop for method in (closer-mop:generic-function-methods #'check)
        for specializer = (first (closer-mop:method-specializers method))
        when (typep specializer 'closer-mop:eql-specializer)
          collect (closer-mop:eql-specializer-object specializer)))

(defun check-release-checks (form)
  "Signal a RELEASE-CHECKS-ERROR if FORM, a RELEASE-CHECKS form, can't be run as written."
  (flet ((fail (control &rest arguments)
           (error 'release-checks-error :form form :problem (apply #'format nil control arguments))))
    (destructuring-bind (name &rest clauses) (rest form)
      (unless (stringp name)
        (fail "The system's name, ~S, isn't a string." name))
      (unless (asdf:find-system name nil)
        (fail "ASDF can't find a system named ~S." name))
      (unless clauses
        (fail "There are no checks."))
      (let ((seen '()))
        (dolist (clause clauses)
          (unless (and (consp clause) (keywordp (first clause)))
            (fail "The check ~S isn't a list beginning with a keyword." clause))
          (destructuring-bind (kind &rest arguments) clause
            (unless (member kind (check-kinds))
              (fail "~S isn't a kind of check; use one of ~{~S~^, ~}." kind (check-kinds)))
            (when (member kind seen)
              (fail "~S is checked twice." kind))
            (push kind seen)
            (case kind
              (:version
               (when arguments
                 (fail "(:VERSION) takes no arguments, not ~S." arguments)))
              (:metadata
               (unless arguments
                 (fail "(:METADATA) needs at least one field."))
               (dolist (field arguments)
                 (unless (assoc field *metadata-readers*)
                   (fail "~S isn't a metadata field; use one of ~{~S~^, ~}." field (mapcar #'car *metadata-readers*)))))
              (:files
               (unless arguments
                 (fail "(:FILES) needs at least one file name."))
               (dolist (file arguments)
                 (unless (and (stringp file) (not (uiop:absolute-pathname-p file)) (not (search ".." file)))
                   (fail "~S isn't the name of a file inside the project." file))))
              (:documented-exports
               (unless (and (= (length arguments) 1) (typep (first arguments) '(or string symbol)))
                 (fail "(:DOCUMENTED-EXPORTS) takes one package name, not ~S." arguments)))
              (:tests
               (unless (and (= (length arguments) 1) (stringp (first arguments)))
                 (fail "(:TESTS) takes the name of one test script, as a string, not ~S." arguments))))))))))
```

Replace `release-checks` in `release.lisp` with:

```lisp
(defmacro release-checks (&whole form name &body clauses)
  "Check that the system NAME is ready to release, by CLAUSES, each (:VERSION), (:METADATA field...), (:FILES name...), (:DOCUMENTED-EXPORTS package) or (:TESTS script); return true if every check passed."
  (check-release-checks form)
  `(run-release-checks ,name ',clauses))
```

Add to the exports in `release.lisp`:

```lisp
#:release-checks-error #:release-checks-error-form #:release-checks-error-problem
```

### In the REPL

```lisp
(ql:quickload '("durations" "closer-mop") :silent t)

(load (asdf:system-relative-pathname "durations" "release.lisp"))

(use-package :release-checks)

(release-checks::check-kinds)

(macroexpand-1 '(release-checks "durations" (:verion)))

(macroexpand-1 '(release-checks "durashuns" (:version)))

(macroexpand-1 '(release-checks "durations" (:metadata :colour)))

(macroexpand-1 '(release-checks "durations" (:files)))

(macroexpand-1 '(release-checks "durations" (:files "../../.ssh/id_rsa")))

(macroexpand-1 '(release-checks "durations" (:tests run-tests)))

(macroexpand-1 '(release-checks "durations" (:version) (:files "LICENSE") (:version)))

(defmethod check ((kind (eql :changelog)) system arguments)
  (declare (ignore arguments))
  (let ((path (asdf:system-relative-pathname system "CHANGELOG.md")))
    (values (probe-file path) (format nil "~:[no~;a~] CHANGELOG.md" (probe-file path)))))

(release-checks "durations"
  (:version)
  (:changelog))
```

### What You Should See

```lisp
* (ql:quickload '("durations" "closer-mop") :silent t)
("durations" "closer-mop")

* (load (asdf:system-relative-pathname "durations" "release.lisp"))
T

* (use-package :release-checks)
T

* (release-checks::check-kinds)
(:TESTS :DOCUMENTED-EXPORTS :FILES :METADATA :VERSION)

* (macroexpand-1 '(release-checks "durations" (:verion)))
;; Error (ERROR): :VERION isn't a kind of check; use one of :TESTS, :DOCUMENTED-EXPORTS, :FILES, :METADATA, :VERSION. in (RELEASE-CHECKS "durations" (:VERION))

* (macroexpand-1 '(release-checks "durashuns" (:version)))
;; Error (ERROR): ASDF can't find a system named "durashuns". in (RELEASE-CHECKS "durashuns" (:VERSION))

* (macroexpand-1 '(release-checks "durations" (:metadata :colour)))
;; Error (ERROR): :COLOUR isn't a metadata field; use one of :DESCRIPTION, :LONG-DESCRIPTION, :AUTHOR, :MAINTAINER, :LICENSE, :VERSION, :HOMEPAGE, :BUG-TRACKER, :SOURCE-CONTROL. in (RELEASE-CHECKS "durations" (:METADATA :COLOUR))

* (macroexpand-1 '(release-checks "durations" (:files)))
;; Error (ERROR): (:FILES) needs at least one file name. in (RELEASE-CHECKS "durations" (:FILES))

* (macroexpand-1 '(release-checks "durations" (:files "../../.ssh/id_rsa")))
;; Error (ERROR): "../../.ssh/id_rsa" isn't the name of a file inside the project. in (RELEASE-CHECKS "durations" (:FILES "../../.ssh/id_rsa"))

* (macroexpand-1 '(release-checks "durations" (:tests run-tests)))
;; Error (ERROR): (:TESTS) takes the name of one test script, as a string, not (RUN-TESTS). in (RELEASE-CHECKS "durations" (:TESTS RUN-TESTS))

* (macroexpand-1 '(release-checks "durations" (:version) (:files "LICENSE") (:version)))
;; Error (ERROR): :VERSION is checked twice. in (RELEASE-CHECKS "durations" (:VERSION) (:FILES "LICENSE") (:VERSION))

* (defmethod check ((kind (eql :changelog)) system arguments)
    (declare (ignore arguments))
    (let ((path (asdf:system-relative-pathname system "CHANGELOG.md")))
      (values (probe-file path) (format nil "~:[no~;a~] CHANGELOG.md" (probe-file path)))))
#<STANDARD-METHOD RELEASE-CHECKS:CHECK ((EQL :CHANGELOG) T T) {120D0FD883}>

* (release-checks "durations"
    (:version)
    (:changelog))
Release checks for durations 0.1.0:
  ok    version             version "0.1.0"
  FAIL  changelog           no CHANGELOG.md
NIL
```

Each mistake was found at expansion, with the form it was in: a misspelled check, listing the ones there are; a system ASDF can't find; a metadata field ASDF doesn't have; a `:files` with no files; a file outside the project; a script named by a symbol; and a check made twice.

`check-kinds` read the kinds of check from `check`'s methods, so a new method, `:changelog`, written at the REPL, was a kind of check the moment it was defined, accepted by the checker and run by the language.  It failed, since the project has no changelog, which is fair: a library with users should have one, saying what changed in each version, and a release check is a good way to remember to write it.

`release.lisp` uses `closer-mop`, which smooths over the differences between implementations' versions of the metaobject protocol, so it's loaded here with the library.  A tool you keep using belongs in a system of its own, which would say so with `:depends-on`; the next exercise ends the chapter's work with it.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-14-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-16-submitting/">Next &raquo;</a><li>
</ul>
