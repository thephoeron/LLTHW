<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">What Makes a Library Useful</li>
</ol>

## Exercise 2.29.1

# What Makes a Library Useful


A library is worth publishing when it does one job other programs need done, does it completely, and asks as little as it can of the programs that use it: few dependencies, a small interface, documented behaviour, and errors a caller can handle.  It's worth publishing *yourself* when nobody has published it already, or when what's there does a different job, and the first step is to look.  Quicklisp can search the systems in its dists by name, with `ql:system-apropos-list`, and tell you what each one depends on.

This chapter's library reads and writes lengths of time the way configuration files and command lines write them, `30s`, `1h30m`, `2d 4h`, as a number of seconds, and back again.  Programs need that for timeouts, intervals and retention periods, and usually write it again each time, a little differently.  The search below is in the Quicklisp dist; if you've added Ultralisp, as Extra Credit Exercise 2.29.18 does, `system-apropos-list` searches it too, so the search keeps only the Quicklisp dist's systems, by the dist each system belongs to.

### In the REPL

```lisp
(defun quicklisp-systems-named (string)
  "Return the names of the systems in the Quicklisp dist whose names contain STRING."
  (remove-duplicates (mapcar #'ql-dist:name
                             (remove-if-not (lambda (system)
                                              (string= "quicklisp" (ql-dist:name (ql-dist:dist system))))
                                            (ql:system-apropos-list string)))
                     :test #'string=))

(quicklisp-systems-named "duration")

(ql-dist:required-systems (ql-dist:find-system "local-time-duration"))

(ql-dist:find-system "durations")

(ql-dist:version (ql-dist:find-dist "quicklisp"))
```

### What You Should See

```lisp
* (defun quicklisp-systems-named (string)
    "Return the names of the systems in the Quicklisp dist whose names contain STRING."
    (remove-duplicates (mapcar #'ql-dist:name
                               (remove-if-not (lambda (system)
                                                (string= "quicklisp" (ql-dist:name (ql-dist:dist system))))
                                              (ql:system-apropos-list string)))
                       :test #'string=))
QUICKLISP-SYSTEMS-NAMED

* (quicklisp-systems-named "duration")
("cl-postgres+local-time-duration" "local-time-duration" "mp3-duration"
 "mp3-duration-test")

* (ql-dist:required-systems (ql-dist:find-system "local-time-duration"))
("local-time" "alexandria" "esrap")

* (ql-dist:find-system "durations")
NIL

* (ql-dist:version (ql-dist:find-dist "quicklisp"))
"2026-11-29"
```

The Quicklisp dist of 2026-11-29 has two kinds of duration library already: `local-time-duration`, and its connector to PostgreSQL, which represent lengths of time as objects that work with the `local-time` library's timestamps, and one for reading the length of an MP3 file.  `local-time-duration` depends on `local-time`, `alexandria` and `esrap`, a parser library, which is right for its job, adding durations to timestamps, and more than a program that only needs to read `1h30m` from a configuration file wants to load.  And no system is called `durations`, so the name is free.

That settles the library's scope: strings in, seconds out, and back, with no dependencies of its own to start with, and a condition a caller can handle when a string can't be read.  Names matter, too: a system's name is global, in every dist it's in, and one that's already taken, even in a different dist, will collide with it in somebody's image.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-00-packaging-libs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-02-writing/">Next &raquo;</a><li>
</ul>
