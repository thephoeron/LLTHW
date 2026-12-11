<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-command-line-utility/">Command-Line Utilities</a></li>
  <li class="active">Scripts, and Why They Shouldn't Load Quicklisp</li>
</ol>

## Exercise 1.16.6

# Scripts, and Why They Shouldn't Load Quicklisp

Parsing options by hand works, but it doesn't take long to see how much is missing: combined options like `-lw`, long names like `--words`, options that take a value, and a `--help` that explains it all.  Libraries do all of that, and you'll use one, called Clingon, from the next exercise on.  But a library raises a new question: how does your script get it?

A script started with `--script` doesn't load your init file, so Quicklisp isn't loaded.  You could load Quicklisp yourself, at the top of the script, and then load Clingon with `ql:quickload`.  It works, but as Exercise 1.13.17 said, it's good practice not to call Quicklisp from your program's source code, and a script that does shows you why.

### In the File

Create `clingon-check.lisp`:

```lisp
(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(ql:quickload "clingon" :silent t)

(format t "Clingon ~A is loaded.~%"
        (asdf:component-version (asdf:find-system "clingon")))
```

### On the Command Line

```
$ time sbcl --script hello.lisp
$ time sbcl --script clingon-check.lisp
```

### What You Should See

```
$ time sbcl --script hello.lisp
Hello from Lisp!

real	0m0.005s
user	0m0.005s
sys	0m0.000s
$ time sbcl --script clingon-check.lisp
Clingon 0.5.0 is loaded.

real	0m0.378s
user	0m0.346s
sys	0m0.032s
```

The script works, and `time` shows what it costs: Clingon and everything it depends on are loaded from scratch every time the script runs, which makes it about seventy times slower to start than `hello.lisp`.  Your times will be different, but loading the libraries will always take most of it.  The first time you run it, it's slower still, because Quicklisp may have to download Clingon and compile it.

Speed isn't the worst of it.  The script only works on a computer where Quicklisp is installed in the same place, with a dist that has Clingon in it, and a version of Clingon that works with your code; anybody who uses ocicl, as you learned to in Exercise 1.13.17, can't run it at all.  Your program has turned into a set of instructions for rebuilding your own development environment, every time it starts.

The fix is to keep two jobs apart.  While you're developing, Quicklisp belongs in your REPL, where it's perfect for loading and exploring libraries.  Your program declares what it needs in an ASDF system, as you learned in Exercises 1.13.12 to 1.13.16, and then, in Exercise 1.16.11, you'll build it into an executable that already contains everything it needs, so the people who run it don't need Quicklisp, or even Lisp.  So from here on, `lwc` is a system.

### In the File

In `~/quicklisp/local-projects/`, create a folder named `lwc`.  Inside it, create `lwc.asd`, with your own name in the `:author` line:

```lisp
(defsystem "lwc"
  :description "Count the lines, words, and characters in files."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("clingon")
  :serial t
  :components ((:file "package")
               (:file "count")))
```

Create `package.lisp`:

```lisp
(defpackage :lwc
  (:use :cl)
  (:export #:main))
```

And create `count.lisp`, with the Counting section from `lwc.lisp`:

```lisp
(in-package :lwc)

(defun split-string (string delimiter)
  (let ((end (position delimiter string)))
    (if end
        (cons (subseq string 0 end)
              (split-string (subseq string (1+ end)) delimiter))
        (list string))))

(defun split-words (line)
  (remove "" (split-string (substitute #\Space #\Tab line) #\Space)
          :test #'string=))

(defun count-stream (stream)
  (let ((lines 0) (words 0) (chars 0))
    (do ((line (read-line stream nil) (read-line stream nil)))
        ((null line) (list lines words chars))
      (incf lines)
      (incf words (length (split-words line)))
      (incf chars (1+ (length line))))))
```

### In the REPL

Start a REPL in your `cli` folder:

```lisp
(ql:quickload "lwc" :silent t)

(with-open-file (stream "radiogram.txt")
  (lwc::count-stream stream))

(lwc::split-words "Two  shirts,  one jacket.")
```

### What You Should See

```lisp
* (ql:quickload "lwc" :silent t)
("lwc")

* (with-open-file (stream "radiogram.txt")
    (lwc::count-stream stream))
(4 21 108)

* (lwc::split-words "Two  shirts,  one jacket.")
("Two" "shirts," "one" "jacket.")
```

The system loads, with Clingon, and the counting functions work just as they did in the script.  They aren't exported, so you reach them with a double colon, as you learned in Exercise 1.13.8; only `main` will be exported, because it's the only function other programs need to call.

### Your Own Utility

Make your utility a system in `local-projects`, with its own package, and move everything except the command-line handling into it.  Load it in a fresh REPL, and test the functions you moved.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-05-top-level-errors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-07-clingon-options/">Next &raquo;</a><li>
</ul>
