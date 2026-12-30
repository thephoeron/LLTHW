<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Pruning Trees</li>
</ol>

## Exercise 2.26.6

# Pruning Trees


With the walk done, pruning is the easy part: every function named in a library's package that the walk didn't reach loses its definition, with `fmakunbound`, and the collector takes it once nothing else holds it.  `library-packages` decides which packages count as libraries: everything except the standard packages, SBCL's own, whose names begin with `SB-`, and any the caller says to keep, which is how the application's own package is spared, along with anything the application reaches by name.  Macros and special operators are left alone, since compiled code never calls them.

Libraries often lock their packages, as SBCL locks its own, against redefining or removing their functions by accident.  This is no accident, so `prune-functions` does its work inside `sb-ext:without-package-locks`.

The pruning runs in a separate SBCL, from a script that loads tally, loads the shaker, prunes, collects and saves, and prints what it did along the way.

Add to the end of `shaker.lisp`:

```lisp
(defun library-packages (keep)
  "Return the packages that aren't SBCL's own, the standard ones, or named in KEEP, a list of strings."
  (remove-if (lambda (package)
               (let ((name (package-name package)))
                 (or (member name (append '("COMMON-LISP" "COMMON-LISP-USER" "KEYWORD") keep)
                             :test #'string=)
                     (and (> (length name) 3) (string= "SB-" name :end2 3)))))
             (list-all-packages)))

(defun prune-functions (packages live)
  "Remove the definitions of the functions named in PACKAGES that aren't in LIVE, a hash table of
functions, and return how many were removed."
  (let ((removed 0))
    (sb-ext:without-package-locks
      (dolist (package packages)
        (do-symbols (symbol package)
          (when (and (eq (symbol-package symbol) package)
                     (fboundp symbol)
                     (not (special-operator-p symbol))
                     (not (macro-function symbol))
                     (not (gethash (fdefinition symbol) live)))
            (fmakunbound symbol)
            (incf removed)))))
    removed))
```

Create `pruned.lisp`:

```lisp
;;;; pruned.lisp --- save the tally application with its unreachable library functions pruned

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(let ((live (shaker:reachable-functions (list #'tally:main)))
      (packages (shaker:library-packages '("TALLY"))))
  (print (list :reachable (hash-table-count live) :library-packages (length packages)
               :pruned (shaker:prune-functions packages live))))

(finish-output)

(sb-ext:gc :full t)

(sb-ext:save-lisp-and-die "pruned.core" :toplevel (lambda () (tally:main) (sb-ext:exit)))
```

### In the REPL

```lisp
(load "builder.lisp")

(defparameter *build* (multiple-value-list (sbcl "" "--load" "pruned.lisp")))

(third *build*)

(subseq (first *build*) 0 (search "[" (first *build*)))

(list (megabytes "plain.core") (megabytes "pruned.core"))

(run-core "pruned.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (defparameter *build* (multiple-value-list (sbcl "" "--load" "pruned.lisp")))
*BUILD*

* (third *build*)
0

* (subseq (first *build*) 0 (search "[" (first *build*)))
"
(:REACHABLE 90 :LIBRARY-PACKAGES 97 :PRUNED 3024) "

* (list (megabytes "plain.core") (megabytes "pruned.core"))
(52.7 49.9)

* (run-core "pruned.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
"9
"
""
0
```

The walk reached a few dozen functions, the libraries came to nearly a hundred packages, Quicklisp's and ASDF's among them, and around three thousand functions in them were pruned.  The pruned image is a few megabytes smaller than the plain one, and still counts the same nine words.

A few megabytes out of the twenty the libraries added is less than you might hope, and the next exercise shows why: a function isn't the only thing a library leaves in an image, and a pruned function's name, its documentation and its class definitions can all still be there, holding things up.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-05-more-walking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-07-packages/">Next &raquo;</a><li>
</ul>
