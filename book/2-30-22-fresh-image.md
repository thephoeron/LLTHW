<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Running from a Fresh Image</li>
</ol>

## Exercise 2.30.22

# Running from a Fresh Image


Your watch bill is finished.  Now prove it doesn't depend on the image you grew it in.  A script, `plan-tomorrow.lisp`, starts from nothing, as `sbcl --script` does: it loads Quicklisp and the system, musters the crew, gives the ship its standing orders, plans the day, and prints the watch bill as the table a ship would post, with `format`.  Running it in a fresh SBCL, from the REPL with `uiop:run-program`, shows exactly what anyone who loads your project will get.  Then the release checks of Exercise 2.30.20 run again, now that the crew's accessors are documented.

Create `plan-tomorrow.lisp`:

```lisp
;;;; plan-tomorrow.lisp --- plan and print tomorrow's watch bill for the Rodger Young, from a fresh Lisp

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(standing-orders
  (station bridge :needs :pilot)
  (station engines :needs :engineer)
  (rest 1)
  (fatigue 8))

(let ((bill (plan-day)))
  (format t "~&WATCH BILL, RODGER YOUNG~%~%~10A~{~12@A~}~%"
          "Watch" (mapcar (lambda (station) (string-capitalize (first station))) *stations*))
  (dolist (watch *watches*)
    (format t "~10A~{~12@A~}~%"
            (string-capitalize watch)
            (mapcar (lambda (station) (string-upcase (on-duty bill watch (first station)))) *stations*)))
  (format t "~%~:[NOT VALID~;Valid~] under the standing orders.~%" (valid-bill-p bill)))
```

### In the REPL

```lisp
(defun run-script (file)
  "Run FILE, in the watch-bill project, with a fresh SBCL, and return its output."
  (uiop:run-program (list "sbcl" "--script" file)
                    :directory (asdf:system-source-directory "watch-bill")
                    :output '(:string :stripped t)
                    :error-output nil))

(format t "~A~%" (run-script "plan-tomorrow.lisp"))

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
* (defun run-script (file)
    "Run FILE, in the watch-bill project, with a fresh SBCL, and return its output."
    (uiop:run-program (list "sbcl" "--script" file)
                      :directory (asdf:system-source-directory "watch-bill")
                      :output '(:string :stripped t)
                      :error-output nil))
RUN-SCRIPT

* (format t "~A~%" (run-script "plan-tomorrow.lisp"))
WATCH BILL, RODGER YOUNG

Watch           Bridge     Engines
First           CARMEN         ACE
Middle         RASCZAK      FLORES
Morning         CARMEN         ACE
Forenoon          RICO      FLORES
Afternoon      RASCZAK       JELAL
Dog               RICO     SHUJUMI

Valid under the standing orders.
NIL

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
  ok    documented-exports  every export of WATCH-BILL documented
  ok    tests               run-tests.lisp exited with status 0
T
```

A fresh SBCL planned tomorrow's watch bill from the files alone, and printed it as a table, a watch to a line and a station to a column, each name in capitals as a posted bill would have them, by `string-upcase`, and the watches and stations capitalized by `string-capitalize`.  `format` has directives that convert case, `~:@(` and `~:(`, but they take no parameters, so a column width can't go inside one; converting the case first, and then padding with `~10A`, does both.  The same release checks as Exercise 2.30.20's now pass, every one, the tests in a fresh SBCL among them.

That's the end of the Term Project, and of Part Two.  The program you've built plans with logic and constraints, estimates with probability, stands its watches with agents in threads, reacts on a status board, logs through a metaclass and an aspect, changes while it runs, takes orders in a language of its own, and passes its tests from nothing, in a few hundred lines, because Common Lisp let each part be written in the paradigm that suits it.

### Your Own Schedule

Write the script that runs your schedule from nothing and prints its plan the way the people who follow it would want to read it, run it in a fresh Lisp, and run the release checks until every one passes.  Then your Term Project is finished.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-21-hyperspec/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-23-thousand-days/">Next &raquo;</a><li>
</ul>
