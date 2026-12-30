<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">What SBCL Remembers</li>
</ol>

## Extra Credit Exercise 2.26.16

# What SBCL Remembers


Exercise 2.26.7 left about half of the libraries' weight in the image, and could only guess at what was holding it there.  You don't have to guess.  `sb-ext:search-roots` takes a weak pointer, and finds a chain of references from a root of the heap to the object that it points at.  With `:print nil`, it returns the chain as data, and `holders.lisp` uses that to find out what's holding a class from `drakma`, which `tally` has never had any use for.

Create `holders.lisp`:

```lisp
;;;; holders.lisp --- what holds one of drakma's classes in the shaken image of Exercise 2.26.7

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(defparameter *cookie* (sb-ext:make-weak-pointer (find-class 'drakma:cookie))
  "A weak pointer to a class that tally has no use for.")

(let ((live (shaker:reachable-functions (list #'tally:main)))
      (packages (shaker:library-packages '("TALLY" "SHAKER"))))
  (shaker:prune-functions packages live)
  (shaker:prune-classes packages)
  (shaker:delete-packages packages)
  (shaker:clear-hooks))

(sb-ext:gc :full t)

(print (loop for step in (first (sb-ext:search-roots *cookie* :criterion :oldest :print nil))
             when (consp step)
               collect (type-of (car step))))
```

The answer, as you'll see below, is SBCL's own type system, which has a *classoid* for each class, and a table in each classoid of all its subtypes.  There are a few more tables like it.  SBCL also remembers every function whose name is a list instead of a symbol, which includes the function of every method, and it remembers which slots are used together, so that it can find them quickly.  None of them are weak, and none are part of any interface that you're meant to use, so be warned: **this code is written for SBCL 2.6.11**, by reading its source code, and any later version is free to break it.

The table of names needs the most care.  It's a hash table of a simple kind, in which a name that's not in its proper place will be somewhere further along, and the search for it stops at the first empty place.  If you only blanked out the names you didn't want, SBCL could lose track of some of the others, so `forget-names` starts again with an empty table, and has SBCL put back every name that's staying.  A comment beside this table, in SBCL's own source code, says that whoever wrote it had hoped to let the garbage collector clear it out, and couldn't get it to work.

Create `links.lisp`:

```lisp
;;;; links.lisp --- making SBCL 2.6.11 forget what it remembers about a library

(in-package :shaker)

(export '(forget-library))

(defun forget-types (packages)
  "Remove PACKAGES' types from the tables that SBCL keeps of each type's subtypes, and return how many entries went."
  (let ((seen (make-hash-table :test 'eq))
        (forgotten 0))
    (labels ((subtypes (type)
               (let ((table (sb-kernel:classoid-subclasses type)))
                 (if (hash-table-p table)
                     (loop for subtype being the hash-keys of table collect subtype)
                     (mapcar #'car table))))
             (visit (type)
               (unless (gethash type seen)
                 (setf (gethash type seen) t)
                 (dolist (subtype (subtypes type))
                   (visit subtype)
                   (when (library-name-p (sb-kernel:classoid-name subtype) packages)
                     (sb-kernel::remove-subclassoid subtype type)
                     (incf forgotten))))))
      (visit (sb-kernel:find-classoid t)))
    forgotten))

(defun forget-names (packages)
  "Remove PACKAGES' functions from SBCL's table of functions whose names are lists, and return how many went."
  (let ((definitions (remove-if-not #'sb-kernel:fdefn-p (car sb-impl::*fdefns*)))
        (forgotten 0))
    (setf sb-impl::*fdefns* (cons (make-array 128 :initial-element 0) 0))
    (loop for definition across definitions
          for name = (sb-kernel:fdefn-name definition)
          do (if (library-name-p name packages)
                 (incf forgotten)
                 (sb-impl::get-fancily-named-fdefn name (constantly definition))))
    forgotten))

(defun forget-slots (packages)
  "Clear the tables with which SBCL speeds up slot access, and remove PACKAGES' slot names from the lists it keeps for them."
  (clrhash sb-pcl::*pv-tables*)
  (let ((names '()))
    (sb-int:map-hashset (lambda (slots) (when (library-name-p slots packages) (push slots names)))
                        sb-pcl::*slot-name-lists*)
    (dolist (slots names)
      (sb-int:hashset-remove sb-pcl::*slot-name-lists* slots))))

(defun forget-library (packages)
  "Break every link that we know SBCL keeps to PACKAGES, and return how many types and names it forgot."
  (sb-ext:without-package-locks
    (break-method-links packages)
    (break-class-links packages)
    (forget-slots packages)
    (sb-impl::drop-all-hash-caches)
    (list :types (forget-types packages) :names (forget-names packages))))
```

`forget-library` doesn't replace the chapter's shaker.  It goes first, and makes SBCL forget about the libraries, so that `nuke-lisp-and-die` can get rid of more of them.  There's no need to restore any links this time, because walking the code has already decided what stays.

Create `deep.lisp`:

```lisp
;;;; deep.lisp --- the tally application, shaken out of SBCL's memory as well

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(load "collector.lisp")

(load "links.lisp")

(print (shaker:forget-library (shaker:library-packages '("TALLY" "SHAKER"))))

(terpri)

(shaker:nuke-lisp-and-die :roots (list #'tally:main) :keep '("TALLY")
                          :toplevel #'tally:main :output "deep.core")
```

A tree-shaker's output has to be tested on something harder than counting words, so shake the text adventure from Exercise 2.26.13 in the same way.

Create `deep-warrens.lisp`:

```lisp
;;;; deep-warrens.lisp --- the text adventure, shaken out of SBCL's memory as well

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload "closer-mop" :silent t)

(load "../engine/engine.lisp")

(load "../engine/script.lisp")

(build-world (check-script (read-script "../engine/luna.game")))

(require :sb-introspect)

(load "shaker.lisp")

(load "collector.lisp")

(load "links.lisp")

(shaker:forget-library (shaker:library-packages '("SHAKER")))

(shaker:shake
  (:roots play)
  (:toplevel play)
  (:output "deep-warrens.core"))
```

### In the REPL

```lisp
(load "builder.lisp")

(last-value (sbcl "" "--load" "holders.lisp"))

(defparameter *build* (multiple-value-list (sbcl "" "--load" "deep.lisp")))

(list (third *build*) (read-from-string (first *build*)))

(mapcar #'megabytes '("bare.core" "plain.core" "shaken.core" "deep.core"))

(run-core "deep.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))

(nth-value 2 (sbcl "" "--load" "deep-warrens.lisp"))

(list (megabytes "warrens.core") (megabytes "deep-warrens.core"))

(defparameter *moves*
  (format nil "~{~A~%~}" '("north" "use terminal" "take pass-card" "south"
                           "use pass-card on pressure-door" "east" "east")))

(string= (run-core "warrens.core" *moves*) (run-core "deep-warrens.core" *moves*))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (last-value (sbcl "" "--load" "holders.lisp"))
(SB-IMPL::GENERAL-HASH-TABLE (SIMPLE-VECTOR 653) SB-KERNEL:STANDARD-CLASSOID)

* (defparameter *build* (multiple-value-list (sbcl "" "--load" "deep.lisp")))
*BUILD*

* (list (third *build*) (read-from-string (first *build*)))
(0 (:TYPES 1158 :NAMES 2170))

* (mapcar #'megabytes '("bare.core" "plain.core" "shaken.core" "deep.core"))
(35.1 52.7 44.2 41.1)

* (run-core "deep.core" (format nil "the quick brown fox~%jumps over the lazy dog~%"))
"9
"
""
0

* (nth-value 2 (sbcl "" "--load" "deep-warrens.lisp"))
0

* (list (megabytes "warrens.core") (megabytes "deep-warrens.core"))
(39.3 38.5)

* (defparameter *moves*
    (format nil "~{~A~%~}" '("north" "use terminal" "take pass-card" "south"
                             "use pass-card on pressure-door" "east" "east")))
*MOVES*

* (string= (run-core "warrens.core" *moves*) (run-core "deep-warrens.core" *moves*))
T
```

The class was held by a hash table, in the classoid of one of its supertypes, whose storage is the long vector, and which led to the classoid of the class itself.  Once SBCL had forgotten a thousand or so types, and twice as many names, the image went from about 44 megabytes to about 41.  That's two thirds of what the libraries added, instead of half.  The game was won in the same moves as before, with exactly the same output, from an image that's a little smaller too.

Now compare that with LispWorks.  In Exercise 1.23.19, Delivery took a word counter from about 38 megabytes, at level 0, down to about 8, at level 5, which leaves less than a quarter of it.  We took ours from about 53 to 41, which leaves more than three quarters.  They aren't quite the same program, but that's not what makes the difference: 35 of our 41 megabytes are SBCL itself, which we never dared to touch, while LispWorks shakes out most of LispWorks.  To write an enterprise-grade tree-shaker, you have to know every last link in the implementation, and there's really only one way to know that, which is to be the people who put them there.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-15-collector/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-27-00-foreign-libs/">Next &raquo;</a><li>
</ul>
