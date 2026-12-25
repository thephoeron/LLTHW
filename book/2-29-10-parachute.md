<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Parachute</li>
</ol>

## Exercise 2.29.10

# Parachute


FiveAM isn't the only test framework in Quicklisp; there are dozens, and the old outline of this chapter named Prove, which was popular in the 2010s.  Prove's own author has since written Rove as its successor, and new projects shouldn't start with Prove.  Parachute, by Yukari Hafner, is another actively maintained framework, with a different style: tests are defined with `define-test`, and checks are written with `is`, `isnt`, `true`, `false` and `fail`, each taking the comparison as an argument, like `(is = 5400 (parse-duration "1h30m"))`, so that a failure can report the comparison, the expected value and the actual one separately.  Tests can be nested, run individually or by package, and report to the REPL, or in other formats for other tools.

The library keeps its FiveAM tests, since a project should have one suite in one framework, but it's worth seeing the same checks in another, to choose for your next project.  They're written in a file of their own, loaded at the REPL, not part of either system.

Create `parachute-tests.lisp`:

```lisp
(defpackage :durations/parachute-tests
  (:use :cl :durations)
  (:local-nicknames (:p :parachute))
  (:documentation "Some of durations' tests, written with Parachute for comparison."))

(in-package :durations/parachute-tests)

(p:define-test durations)

(p:define-test parse-duration
  :parent durations
  (p:is = 5400 (parse-duration "1h30m"))
  (p:is = 187200 (parse-duration "2d 4h"))
  (p:fail (parse-duration "30m1h") duration-error))

(p:define-test format-duration
  :parent durations
  (p:is string= "1h30m" (format-duration 5400))
  (p:is string= "1d1h1m" (format-duration 90061)))
```

### In the REPL

```lisp
(ql:quickload "parachute" :silent t)

(load (asdf:system-relative-pathname "durations" "parachute-tests.lisp"))

(parachute:test 'durations/parachute-tests::durations :report 'parachute:plain)
```

### What You Should See

```lisp
* (ql:quickload "parachute" :silent t)
("parachute")

* (load (asdf:system-relative-pathname "durations" "parachute-tests.lisp"))
T

* (parachute:test 'durations/parachute-tests::durations :report 'parachute:plain)
        ？ DURATIONS/PARACHUTE-TESTS::DURATIONS
        ？   DURATIONS/PARACHUTE-TESTS::PARSE-DURATION
  0.004 ✔     (is = 5400 (parse-duration "1h30m"))
  0.000 ✔     (is = 187200 (parse-duration "2d 4h"))
  0.000 ✔     (fail (parse-duration "30m1h") duration-error)
  0.008 ✔   DURATIONS/PARACHUTE-TESTS::PARSE-DURATION
        ？   DURATIONS/PARACHUTE-TESTS::FORMAT-DURATION
  0.000 ✔     (is string= "1h30m" (format-duration 5400))
  0.000 ✘     (is string= "1d1h1m" (format-duration 90061))
  0.004 ✘   DURATIONS/PARACHUTE-TESTS::FORMAT-DURATION
  0.020 ✘ DURATIONS/PARACHUTE-TESTS::DURATIONS

;; Summary:
Passed:     4
Failed:     1
Skipped:    0

;; Failures:
   1/   2 tests failed in DURATIONS/PARACHUTE-TESTS::DURATIONS
   1/   2 tests failed in DURATIONS/PARACHUTE-TESTS::FORMAT-DURATION
The test form   (format-duration 90061)
evaluated to    "1d1h1m1s"
when            "1d1h1m"
was expected to be equal under STRING=.

#<PARACHUTE:PLAIN 8, FAILED results>
```

Parachute ran the parent test and its two children, timing each check, and one check failed on purpose: 90061 seconds is `1d1h1m1s`, not `1d1h1m`.  Its report of the failure names the comparison, `string=`, the form that was tested, the value it returned, and the value expected, without any message written for it.  The report object came back as the test's value, for a program to inspect.

FiveAM, Parachute and Rove are all reasonable choices; FiveAM is the most widely used, which matters when other people will read and extend your tests, and Parachute's reports are the most informative.  Whichever you choose, `test-op` and a script like Exercise 2.29.9's make the choice invisible to everyone who only wants to know whether the tests pass.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-09-failing-build/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-11-ci/">Next &raquo;</a><li>
</ul>
