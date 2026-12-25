<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Preflight: A Language for Release Checks</li>
</ol>

## Exercise 2.29.14

# Preflight: A Language for Release Checks


Before each release, the same questions: is the version a proper SemVer version, is the metadata Quicklisp needs all there, are the README and the license where they should be, is every export documented, and do the tests pass, in a fresh Lisp, not just in yours?  Every one of them is something Lisp can check, and asking a program is faster and more reliable than remembering to ask yourself.  The questions differ a little from project to project, though, which makes them worth a small language, Preflight: a `release-checks` form names a system and lists its checks, each a keyword and its arguments, and running it prints a line for each check and returns true only if every one passed.

```lisp
(release-checks "durations"
  (:version)
  (:metadata :description :author :license :homepage)
  (:files "README.md" "LICENSE")
  (:documented-exports :durations)
  (:tests "run-tests.lisp"))
```

Each kind of check is a method on a generic function, `check`, specialized on its keyword with an `eql` specializer, so a project with a check of its own adds a method rather than editing the language.  Preflight is a development tool, not part of the library, so it lives in a file of its own in the project, `release.lisp`, in a package of its own, loaded when it's needed, and not by either system.

Create `release.lisp`:

```lisp
(defpackage :release-checks
  (:use :cl)
  (:documentation "Check that a system is ready to release.")
  (:export #:release-checks #:run-release-checks #:check))

(in-package :release-checks)

(defparameter *metadata-readers*
  '((:description . asdf:system-description)
    (:long-description . asdf:system-long-description)
    (:author . asdf:system-author)
    (:maintainer . asdf:system-maintainer)
    (:license . asdf:system-license)
    (:version . asdf:component-version)
    (:homepage . asdf:system-homepage)
    (:bug-tracker . asdf:system-bug-tracker)
    (:source-control . asdf:system-source-control))
  "Each metadata field a :METADATA check can name, and the function that reads it from a system.")

(defgeneric check (kind system arguments)
  (:documentation "Perform the release check KIND on SYSTEM, with ARGUMENTS; return true if it passed, and a description of what it found."))

(defmethod check ((kind (eql :version)) system arguments)
  (declare (ignore arguments))
  (let ((version (asdf:component-version system)))
    (values (and version (cl-ppcre:scan "^\\d+\\.\\d+\\.\\d+(?:-[0-9A-Za-z.-]+)?$" version) t)
            (format nil "version ~S" version))))

(defmethod check ((kind (eql :metadata)) system fields)
  (let ((missing (remove-if (lambda (field) (funcall (cdr (assoc field *metadata-readers*)) system)) fields)))
    (values (null missing)
            (if missing
                (format nil "missing ~{~(~S~)~^, ~}" missing)
                (format nil "~{~(~S~)~^, ~} present" fields)))))

(defmethod check ((kind (eql :files)) system names)
  (let ((missing (remove-if (lambda (name) (probe-file (asdf:system-relative-pathname system name))) names)))
    (values (null missing)
            (if missing
                (format nil "missing ~{~A~^, ~}" missing)
                (format nil "~{~A~^, ~} present" names)))))

(defmethod check ((kind (eql :documented-exports)) system arguments)
  (declare (ignore system))
  (let ((undocumented '()))
    (do-external-symbols (symbol (first arguments))
      (when (and (or (fboundp symbol) (find-class symbol nil))
                 (not (or (documentation symbol 'function) (documentation symbol 'type))))
        (push symbol undocumented)))
    (values (null undocumented)
            (if undocumented
                (format nil "undocumented: ~{~S~^, ~}" undocumented)
                (format nil "every export of ~A documented" (first arguments))))))

(defmethod check ((kind (eql :tests)) system arguments)
  (let ((status (nth-value 2 (uiop:run-program (list "sbcl" "--script" (first arguments))
                                               :directory (asdf:system-source-directory system)
                                               :output nil
                                               :error-output nil
                                               :ignore-error-status t))))
    (values (zerop status) (format nil "~A exited with status ~D" (first arguments) status))))

(defun run-release-checks (name clauses)
  "Run CLAUSES, each a check's keyword and its arguments, on the system NAME; print a line for each, and return true if every one passed."
  (let ((system (asdf:find-system name))
        (all-passed t))
    (format t "~&Release checks for ~A ~A:~%" name (asdf:component-version system))
    (dolist (clause clauses all-passed)
      (multiple-value-bind (passed description) (check (first clause) system (rest clause))
        (format t "  ~:[FAIL~;ok  ~]  ~(~19A~) ~A~%" passed (first clause) description)
        (unless passed
          (setf all-passed nil))))))

(defmacro release-checks (name &body clauses)
  "Check that the system NAME is ready to release, by CLAUSES, each (:VERSION), (:METADATA field...), (:FILES name...), (:DOCUMENTED-EXPORTS package) or (:TESTS script); return true if every check passed."
  `(run-release-checks ,name ',clauses))
```

### In the REPL

```lisp
(ql:quickload "durations" :silent t)

(load (asdf:system-relative-pathname "durations" "release.lisp"))

(release-checks:release-checks "durations"
  (:version)
  (:metadata :description :author :license :homepage)
  (:files "README.md" "LICENSE")
  (:documented-exports :durations)
  (:tests "run-tests.lisp"))

(release-checks:release-checks "cl-ppcre"
  (:version)
  (:metadata :description :author :license :homepage :bug-tracker)
  (:files "README.md" "CHANGELOG")
  (:documented-exports :cl-ppcre))

(macroexpand-1 '(release-checks:release-checks "durations" (:version) (:files "LICENSE")))
```

### What You Should See

```lisp
* (ql:quickload "durations" :silent t)
("durations")

* (load (asdf:system-relative-pathname "durations" "release.lisp"))
T

* (release-checks:release-checks "durations"
    (:version)
    (:metadata :description :author :license :homepage)
    (:files "README.md" "LICENSE")
    (:documented-exports :durations)
    (:tests "run-tests.lisp"))
Release checks for durations 0.1.0:
  ok    version             version "0.1.0"
  ok    metadata            :description, :author, :license, :homepage present
  ok    files               README.md, LICENSE present
  ok    documented-exports  every export of DURATIONS documented
  ok    tests               run-tests.lisp exited with status 0
T

* (release-checks:release-checks "cl-ppcre"
    (:version)
    (:metadata :description :author :license :homepage :bug-tracker)
    (:files "README.md" "CHANGELOG")
    (:documented-exports :cl-ppcre))
Release checks for cl-ppcre 2.1.2:
  ok    version             version "2.1.2"
  FAIL  metadata            missing :homepage, :bug-tracker
  ok    files               README.md, CHANGELOG present
  ok    documented-exports  every export of CL-PPCRE documented
NIL

* (macroexpand-1 '(release-checks:release-checks "durations" (:version) (:files "LICENSE")))
(RELEASE-CHECKS:RUN-RELEASE-CHECKS "durations" '((:VERSION) (:FILES "LICENSE")))
T
```

Every check passed for `durations`: its version is SemVer, its metadata is all there, so are its README and license, every export is documented now, after Exercise 2.29.13's fix, and its tests passed in a fresh SBCL, which is the check that matters most, since it's the only one that would catch a dependency your own image happened to supply.

Pointed at CL-PPCRE, one of the most widely used libraries in Quicklisp, the same checks found the kind of thing a release check is for, easy to leave out even in good company: its system definition has no home page or bug tracker, though every export is documented and its changelog is where it should be.  It's no less an excellent library for that, but a tool, or a person, reading its metadata won't find where to report a bug.

The expansion is one call, with the clauses quoted as data: Preflight's work happens when it runs.  That leaves its mistakes to be found when it runs, too, which the next exercise changes.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-13-docs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-15-checking/">Next &raquo;</a><li>
</ul>
