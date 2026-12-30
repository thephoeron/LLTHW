<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Packaging the Watch Bill</li>
</ol>

## Exercise 2.30.20

# Packaging the Watch Bill


The project's code is finished, and this last part of the project, Finishing the Project, makes it something you could hand to someone else, as Chapter 2.29 did for a library.  It gets a README and a license, a test system, `watch-bill/tests`, whose tests are the capstones' checks, run by FiveAM, and a script, `run-tests.lisp`, whose exit status says whether they passed.  Then the release checks you wrote in Chapter 2.29, from `release.lisp` in your `durations` project, check the whole thing, including the tests, in a fresh SBCL.

The tests load `muster.lisp` and `checks.lisp` before they run, so that every test starts with the crew from a fresh start, and the checks are the ones you've already written; a test system can use any file of the project, not only the system's components.

Create `README.md`:

```markdown
# watch-bill

A watch bill for a starship: who stands which watch, at which station, planned by
rules in Datalog and constraints in Screamer, and run by agents in threads.

    (ql:quickload "watch-bill")
    (in-package :watch-bill)
    (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
    (bill-list (plan-day))

The Term Project of Part Two of *Learn Lisp The Hard Way*.  MIT licensed; see `LICENSE`.
```

Create `LICENSE`:

```text
MIT License

Copyright (c) 2026 Your Name

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

Add to the end of `watch-bill.asd`:

```lisp
(defsystem "watch-bill/tests"
  :description "Tests for watch-bill: the Term Project's capstone checks."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :depends-on ("watch-bill" "fiveam")
  :components ((:file "tests"))
  :perform (test-op (operation component)
             (uiop:symbol-call :fiveam :run! (uiop:find-symbol* :watch-bill :watch-bill/tests))))
```

Create `tests.lisp`:

```lisp
(defpackage :watch-bill/tests
  (:use :cl :fiveam)
  (:documentation "Tests for watch-bill: the Term Project's capstone checks."))

(in-package :watch-bill/tests)

(def-suite watch-bill
  :description "The Term Project's capstone checks, from a freshly mustered crew.")

(in-suite watch-bill)

(defun checks-pass-p (checks)
  "Muster the crew, load the checks, and return true if every check in the variable CHECKS passes."
  (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
  (load (asdf:system-relative-pathname "watch-bill" "checks.lisp"))
  (null (watch-bill::run-checks (symbol-value (find-symbol (string checks) :watch-bill)))))

(test roster
  (is-true (checks-pass-p '*roster-checks*)))

(test day
  (is-true (checks-pass-p '*day-checks*)))

(test standing-orders
  (is-true (checks-pass-p '*standing-orders-checks*)))
```

Create `run-tests.lisp`:

```lisp
;;;; run-tests.lisp --- run watch-bill's tests, exiting 0 if they all pass and 1 if not

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "watch-bill/tests" :silent t)

(uiop:quit (if (fiveam:run! 'watch-bill/tests::watch-bill) 0 1))
```

### In the REPL

```lisp
(ql:quickload '("watch-bill/tests" "cl-ppcre" "closer-mop") :silent t)

(asdf:test-system "watch-bill/tests")

(load (merge-pathnames "common-lisp/durations/release.lisp" (user-homedir-pathname)))

(release-checks:release-checks "watch-bill"
  (:version)
  (:metadata :description :author :license)
  (:files "README.md" "LICENSE")
  (:documented-exports :watch-bill)
  (:tests "run-tests.lisp"))
```

### What You Should See

```lisp
* (ql:quickload '("watch-bill/tests" "cl-ppcre" "closer-mop") :silent t)
("watch-bill/tests" "cl-ppcre" "closer-mop")

* (asdf:test-system "watch-bill/tests")

Running test suite WATCH-BILL
 Running test ROSTER .
 Running test DAY .
 Running test STANDING-ORDERS .
 Did 3 checks.
    Pass: 3 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (load (merge-pathnames "common-lisp/durations/release.lisp" (user-homedir-pathname)))
T

* (release-checks:release-checks "watch-bill"
    (:version)
    (:metadata :description :author :license)
    (:files "README.md" "LICENSE")
    (:documented-exports :watch-bill)
    (:tests "run-tests.lisp"))
Release checks for watch-bill 0.1.0:
  ok    version             version "0.1.0"
  ok    metadata            :description, :author, :license present
  ok    files               README.md, LICENSE present
  FAIL  documented-exports  undocumented: WATCH-BILL:NAME, WATCH-BILL:HOURS, WATCH-BILL:RANK-OF, WATCH-BILL:QUALIFICATIONS
  ok    tests               run-tests.lisp exited with status 0
NIL
```

The three tests passed, each running a whole capstone's checks, and the release checks passed but one: some of the project's exports have no documentation.  They're the readers and accessors `defclass` made for the crew's slots, which, as in Exercise 2.29.13, get no documentation from their slots'; the release checks found what the capstones never asked about.  The fix is the same as there.

Add to the end of `crew.lisp`:

```lisp
(setf (documentation 'name 'function) "Return a crew member's name."
      (documentation 'rank-of 'function) "Return a crew member's rank."
      (documentation 'qualifications 'function) "Return the qualifications a crew member holds."
      (documentation 'hours 'function) "Return the hours a crew member has stood watch today.")
```

The next exercise runs the release checks again, from a fresh image, and they all pass.

### Your Own Schedule

Give your project a README, a license, a test system made of your capstones' checks, and a test script, and run the release checks from Chapter 2.29 on it until they all pass.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-19-standing-orders/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-21-hyperspec/">Next &raquo;</a><li>
</ul>
