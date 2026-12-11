<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Building an Executable with ASDF</li>
</ol>

## Exercise 1.16.11

# Building an Executable with ASDF

So far, every time `lwc` runs, Lisp starts from nothing, loads Quicklisp, and loads `lwc` and Clingon.  But a Lisp image is a running program, with everything you've loaded already in it, and most implementations can save that image to disk, ready to start again exactly as it was.  Saved together with the runtime that starts it, an image becomes an *executable*: a single file that runs your program the moment it starts, with nothing to load.

Each implementation saves images its own way; in SBCL, it's `sb-ext:save-lisp-and-die`.  ASDF gives them all one interface.  Three options in your `.asd` file describe the program: `:build-operation "program-op"` says that building the system means making an executable, `:build-pathname` names the file, and `:entry-point` names the function to call when it starts, as a string, since the package doesn't exist until the system is loaded.  Then `asdf:make` loads the system and builds it.

Building the image ends the Lisp that built it, so start a fresh one just for the build, from the shell.

### In the File

Add the three options to the end of `lwc.asd`, so that it looks like this:

```lisp
(defsystem "lwc"
  :description "Count the lines, words, and characters in files."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("clingon")
  :serial t
  :components ((:file "package")
               (:file "count")
               (:file "main"))
  :build-operation "program-op"
  :build-pathname "lwc"
  :entry-point "lwc:main")
```

### On the Command Line

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(asdf:make "lwc")'
$ cp ~/quicklisp/local-projects/lwc/lwc .
$ ./lwc radiogram.txt packing-list.txt
$ ./lwc longest radiogram.txt
$ ./lwc --version
$ cat packing-list.txt | ./lwc -w
```

### What You Should See

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "lwc" :silent t)' --eval '(asdf:make "lwc")'
$ cp ~/quicklisp/local-projects/lwc/lwc .
$ ./lwc radiogram.txt packing-list.txt
       4      21     108 radiogram.txt
       4       9      66 packing-list.txt
       8      30     174 total
$ ./lwc longest radiogram.txt
      40 radiogram.txt: Your passage is booked on the next ship.
$ ./lwc --version
lwc version 1.0.0
$ cat packing-list.txt | ./lwc -w
       9 
```

The build prints nothing when it works, and leaves a file named `lwc` in your system's folder, next to `lwc.asd`, because a relative `:build-pathname` is taken relative to the system.  Copy it wherever you like: it doesn't need SBCL, Quicklisp, or your source files to run.  If you put it in a folder on your `PATH`, such as `~/.local/bin` on most Linux systems, you can run it as `lwc` from anywhere, just like `wc`.

`:entry-point` names a function of no arguments, which is why `main` has always taken none and asked `uiop:command-line-arguments` for the arguments.  When the executable starts, SBCL's runtime leaves your arguments alone, even `--help` and `--version`, which it would otherwise read as its own.

Before ASDF could do this, many Lispers used Buildapp, written by Zach Beane, the author of Quicklisp, to build executables from SBCL and Clozure CL.  You'll still see it in older tutorials and Makefiles.  It works, but it hasn't been updated since 2015, and it only supports those two implementations; `program-op` works with any implementation that ASDF knows how to save an image for.

<!-- To be verified by the author (2026-12-11): that program-op adds the .exe type to the executable's name on Windows; Claude could not check ASDF's source or run SBCL on Windows. -->

On Windows, the executable gets the `.exe` type that Windows expects, and you run it as `lwc.exe`, or just `lwc`.

### Your Own Utility

Add the three options to your utility's `.asd` file, build it, and run it from a different folder.  Time it with `time`, and compare that with the development command from Exercise 1.16.8.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-10-sub-commands/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-12-inside-executables/">Next &raquo;</a><li>
</ul>
