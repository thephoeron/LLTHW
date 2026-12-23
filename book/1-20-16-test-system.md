<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">A Test System</li>
</ol>

## Exercise 1.20.16

# A Test System

Tests only help if they're run, so make that as easy as you can.  ASDF has a standard way to do it: `asdf:test-system` runs a system's tests, whichever framework they were written in.  All you have to do is tell it how.

### In the File

Replace the contents of `drop.asd` with this:

```lisp
(defsystem "drop"
  :description "Kerrow Drop, a text adventure."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :serial t
  :components ((:file "packages")
               (:file "drop"))
  :in-order-to ((test-op (test-op "drop/tests"))))

(defsystem "drop/tests"
  :description "Tests for Kerrow Drop."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("drop" "fiveam")
  :components ((:file "tests"))
  :perform (test-op (operation system)
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :adventure
                                                          :drop/tests))
               (error "The tests for Kerrow Drop failed."))))
```

### In the REPL

In a fresh Lisp session:

```lisp
(ql:quickload "drop/tests" :silent t)

(asdf:test-system "drop")

(defun drop::carrying-p (item)
  (declare (ignore item))
  nil)

(asdf:test-system "drop")
```

### What You Should See

```lisp
* (ql:quickload "drop/tests" :silent t)
("drop/tests")

* (asdf:test-system "drop")

Running test suite ADVENTURE
 Running test SPLITTING-WORDS .
 Running test ASKING .
 Running test TAKING-AN-ITEM ..
 Running test TAKING-AN-ITEM-FROM-FAR-AWAY .
 Running test MISSING-WORD .
 Did 6 checks.
    Pass: 6 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (defun drop::carrying-p (item)
    (declare (ignore item))
    nil)
DROP::CARRYING-P

* (asdf:test-system "drop")

Running test suite ADVENTURE
 Running test SPLITTING-WORDS .
 Running test ASKING .
 Running test TAKING-AN-ITEM .f
 Running test TAKING-AN-ITEM-FROM-FAR-AWAY .
 Running test MISSING-WORD .
 Did 6 checks.
    Pass: 5 (83%)
    Skip: 0 ( 0%)
    Fail: 1 (16%)

 Failure Details:
 --------------------------------
 TAKING-AN-ITEM in ADVENTURE []:
      (DROP::CARRYING-P "medkit") did not return a true value
 --------------------------------

;; Error (SIMPLE-ERROR): The tests for Kerrow Drop failed.
```

There are two systems in the file now.  The second is named after the first, with a slash and a word of its own, and ASDF knows from the name to look for it in `drop.asd`.  It depends on the game and on `fiveam`.  The game itself depends on neither, so your players don't have to download a test framework that they'll never use.

`:in-order-to` says that to test `drop`, ASDF has to test `drop/tests`, and `:perform` says how that's done.  It looks a little roundabout, because ASDF reads the whole file before any of these packages exist, so it couldn't make sense of `5am:run!` or `drop/tests:adventure`.  `uiop:symbol-call` and `uiop:find-symbol*` look the names up later, when the tests are run.

`run!` only returns `NIL` when a test fails, and ASDF pays no attention to that, so the `:perform` form signals an error.  You can see it working in the last form, after you broke `carrying-p` on purpose.  Whoever runs your tests can't miss a failure now, and neither can a script that runs them every night.

To get the real `carrying-p` back, load the game again with `(asdf:load-system "drop" :force t)`.

That brings you to the end of the required exercises.  You can find a bug, fix it without stopping your program, and make sure that it never comes back without your hearing about it.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-15-easy-to-test/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-17-random-data/">Next &raquo;</a><li>
</ul>
