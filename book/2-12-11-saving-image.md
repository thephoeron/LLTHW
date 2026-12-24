<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Saving the Image</li>
</ol>

## Exercise 2.12.11

# Saving the Image


Lisp can also persist everything at once: save the whole image, with its functions, classes and data, to a file, and start a new Lisp from that file later, with everything as it was.  In SBCL, `sb-ext:save-lisp-and-die` writes such a file, called a *core*, and exits, since it can't keep running after saving; other implementations have their own functions, such as LispWorks' `save-image` and CCL's `save-application`, and Chapter 1.23, which is Extra Credit, uses one through ASDF to build executables.  Here, a second Lisp is started with `uiop:run-program`, builds a ledger, and saves itself; then a third Lisp starts from the saved core.

### In the REPL

```lisp
(uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                        "--eval" "(defparameter *ledger* (list (list \"Humphrey Wingate\" 85)))"
                        "--eval" "(defun total () (reduce #'+ *ledger* :key #'second))"
                        "--eval" "(sb-ext:save-lisp-and-die \"ledger.core\")")
                  :directory *default-pathname-defaults* :output nil)

(probe-file "ledger.core")

(> (with-open-file (in "ledger.core" :element-type '(unsigned-byte 8)) (file-length in)) 1000000)

(uiop:run-program (list "sbcl" "--core" "ledger.core" "--noinform" "--non-interactive"
                        "--eval" "(print (list *ledger* (total)))")
                  :directory *default-pathname-defaults* :output :string)
```

### What You Should See

```lisp
* (uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                          "--eval" "(defparameter *ledger* (list (list \"Humphrey Wingate\" 85)))"
                          "--eval" "(defun total () (reduce #'+ *ledger* :key #'second))"
                          "--eval" "(sb-ext:save-lisp-and-die \"ledger.core\")")
                    :directory *default-pathname-defaults* :output nil)
NIL
NIL
0

* (probe-file "ledger.core")
#P"/home/you/ledger/ledger.core"

* (> (with-open-file (in "ledger.core" :element-type '(unsigned-byte 8)) (file-length in)) 1000000)
T

* (uiop:run-program (list "sbcl" "--core" "ledger.core" "--noinform" "--non-interactive"
                          "--eval" "(print (list *ledger* (total)))")
                    :directory *default-pathname-defaults* :output :string)
"
(((\"Humphrey Wingate\" 85)) 85) "
NIL
0
```

The third Lisp started with the ledger and the `total` function already defined, without loading anything, because they were in the core it started from.  The core is large, more than a megabyte, because it holds the whole image, the compiler and the rest of Common Lisp included, not just the ledger.  Your path will differ from the one shown.

Saving the image is the fastest way to start a program with a lot of code and data, and that's what it's mostly used for: delivering applications, and starting a development environment with its libraries already loaded.  As a way of keeping data, it has the costs of Chapter 2.10's live image, only more so: everything in it is kept, including mistakes, it's tied to one implementation and version, and no other program can read it.  So keep data in files or databases, and save images for code.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-10-storing-code/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-12-prevalence/">Next &raquo;</a><li>
</ul>
