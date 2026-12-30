<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Unnecessary Run-Time Packages</li>
</ol>

## Exercise 2.26.7

# Unnecessary Run-Time Packages


A library is more than its functions.  Its classes are registered by name, in a table `find-class` reads, and their methods are attached to standard generic functions such as `print-object` and `initialize-instance`, which belong to the `common-lisp` package and are never pruned, so they keep every method, and every method keeps its class.  Its package keeps every symbol, and every symbol its value, its property list and its documentation.  And libraries hook themselves into SBCL itself: ASDF adds a function to `sb-ext:*module-provider-functions*` so that `require` can load systems, and others add start-up and exit hooks.

The build keeps the shaker's own package as well as tally's, since it calls the shaker's functions after pruning, and Exercise 2.26.9 comes back to why.  `prune-classes` removes a library's methods on the standard generic functions, and then its classes; `delete-packages` deletes the library packages, after unusing them from any package that uses them, which `delete-package` would otherwise refuse; and `clear-hooks` forgets the hooks.  With its packages gone, a library's symbols belong to no package, and anything only they held up goes with them at the next full collection.

Add to the end of `shaker.lisp`:

```lisp
(defun prune-classes (packages)
  "Remove the classes named in PACKAGES, and their methods on the standard generic functions, and
return how many classes were removed."
  (let ((removed 0))
    (sb-ext:without-package-locks
      (dolist (generic (list #'print-object #'make-load-form #'initialize-instance #'shared-initialize
                             #'reinitialize-instance #'describe-object #'documentation))
        (dolist (method (sb-mop:generic-function-methods generic))
          (when (some (lambda (specializer)
                        (and (typep specializer 'class)
                             (member (symbol-package (class-name specializer)) packages)))
                      (sb-mop:method-specializers method))
            (remove-method generic method))))
      (dolist (package packages)
        (do-symbols (symbol package)
          (when (and (eq (symbol-package symbol) package) (find-class symbol nil))
            (setf (find-class symbol) nil)
            (incf removed)))))
    removed))

(defun delete-packages (packages)
  "Delete PACKAGES, after unusing them from every package that uses them, and return how many were deleted."
  (sb-ext:without-package-locks
    (dolist (package packages)
      (dolist (user (package-used-by-list package))
        (unuse-package package user)))
    (count-if (lambda (package) (ignore-errors (delete-package package))) packages)))

(defun clear-hooks ()
  "Forget the hooks that loaded libraries leave in SBCL's start-up, exit and module loading."
  (setf sb-ext:*module-provider-functions* '()
        sb-ext:*init-hooks* '()
        sb-ext:*exit-hooks* '()))
```

Create `shaken.lisp`:

```lisp
;;;; shaken.lisp --- save the tally application with its unreachable libraries shaken out

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(let ((live (shaker:reachable-functions (list #'tally:main)))
      (packages (shaker:library-packages '("TALLY" "SHAKER"))))
  (print (list :pruned (shaker:prune-functions packages live)
               :classes (shaker:prune-classes packages)
               :packages (shaker:delete-packages packages)))
  (shaker:clear-hooks)
  (print (shaker:census)))

(finish-output)

(sb-ext:gc :full t)

(sb-ext:save-lisp-and-die "shaken.core" :toplevel (lambda () (tally:main) (sb-ext:exit)))
```

### In the REPL

```lisp
(load "builder.lisp")

(defparameter *build* (multiple-value-list (sbcl "" "--load" "shaken.lisp")))

(third *build*)

(subseq (first *build*) 0 (search "[" (first *build*)))

(list (megabytes "bare.core") (megabytes "plain.core") (megabytes "pruned.core") (megabytes "shaken.core"))

(run-core "shaken.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (defparameter *build* (multiple-value-list (sbcl "" "--load" "shaken.lisp")))
*BUILD*

* (third *build*)
0

* (subseq (first *build*) 0 (search "[" (first *build*)))
"
(:PRUNED 3020 :CLASSES 467 :PACKAGES 96)
(:PACKAGES 42 :SYMBOLS 31532 :FUNCTIONS 14956) "

* (list (megabytes "bare.core") (megabytes "plain.core") (megabytes "pruned.core") (megabytes "shaken.core"))
(35.1 52.7 49.9 44.1)

* (run-core "shaken.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
"9
"
""
0
```

Hundreds of classes and nearly a hundred packages were removed, and the census of the shaken image is close to a fresh SBCL's, with the standard packages, SBCL's own, and tally's.  The saved image is smaller than the pruned one, and about half the libraries' size is gone, and tally still counts nine words.

The other half is still there.  Some of it is code tally does reach, `cl-ppcre`'s scanners; some is held by things the shaker doesn't know to cut, caches inside SBCL's object system, type definitions, compiled method combinations, and the shaker can't tell those apart from things SBCL needs.  The next exercise asks the collector which objects survived.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-06-pruning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-08-gc/">Next &raquo;</a><li>
</ul>
