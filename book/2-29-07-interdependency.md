<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Component Interdependency</li>
</ol>

## Exercise 2.29.7

# Component Interdependency


`:serial t` says that each component depends on every component before it, which is simple and always safe, and costs recompilation: when a file changes, ASDF recompiles it and everything after it, whether or not those later files use anything in it.  The alternative is to say what each component actually depends on, with `:depends-on` naming its siblings, so that a change to a file recompiles only the files that depend on it.  It's a trade: the explicit form is faster to rebuild and documents the library's structure, and it has to be kept right by hand, since a dependency you forget to declare works by accident until the order ASDF happens to choose changes.

Here `durations.lisp` and `iso.lisp` both need the package, and `iso.lisp` also needs `durations.lisp`, for `duration-error`.  `touch` updates a file's modification time, as an edit would, which is all ASDF looks at; it waits a second first, since file times are kept to the second.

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
  :components ((:module "src"
                :components ((:file "package")
                             (:file "durations" :depends-on ("package"))
                             (:file "iso" :depends-on ("package" "durations"))))
               (:static-file "README.md")
               (:static-file "LICENSE")))
```

### In the REPL

```lisp
(asdf:load-system "durations")

(defun touch (file)
  "Wait a second, then set FILE's modification time in the durations system to now, as an edit would."
  (sleep 1)
  (uiop:run-program (list "touch" (namestring (asdf:system-relative-pathname "durations" file)))))

(defun compiles (system)
  "Return the names of the source files ASDF would compile to load SYSTEM now."
  (loop for (operation . component) in (asdf/plan:plan-actions (asdf:make-plan nil 'asdf:load-op system))
        when (and (typep operation 'asdf:compile-op) (typep component 'asdf:cl-source-file))
          collect (asdf:component-name component)))

(compiles "durations")

(touch "src/iso.lisp")

(compiles "durations")

(touch "src/durations.lisp")

(compiles "durations")

(touch "src/package.lisp")

(compiles "durations")

(asdf:load-system "durations")

(compiles "durations")
```

### What You Should See

```lisp
* (asdf:load-system "durations")
T

* (defun touch (file)
    "Wait a second, then set FILE's modification time in the durations system to now, as an edit would."
    (sleep 1)
    (uiop:run-program (list "touch" (namestring (asdf:system-relative-pathname "durations" file)))))
TOUCH

* (defun compiles (system)
    "Return the names of the source files ASDF would compile to load SYSTEM now."
    (loop for (operation . component) in (asdf/plan:plan-actions (asdf:make-plan nil 'asdf:load-op system))
          when (and (typep operation 'asdf:compile-op) (typep component 'asdf:cl-source-file))
            collect (asdf:component-name component)))
COMPILES

* (compiles "durations")
NIL

* (touch "src/iso.lisp")
NIL
NIL
0

* (compiles "durations")
("iso")

* (touch "src/durations.lisp")
NIL
NIL
0

* (compiles "durations")
("durations" "iso")

* (touch "src/package.lisp")
NIL
NIL
0

* (compiles "durations")
("package" "durations" "iso")

* (asdf:load-system "durations")
T

* (compiles "durations")
NIL
```

Nothing needed compiling at first.  A change to `iso.lisp` recompiles only `iso.lisp`, since nothing depends on it; a change to `durations.lisp` recompiles it and `iso.lisp`, which uses it; and a change to the package recompiles everything, since everything is in it.  Loading the system carried out the last plan, and afterwards there was nothing to compile again.  With `:serial t`, the order would have been the same and so would these results, since each file here really does depend on the ones before it; in a library with several independent files, it's the difference between recompiling one file and recompiling half of them.

`touch` is a Unix command; on Windows, saving the file from your editor does the same.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-06-modules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-08-tests/">Next &raquo;</a><li>
</ul>
