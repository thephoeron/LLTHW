<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Submitting to Quicklisp</li>
</ol>

## Exercise 2.29.16

# Submitting to Quicklisp


Quicklisp's library is curated by hand: every project in it was asked for by someone, in an issue on the `quicklisp/quicklisp-projects` repository on GitHub, and added by Quicklisp's maintainer, Zach Beane, who builds every project in the dist together before each release, so that the libraries in a dist work with each other.  The FAQ and its README ask for little, and every bit of it has been part of this chapter:

* An issue, not a pull request, saying briefly what the library is for, and where to get its source, a Git repository, say, and which branch or release, if not the default.
* A README, and a system definition with `:description`, `:author` and `:license`.
* A license that allows Quicklisp to redistribute the library, which an open-source license does.
* A system that loads with ASDF alone, given its dependencies, which means no `ql:quickload` in the `.asd` file: Quicklisp builds with ASDF, and users may not be using Quicklisp at all.
* A name that doesn't collide with a system already in the dist.

After that, a library that builds goes into the next dist; one that doesn't is reported back, in the issue, with the build's error.  Dists have come out months apart recently, so a library can take a while to appear, and in the meantime it loads, from its repository, as a local project, or through Ultralisp, which Extra Credit Exercise 2.29.18 describes.

### In the REPL

```lisp
(ql:quickload '("durations" "closer-mop") :silent t)

(load (asdf:system-relative-pathname "durations" "release.lisp"))

(release-checks:release-checks "durations"
  (:version)
  (:metadata :description :author :license :homepage :source-control)
  (:files "README.md" "LICENSE")
  (:documented-exports :durations)
  (:tests "run-tests.lisp"))

(search "ql:" (uiop:read-file-string (asdf:system-relative-pathname "durations" "durations.asd")))

(ql-dist:find-system "durations")

(let ((system (asdf:find-system "durations")))
  (format t "~&Please add ~A to Quicklisp.~%~%~A~%~%Source: ~A~%License: ~A~%"
          (asdf:component-name system)
          (asdf:system-description system)
          (second (asdf:system-source-control system))
          (asdf:system-license system)))
```

### What You Should See

```lisp
* (ql:quickload '("durations" "closer-mop") :silent t)
("durations" "closer-mop")

* (load (asdf:system-relative-pathname "durations" "release.lisp"))
T

* (release-checks:release-checks "durations"
    (:version)
    (:metadata :description :author :license :homepage :source-control)
    (:files "README.md" "LICENSE")
    (:documented-exports :durations)
    (:tests "run-tests.lisp"))
Release checks for durations 0.1.0:
  ok    version             version "0.1.0"
  ok    metadata            :description, :author, :license, :homepage, :source-control present
  ok    files               README.md, LICENSE present
  ok    documented-exports  every export of DURATIONS documented
  ok    tests               run-tests.lisp exited with status 0
T

* (search "ql:" (uiop:read-file-string (asdf:system-relative-pathname "durations" "durations.asd")))
NIL

* (ql-dist:find-system "durations")
NIL

* (let ((system (asdf:find-system "durations")))
    (format t "~&Please add ~A to Quicklisp.~%~%~A~%~%Source: ~A~%License: ~A~%"
            (asdf:component-name system)
            (asdf:system-description system)
            (second (asdf:system-source-control system))
            (asdf:system-license system)))
Please add durations to Quicklisp.

Read and write lengths of time as configuration files write them, such as 1h30m.

Source: https://github.com/you/durations.git
License: MIT
NIL
```

The release checks all passed, including the source repository this time, and the system definition never mentions Quicklisp.  No system named `durations` is in the dist, and the last form wrote the body of the issue from the system's own metadata, which is the metadata Quicklisp will read: the description, the place to fetch the source from, and the license.  Push the project to that repository, open an issue with that text at `https://github.com/quicklisp/quicklisp-projects/issues`, and the rest is the next dist.

Quicklisp's own documentation, its FAQ, at `https://www.quicklisp.org/beta/faq.html`, links two posts on its blog about getting a library in and the problems that keep libraries out; they're short, and worth reading before you open the issue.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-15-checking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-17-inferred/">Next &raquo;</a><li>
</ul>
