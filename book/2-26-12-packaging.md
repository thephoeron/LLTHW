<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Packaging the Tree-Shaker</li>
</ol>

## Exercise 2.26.12

# Packaging the Tree-Shaker


A tool used from build scripts belongs in a system, so a build can load it by name with ASDF, as Chapter 1.13 packaged libraries.  `shaker.asd` declares the system, with one file, and depends on `sb-introspect`, which SBCL's contrib modules provide as ASDF systems too, so that loading the shaker loads what it needs without a separate `require`.  The system is SBCL-only, since everything it does is, and says so in its description, which is the honest place to say it.

A build script then loads the application, loads the shaker with `asdf:load-system`, after telling ASDF where to find it with `asdf:load-asd`, and shakes, this time saving an *executable*, the runtime and the shaken image in one file, which runs like any other program, as Exercise 1.23.11's did.

Create `shaker.asd`:

```lisp
;;;; shaker.asd --- a tree-shaker for SBCL images

(asdf:defsystem "shaker"
  :description "A tree-shaker for SBCL images: prunes the library code an application can't reach."
  :license "MIT"
  :version "0.1.0"
  :depends-on ("sb-introspect")
  :components ((:file "shaker")))
```

Create `build.lisp`:

```lisp
;;;; build.lisp --- build a shaken tally executable with the shaker system

(load "tally.lisp")

(asdf:load-asd (merge-pathnames "shaker.asd" *default-pathname-defaults*))

(asdf:load-system "shaker")

(shaker:shake
  (:roots tally:main)
  (:keep "TALLY")
  (:toplevel tally:main)
  (:output "tally")
  (:executable t))
```

### In the REPL

```lisp
(load "builder.lisp")

(nth-value 2 (sbcl "" "--load" "build.lisp"))

(megabytes "tally")

(uiop:run-program (list (namestring (merge-pathnames "tally" *default-pathname-defaults*)))
                  :input (make-string-input-stream (format nil "that's one small step for a man~%"))
                  :output :string :error-output :string :ignore-error-status t)
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (nth-value 2 (sbcl "" "--load" "build.lisp"))
0

* (megabytes "tally")
46.2

* (uiop:run-program (list (namestring (merge-pathnames "tally" *default-pathname-defaults*)))
                    :input (make-string-input-stream (format nil "that's one small step for a man~%"))
                    :output :string :error-output :string :ignore-error-status t)
"7
"
""
0
```

The build loaded the shaker as a system and saved an executable, a little larger than the shaken core, by the size of SBCL's runtime, which is now inside it.  Run like any program, with no `sbcl` command in front of it, it counted seven words and exited with code 0.

That's a tree-shaker you can use on your own applications, with the limits the chapter found: it removes the library code an application can't reach by name, it can't see what an application reaches by other means, so anything reached that way has to be kept by package, and it leaves SBCL itself alone.  Test the shaken program as thoroughly as the original, since the shaker's mistakes only show when the program runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-11-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-13-engine/">Next &raquo;</a><li>
</ul>
