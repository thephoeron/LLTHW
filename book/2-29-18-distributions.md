<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Other Distributions</li>
</ol>

## Extra Credit Exercise 2.29.18

# Other Distributions


Quicklisp's dist is curated and built as a whole, and released when its maintainer releases it, which recently has meant months apart.  Two other ways of distributing Lisp libraries trade some of that care for speed.

*Ultralisp* is a Quicklisp-compatible dist, so the Quicklisp client installs from it like any other, after `(ql-dist:install-dist "http://dist.ultralisp.org/" :prompt nil)`.  Its maintainers build it every few minutes from the projects' own repositories, so a project added to it, by its author, on its web site, `https://ultralisp.org/`, is available almost at once, and every push is in the next build.  What it gives up is the guarantee that everything in it builds together, and, once it's installed, it supplies the same systems as Quicklisp's dist, newer versions of some of them, and the Quicklisp client takes each system from the dist with the highest preference.  A program that loaded happily yesterday can load a newer library today, which is a reason to install Ultralisp deliberately, and to know which dist each of your dependencies is coming from.

*ocicl* is a separate tool, with a command line of its own, that distributes systems as packages in OCI registries, the same kind of registry that holds container images, signed and checked, and keeps a project's systems in a directory of the project's own, so that each project can have its own versions.  It's a different model from Quicklisp's, closer to package managers in other languages, and its own documentation, at `https://github.com/ocicl/ocicl`, explains it; to add a library, you open an issue there.

This environment has Ultralisp installed alongside Quicklisp's dist, which shows how the two interact.

### In the REPL

```lisp
(mapcar (lambda (dist) (list (ql-dist:name dist) (ql-dist:version dist) (ql-dist:preference dist)))
        (ql-dist:all-dists))

(mapcar (lambda (system) (list (ql-dist:name (ql-dist:dist system)) (ql-dist:name (ql-dist:release system))))
        (remove "fiveam" (ql:system-apropos-list "fiveam") :key #'ql-dist:name :test-not #'string=))

(ql-dist:name (ql-dist:dist (ql-dist:find-system "fiveam")))

(ql-dist:find-system "humanize-duration")

(ql-dist:name (ql-dist:dist (ql-dist:find-system "humanize-duration")))
```

### What You Should See

```lisp
* (mapcar (lambda (dist) (list (ql-dist:name dist) (ql-dist:version dist) (ql-dist:preference dist)))
          (ql-dist:all-dists))
(("quicklisp" "2026-11-29" 4007016790)
 ("ultralisp" "20261224180500" 4007019476))

* (mapcar (lambda (system) (list (ql-dist:name (ql-dist:dist system)) (ql-dist:name (ql-dist:release system))))
          (remove "fiveam" (ql:system-apropos-list "fiveam") :key #'ql-dist:name :test-not #'string=))
(("quicklisp" "fiveam") ("ultralisp" "sionescu-fiveam"))

* (ql-dist:name (ql-dist:dist (ql-dist:find-system "fiveam")))
"ultralisp"

* (ql-dist:find-system "humanize-duration")
#<QL-DIST:SYSTEM humanize-duration / 40ants-humanize-duration-20260822220805 / ultralisp 20261224180500>

* (ql-dist:name (ql-dist:dist (ql-dist:find-system "humanize-duration")))
"ultralisp"
```

Both dists are installed, Quicklisp's dated 2026-11-29 and Ultralisp's built today, and Ultralisp's preference is higher, since it was installed later.  Both supply FiveAM, from different releases, and `ql-dist:find-system`, which is what `ql:quickload` uses, takes it from Ultralisp: this chapter's tests have been running against Ultralisp's FiveAM all along, which is worth knowing, and easy not to.  `humanize-duration`, one of the libraries Exercise 2.29.1's search left out, is only in Ultralisp.

To make Quicklisp's dist win again, give it the higher preference, `(setf (ql-dist:preference (ql-dist:find-dist "quicklisp")) ...)`, with a number above Ultralisp's; to stop using Ultralisp, `ql-dist:disable` it.  Whichever you choose for your own work, test a library you publish with the dist its users are most likely to have, which for a library in Quicklisp is Quicklisp's.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-17-inferred/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-00-review/">Next &raquo;</a><li>
</ul>
