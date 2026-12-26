<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">The Quicklisp Package Manager</li>
</ol>

## Exercise 1.12.17

# The Quicklisp Package Manager

ASDF builds systems that are already on your computer.  *Quicklisp* finds and downloads them.  It runs inside your Lisp image rather than from the command line: `ql:quickload` loads a system the way `asdf:load-system` does, but first it downloads and installs any system in the dependency tree that you don't have yet.  The systems it offers come from a *dist*, a curated collection whose libraries are checked to build together, and which is updated from time to time.

Quicklisp isn't the only way to get Common Lisp libraries.  *Ultralisp* is a second dist for Quicklisp that updates every few minutes, so it carries newer versions and libraries that aren't in the main dist yet.  And *ocicl* is a separate tool that downloads libraries from a container registry and records their exact versions in your project.

### In the File

Add a dependency on the popular utility library Alexandria to `my-new-project.asd`:

```lisp
(defsystem "my-new-project"
  :description "My first ASDF system."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("uiop" "alexandria")
  :components ((:file "packages")
               (:module "src"
                :depends-on ("packages")
                :components ((:file "utils")
                             (:file "api" :depends-on ("utils"))))
               (:file "my-new-project" :depends-on ("packages"))))
```

Add `greet-all` to the exports in `packages.lisp`:

```lisp
(defpackage :my-new-project
  (:use :cl)
  (:export #:greet #:greet-loudly #:greet-all))
```

And add this function to the end of `my-new-project.lisp`:

```lisp
(defun greet-all (&rest names)
  (mapcar #'greet (alexandria:flatten names)))
```

### What You Should See

In a fresh Lisp session:

```lisp
* (asdf:load-system "my-new-project")
;; Error (ERROR): Component "alexandria" not found, required by #<SYSTEM "my-new-project">

* (ql:quickload "my-new-project")
To load "my-new-project":
  Load 1 ASDF system:
    my-new-project
; Loading "my-new-project"
To load "alexandria":
  Load 1 ASDF system:
    asdf
  Install 1 Quicklisp release:
    alexandria
; Fetching #<URL "http://beta.quicklisp.org/archive/alexandria/2026-11-29/alexandria-20261129-git.tgz">
; 55.97KB
==================================================
57,314 bytes in 0.00 seconds (0.00KB/sec)
; Loading "alexandria"
[package alexandria]..............................
[package alexandria-2]
To load "my-new-project":
  Load 1 ASDF system:
    my-new-project
; Loading "my-new-project"
[package my-new-project]
("my-new-project")

* (my-new-project:greet-all "Jim" '("Frank" "Willis"))
("Hello, Jim!" "Hello, Frank!" "Hello, Willis!")

* (ql-dist:install-dist "http://dist.ultralisp.org/" :prompt nil)
; Fetching #<URL "http://dist.ultralisp.org/">
; 0.43KB
==================================================
443 bytes in 0.00 seconds (0.00KB/sec)
Installing dist "ultralisp" version "20261202052000".
; Fetching #<URL "http://dist.ultralisp.org/ultralisp/20261202052000/releases.txt">
; 539.12KB
==================================================
552,063 bytes in 0.53 seconds (1013.39KB/sec)
; Fetching #<URL "http://dist.ultralisp.org/ultralisp/20261202052000/systems.txt">
; 723.04KB
==================================================
740,394 bytes in 0.52 seconds (1390.46KB/sec)
#<QL-DIST:DIST ultralisp 20261202052000>

* (mapcar #'ql-dist:name (ql-dist:all-dists))
("quicklisp" "ultralisp")
```

The first form is the counterexample from Exercise 1.12.13 again: Alexandria isn't on your computer yet, so ASDF can't load your system.  `ql:quickload` can.  It found that `my-new-project` needs Alexandria, downloaded and installed it, loaded it, and then loaded your system, printing its progress as it went.  If you already have Alexandria, Quicklisp skips the download; and the dates, sizes and timings you see will be different.  `greet-all` uses `alexandria:flatten` to accept names in nested lists.

`ql-dist:install-dist` adds Ultralisp to Quicklisp, and `ql-dist:all-dists` confirms that you now have two dists.  From now on, `ql:quickload` can find systems in either one.  The version of Ultralisp you see will be newer, because it changes every few minutes.

### On the Command Line

<!-- To be verified (2026-12-05): these steps follow ocicl's README; they have not been run here, because ocicl's registry, ghcr.io, could not be reached from the session that revised this exercise. -->

ocicl is installed as a separate program.  On Debian, Ubuntu or Fedora Linux, add ocicl's package repository as its README explains, and then install it with `sudo apt install ocicl` or `sudo dnf install ocicl`; with Homebrew, on macOS, Linux or Windows WSL, install it with `brew install ocicl`.  The README also explains how to build it from source with SBCL.  Then run its mandatory setup step:

```
ocicl setup
```

`ocicl setup` installs a small library, `ocicl-runtime`, and prints a few lines of Lisp for you to add to your Lisp's startup file, which for SBCL is `~/.sbclrc`.  From then on, when ASDF can't find a system, the runtime asks ocicl to download it.  You can also download systems ahead of time from your project's folder, as in `ocicl install alexandria`.  ocicl keeps the systems it downloads in an `ocicl` folder inside your project, and records their exact versions in a file named `ocicl.csv`, so that everyone who builds your project gets the same versions.

Each of the three has its place.  Quicklisp's main dist is the most widely used, and its libraries are checked to build together; Ultralisp gets you the newest code; and ocicl pins exact versions for each project.  You can follow the rest of this book with Quicklisp alone.

It's good practice not to call Quicklisp or ocicl from your Lisp source code.  Declare your dependencies in your `.asd` file and load your system with ASDF; that way, anyone can build your project with whichever tool they prefer.  Quicklisp's Lisp interface is perfect for the REPL, though: now you can load the library you created in this chapter into any new Lisp session with a single form, and start playing with it right away.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-16-serial/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-00-conditionals/">Next &raquo;</a><li>
</ul>
