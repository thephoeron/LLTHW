<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">System Dependencies</li>
</ol>

## Exercise 2.29.5

# System Dependencies


A system lists the systems it needs in `:depends-on`, and ASDF loads them first, and Quicklisp, when it loads your system, downloads any it doesn't have yet.  A dependency can name a minimum version, `(:version "cl-ppcre" "2.0")`, which ASDF checks against the version the dependency's own system declares, and refuses to load your system with an older one; and a dependency can depend on a *feature*, `(:feature :sbcl "sb-posix")`, to be loaded only on implementations that have that feature on `*features*`.  Each dependency is a cost to everyone who loads your library, in loading time and in things that can break, which is why this library has had none until now.

It gets one here, for a reason worth the cost.  ISO 8601, the international standard for writing dates and times, writes durations its own way, `P1DT2H30M` for a day, two hours and thirty minutes, and programs that exchange data, like JSON APIs, use it.  `parse-iso-duration` reads that form with a regular expression, using CL-PPCRE, which needs at least version 2.0 for the registers it uses.  It refuses years and months, which ISO allows, since they have no fixed length in seconds.

Create `iso.lisp`:

```lisp
(in-package :durations)

(defparameter *iso-duration-pattern*
  "^P(?:(\\d+)W)?(?:(\\d+)D)?(?:T(?:(\\d+)H)?(?:(\\d+)M)?(?:(\\d+)S)?)?$"
  "A regular expression matching an ISO 8601 duration in weeks, days, hours, minutes and seconds.")

(defun parse-iso-duration (string)
  "Return the number of seconds STRING describes as an ISO 8601 duration of weeks, days, hours, minutes and seconds, such as \"P1DT2H30M\"."
  (flet ((fail (problem)
           (error 'duration-error :string string :position 0 :problem problem)))
    (multiple-value-bind (start end starts ends) (cl-ppcre:scan *iso-duration-pattern* string)
      (declare (ignore end))
      (unless start
        (fail (if (cl-ppcre:scan "^P[^T]*[YM]" string)
                  "years and months have no fixed length in seconds"
                  "expected an ISO 8601 duration, such as P1DT2H30M")))
      (when (or (every #'null starts) (char= (char string (1- (length string))) #\T))
        (fail "expected at least one number and unit"))
      (loop for register-start across starts
            for register-end across ends
            for size in '(604800 86400 3600 60 1)
            when register-start
              sum (* size (parse-integer string :start register-start :end register-end))))))
```

Replace `"durations"` in `durations.asd` with:

```lisp
(defsystem "durations"
  :description "Read and write lengths of time as configuration files write them, such as 1h30m."
  :author "Your Name <you@example.com>"
  :maintainer "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :homepage "https://github.com/you/durations"
  :bug-tracker "https://github.com/you/durations/issues"
  :source-control (:git "https://github.com/you/durations.git")
  :depends-on ((:version "cl-ppcre" "2.0"))
  :serial t
  :components ((:file "package")
               (:file "durations")
               (:file "iso")))
```

Add to the exports in `package.lisp`:

```lisp
#:parse-iso-duration
```

### In the REPL

```lisp
(ql:quickload "durations" :silent t)

(durations:parse-iso-duration "P1DT2H30M")

(durations:parse-iso-duration "PT90S")

(durations:format-duration (durations:parse-iso-duration "P2W"))

(durations:parse-iso-duration "P1Y")

(durations:parse-iso-duration "PT")

(asdf:system-depends-on (asdf:find-system "durations"))

(asdf:version-satisfies (asdf:find-system "cl-ppcre") "2.0")

(asdf:version-satisfies (asdf:find-system "cl-ppcre") "3.0")

(asdf:defsystem "needs-the-future"
  :depends-on ((:version "cl-ppcre" "99.0")))

(asdf:load-system "needs-the-future")
```

### What You Should See

```lisp
* (ql:quickload "durations" :silent t)
("durations")

* (durations:parse-iso-duration "P1DT2H30M")
95400

* (durations:parse-iso-duration "PT90S")
90

* (durations:format-duration (durations:parse-iso-duration "P2W"))
"2w"

* (durations:parse-iso-duration "P1Y")
;; Error (PARSE-ERROR): Can't read "P1Y" as a duration, at position 0: years and months have no fixed length in seconds.

* (durations:parse-iso-duration "PT")
;; Error (PARSE-ERROR): Can't read "PT" as a duration, at position 0: expected at least one number and unit.

* (asdf:system-depends-on (asdf:find-system "durations"))
((:VERSION "cl-ppcre" "2.0"))

* (asdf:version-satisfies (asdf:find-system "cl-ppcre") "2.0")
T

* (asdf:version-satisfies (asdf:find-system "cl-ppcre") "3.0")
NIL

* (asdf:defsystem "needs-the-future"
    :depends-on ((:version "cl-ppcre" "99.0")))
#<ASDF/SYSTEM:SYSTEM "needs-the-future">

* (asdf:load-system "needs-the-future")
;; Error (ERROR): Component "cl-ppcre" does not match version 99.0, required by #<SYSTEM "needs-the-future">
```

The system loaded with its new dependency, through `ql:quickload`, which would have downloaded CL-PPCRE had it not been installed already; `asdf:load-system` alone would have stopped and said it was missing.  A day, two hours and thirty minutes is 95400 seconds, and two weeks write back in the library's own form as `2w`.  A year is refused, with the reason, and so is a `PT` with nothing after it, which the regular expression on its own would have accepted.

`asdf:version-satisfies` compares versions number by number: 2.1.2 satisfies a minimum of 2.0, and not 3.0.  `needs-the-future`, a system defined at the REPL, which ASDF allows, though a real system belongs in a file, asks for a CL-PPCRE that doesn't exist yet, and ASDF refused to load it, saying which component, which version it needed, and that the one it found was too old.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-04-asdf/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-06-modules/">Next &raquo;</a><li>
</ul>
