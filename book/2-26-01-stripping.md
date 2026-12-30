<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Shaking Trees vs. Stripping Binaries</li>
</ol>

## Exercise 2.26.1

# Shaking Trees vs. Stripping Binaries


A saved Lisp image is the heap of a running Lisp, written to a file: every package, every symbol, every function and every object anything points to.  An executable, from Exercise 1.23.11, is the same file with SBCL's runtime, a small program written in C, in front of it.  So almost all of an executable's size is the heap, and a tool like `strip`, which removes symbol tables and debugging sections from a C program's executable, can't make it smaller: the heap isn't sections `strip` knows about, and at best it would remove a little from the runtime, at worst damage the heap appended to it.

Making the image smaller means making the heap smaller, by removing what the application never uses, which is *tree-shaking*: the application is a tree, its main function the trunk, the functions it calls the branches, and everything that isn't attached falls when the tree is shaken.  The first step is to see what's there.  `census` counts the packages, symbols and functions in the image it runs in, and the size of SBCL's own core shows where an executable's size comes from.

Create `shaker.lisp`:

```lisp
;;;; shaker.lisp --- a tree-shaker for SBCL images

(defpackage :shaker
  (:use :cl)
  (:export #:census #:reachable-functions #:library-packages #:prune-functions
           #:prune-classes #:delete-packages #:clear-hooks #:shaken-toplevel #:nuke-lisp-and-die
           #:shake #:shake-error))

(in-package :shaker)

(defun census ()
  "Return a plist of the numbers of packages, symbols, and symbols naming functions in this image."
  (let ((symbols 0)
        (functions 0))
    (do-all-symbols (symbol)
      (incf symbols)
      (when (fboundp symbol)
        (incf functions)))
    (list :packages (length (list-all-packages)) :symbols symbols :functions functions)))
```

### In the REPL

```lisp
(load "shaker.lisp")

(shaker:census)

(with-open-file (in (merge-pathnames "sbcl.core" (sb-int:sbcl-homedir-pathname))
                    :element-type '(unsigned-byte 8))
  (values (round (file-length in) (* 1024 1024))))
```

### What You Should See

```lisp
* (load "shaker.lisp")
T

* (shaker:census)
(:PACKAGES 110 :SYMBOLS 35517 :FUNCTIONS 17714)

* (with-open-file (in (merge-pathnames "sbcl.core" (sb-int:sbcl-homedir-pathname))
                      :element-type '(unsigned-byte 8))
    (values (round (file-length in) (* 1024 1024))))
35
```

The image this transcript ran in had well over a hundred packages and tens of thousands of symbols, with twenty thousand or so naming functions, since it had Quicklisp and several libraries loaded; a fresh SBCL has fewer, and yours will have its own numbers.  The export list names functions the coming exercises write, which is why the package is defined in full now.

SBCL's core, the heap it starts from, is tens of megabytes, found in the directory `sb-int:sbcl-homedir-pathname` returns; its runtime, the C program, was about two megabytes on the computer these transcripts were made on, and the file `sb-ext:*runtime-pathname*` names is it, unless, as there, it's a script that starts it.  Every executable SBCL saves starts from that core, plus whatever the application loaded, and that's what there is to shake.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-00-tree-shaker/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-02-measuring/">Next &raquo;</a><li>
</ul>
