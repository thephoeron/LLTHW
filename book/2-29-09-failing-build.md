<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Tests That Fail a Build</li>
</ol>

## Exercise 2.29.9

# Tests That Fail a Build


`asdf:test-system` runs the tests and returns, whether they passed or not; it reports, and a person reads the report.  A build that runs unattended, on a server or before every release, needs an answer a program can read, and the answer programs read is a process's *exit status*: 0 for success, anything else for failure.  So the tests get a script of their own, `run-tests.lisp`, that loads Quicklisp, loads the tests, runs them, and exits with 0 only if `fiveam:run!` returned true, which it does when every check passed.

`sbcl --script` runs a file without loading your init files, which is right for a build, since a build shouldn't depend on how your own Lisp is set up, and so the script loads Quicklisp itself.  Its forms are read one at a time, as they're evaluated, so the last form can name a symbol in the tests' package, which doesn't exist until the second form has loaded it.

Create `run-tests.lisp`:

```lisp
;;;; run-tests.lisp --- run durations' tests, exiting 0 if they all pass and 1 if not

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "durations/tests" :silent t)

(uiop:quit (if (fiveam:run! 'durations/tests::durations) 0 1))
```

### In the REPL

```lisp
(defun run-script (&rest arguments)
  "Run SBCL with ARGUMENTS, in the durations directory, and return its output and its exit status."
  (multiple-value-bind (output error-output status)
      (uiop:run-program (list* "sbcl" arguments)
                        :directory (asdf:system-source-directory "durations")
                        :output '(:string :stripped t)
                        :error-output nil
                        :ignore-error-status t)
    (declare (ignore error-output))
    (values output status)))

(run-script "--script" "run-tests.lisp")

(run-script "--noinform" "--non-interactive"
            "--eval" "(load (merge-pathnames \"quicklisp/setup.lisp\" (user-homedir-pathname)))"
            "--eval" "(ql:quickload \"fiveam\" :silent t)"
            "--eval" "(fiveam:test broken (fiveam:is (= 1 2)))"
            "--eval" "(uiop:quit (if (fiveam:run! 'broken) 0 1))")
```

### What You Should See

```lisp
* (defun run-script (&rest arguments)
    "Run SBCL with ARGUMENTS, in the durations directory, and return its output and its exit status."
    (multiple-value-bind (output error-output status)
        (uiop:run-program (list* "sbcl" arguments)
                          :directory (asdf:system-source-directory "durations")
                          :output '(:string :stripped t)
                          :error-output nil
                          :ignore-error-status t)
      (declare (ignore error-output))
      (values output status)))
RUN-SCRIPT

* (run-script "--script" "run-tests.lisp")
"
Running test suite DURATIONS
 Running test PARSE-DURATION ....
 Running test FORMAT-DURATION ....
 Running test ROUND-TRIP ......
 Running test PARSE-ERRORS ......
 Running test PARSE-ISO-DURATION ....
 Did 24 checks.
    Pass: 24 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)
"
0

* (run-script "--noinform" "--non-interactive"
              "--eval" "(load (merge-pathnames \"quicklisp/setup.lisp\" (user-homedir-pathname)))"
              "--eval" "(ql:quickload \"fiveam\" :silent t)"
              "--eval" "(fiveam:test broken (fiveam:is (= 1 2)))"
              "--eval" "(uiop:quit (if (fiveam:run! 'broken) 0 1))")
"
Running test BROKEN f
 Did 1 check.
    Pass: 0 ( 0%)
    Skip: 0 ( 0%)
    Fail: 1 (100%)

 Failure Details:
 --------------------------------
 BROKEN []:

2

 evaluated to

2

 which is not

=

 to

1


 --------------------------------
"
1
```

The script ran the suite in a fresh SBCL, printed FiveAM's report, and exited with status 0.  The second run, with a test that can't pass, printed FiveAM's account of the failure, what it expected and what it got, and exited with status 1, which a build server, a `make` rule, or a shell's `&&` all take to mean that the build failed.  `--non-interactive` makes an error in any `--eval` end the process, too, with a nonzero status, rather than waiting in the debugger for someone who isn't there, and `--noinform` leaves out SBCL's banner.  That's worth knowing for another reason: a command line passes `~/quicklisp/setup.lisp` to `--load` as it is, and only a shell expands `~`, so the second run finds Quicklisp from Lisp, with `user-homedir-pathname`, as the script does.  A failing build has to fail for the right reason, and it's worth reading its output to be sure it did.

The script is the one place this project says how its tests are run unattended, and the next two exercises use it: continuous integration runs it on every push, and Exercise 2.29.14's release checks run it before every release.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-08-tests/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-10-parachute/">Next &raquo;</a><li>
</ul>
