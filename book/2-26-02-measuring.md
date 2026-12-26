<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Measuring Images</li>
</ol>

## Exercise 2.26.2

# Measuring Images


Shaking an image destroys it, as far as being a working development environment goes, so the experiments in this chapter all happen in a separate SBCL, started from Lisp with `uiop:run-program`, as Exercise 2.24.19 did.  `sbcl` runs one, without your init files, so that it starts the same way every time, gives it a string as its standard input, and returns what it printed and its exit code; `run-core` starts one from a saved image instead, which is how a saved application is tested.

The application is `tally`, a word counter in the spirit of Chapter 1.23's, which uses one function from `cl-ppcre` to split lines into words.  Its file also loads three other libraries it doesn't use at all, `alexandria`, `local-time` and `drakma`, the way a real application's image collects libraries that were loaded for development, or for one feature, or by a dependency.  A line beginning with `!` makes it signal an error, which Exercise 2.26.9 needs.

Create `tally.lisp`:

```lisp
;;;; tally.lisp --- a small application, in an image with more libraries than it needs

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload '("cl-ppcre" "alexandria" "local-time" "drakma") :silent t)

(defpackage :tally
  (:use :cl)
  (:export #:main #:count-words))

(in-package :tally)

(defun count-words (line)
  "Return the number of words in LINE, separated by whitespace; a line beginning with ! is an error."
  (when (and (plusp (length line)) (char= (char line 0) #\!))
    (error "Tally doesn't know the command ~S." line))
  (length (ppcre:split "\\s+" (string-trim " " line))))

(defun main ()
  "Count the words on standard input, and print the total."
  (let ((total 0))
    (loop for line = (read-line *standard-input* nil)
          while line
          do (incf total (count-words line)))
    (format t "~D~%" total)))
```

Create `builder.lisp`:

```lisp
;;;; builder.lisp --- running a separate SBCL to build and measure images

(defun sbcl (input &rest arguments)
  "Run a new SBCL with ARGUMENTS, without its init files, giving it INPUT, a string, on standard
input, and return what it printed on standard output, and on standard error, and its exit code."
  (uiop:run-program (append (list "sbcl" "--noinform" "--non-interactive" "--no-sysinit" "--no-userinit")
                            arguments)
                    :input (make-string-input-stream input)
                    :output :string :error-output :string :ignore-error-status t
                    :directory *default-pathname-defaults*))

(defun run-core (core input)
  "Run the image saved in CORE, giving it INPUT on standard input, and return what it printed on
standard output and standard error, and its exit code."
  (uiop:run-program (list "sbcl" "--core" core "--noinform")
                    :input (make-string-input-stream input)
                    :output :string :error-output :string :ignore-error-status t
                    :directory *default-pathname-defaults*))

(defun megabytes (file)
  "Return the size of FILE in megabytes, to one decimal place."
  (/ (round (with-open-file (in file :element-type '(unsigned-byte 8)) (file-length in)) 104857.6) 10.0))

(defun last-value (output)
  "Return the last form printed in OUTPUT, a string, read as data."
  (let ((*read-eval* nil))
    (with-input-from-string (in output)
      (loop with value = nil
            for form = (read in nil in)
            until (eq form in)
            do (setf value form)
            finally (return value)))))
```

Create `plain.lisp`:

```lisp
;;;; plain.lisp --- save the tally application without shaking it

(load "tally.lisp")

(sb-ext:save-lisp-and-die "plain.core" :toplevel (lambda () (tally:main) (sb-ext:exit)))
```

Create `bare.lisp`:

```lisp
;;;; bare.lisp --- save SBCL with nothing loaded, to compare

(sb-ext:save-lisp-and-die "bare.core")
```

### In the REPL

```lisp
(load "builder.lisp")

(nth-value 2 (sbcl "" "--load" "bare.lisp"))

(nth-value 2 (sbcl "" "--load" "plain.lisp"))

(list (megabytes "bare.core") (megabytes "plain.core"))

(run-core "plain.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (nth-value 2 (sbcl "" "--load" "bare.lisp"))
0

* (nth-value 2 (sbcl "" "--load" "plain.lisp"))
0

* (list (megabytes "bare.core") (megabytes "plain.core"))
(35.1 52.7)

* (run-core "plain.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
"9
"
""
0
```

Both images were saved, each SBCL exiting with code 0.  SBCL with nothing loaded saved a core of the size of its own, and the tally application, with Quicklisp and four libraries, saved one about eighteen megabytes larger, for a program whose own code is a dozen lines.  Started from its image, tally counted nine words, printed nothing on standard error, and exited with code 0.

That difference, between the bare core and the application's, is what this chapter's tree-shaker goes after.  SBCL's own core could be shaken too, in principle; in practice, SBCL's runtime and compiler reach into so much of it, in ways a walk over code can't see, that pruning it from outside breaks the image in ways that are hard to find, and the libraries are where an application's own excess is.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-01-stripping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-03-roots/">Next &raquo;</a><li>
</ul>
