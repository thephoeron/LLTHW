<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Letting the Collector Decide</li>
</ol>

## Extra Credit Exercise 2.26.15

# Letting the Collector Decide


If you're ever unsure what a program can reach, there's something in every Lisp that already has to know.  This exercise shakes a tree the way that LispWorks does: break the links that hold everything in place by default, collect the garbage, and put back the links to whatever is left.

You need a program that the chapter's shaker gets wrong, first of all, and it doesn't take much.  In `guests.lisp`, a list of guests goes through a list of functions, one after the other, and the first of them is `alexandria:flatten`.  Its name is in a quoted list, though, and nothing calls it by name in any code, so `reachable-functions` will never find it.

Create `guests.lisp`:

```lisp
;;;; guests.lisp --- a small application that calls its library by name

(load "tally.lisp")

(in-package :tally)

(defparameter *steps* '(alexandria:flatten length)
  "The functions that a guest list goes through, one after the other.")

(defun places (guests)
  "Return how many places are needed for GUESTS, a list of people and of families, which are lists."
  (dolist (step *steps* guests)
    (setf guests (funcall step guests))))

(defun launch ()
  "Print how many places are needed at Johann Smith's table."
  (format t "~D~%" (places '(johann (joe eunice) (jake (winnie))))))
```

Create `guests-walked.lisp`:

```lisp
;;;; guests-walked.lisp --- the guest list, shaken by walking its code

(load "guests.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(shaker:nuke-lisp-and-die :roots (list #'tally::launch) :keep '("TALLY")
                          :toplevel #'tally::launch :output "guests-walked.core")
```

The collector follows data as well as code.  It would find the list, then the symbol in the list, and then the function that the symbol names.  What's in the way is that it finds everything else, too, because of three kinds of link that have nothing to do with your program: a package holds all of its symbols, a class holds all of its subclasses, and a class holds every method that's specialized on it, while a generic function holds every one of its methods.

A *weak link*, below, is a weak pointer to an object, along with a function that knows how to put back whatever used to hold it.  Each `break-` function removes one kind of link between the libraries and the rest of the image, and returns weak ones in their place.  The function in a weak link is a closure, so it must never hold the object itself, or the link wouldn't be weak at all.  That's why it takes the object as an argument, and why a method that has to be found again from its class is kept in a hash table that's weak in its keys.

Create `collector.lisp`:

```lisp
;;;; collector.lisp --- shaking a tree by breaking its links, and letting the garbage collector decide

(in-package :shaker)

(export '(shake-by-collecting))

(defun weak-link (object restore)
  "Return a weak link to OBJECT: a weak pointer to it, and RESTORE, a function that puts back what held it."
  (cons (sb-ext:make-weak-pointer object) restore))

(defun restore-links (links)
  "Call the function of each of LINKS whose object is still there with the object, and return how many there were."
  (loop for (pointer . restore) in links
        for object = (sb-ext:weak-pointer-value pointer)
        when object
          do (funcall restore object)
          and count t))

(defun library-name-p (name packages)
  "Return true if NAME, a symbol or a list, has a symbol from one of PACKAGES in it."
  (if (consp name)
      (or (library-name-p (car name) packages) (library-name-p (cdr name) packages))
      (and name (symbolp name) (member (symbol-package name) packages) t)))

(defun all-classes ()
  "Return a list of every class in this image."
  (let ((seen '()))
    (labels ((visit (class)
               (unless (member class seen)
                 (push class seen)
                 (mapc #'visit (sb-mop:class-direct-subclasses class)))))
      (visit (find-class t)))
    seen))

(defun break-method-links (packages)
  "Remove the links between classes and methods on the two sides of PACKAGES' borders, and return weak ones."
  (let ((links '()))
    (dolist (class (all-classes) links)
      (let ((library-class-p (library-name-p (class-name class) packages)))
        (dolist (method (copy-list (sb-mop:specializer-direct-methods class)))
          (let* ((generic (sb-mop:method-generic-function method))
                 (library-generic-p (and generic (library-name-p (sb-mop:generic-function-name generic) packages)))
                 (class class))
            (cond ((and library-generic-p (not library-class-p))
                   (sb-mop:remove-direct-method class method)
                   (push (weak-link method (lambda (method) (sb-mop:add-direct-method class method))) links))
                  ((and generic library-class-p (not library-generic-p))
                   (let ((methods (make-hash-table :test 'eq :weakness :key)))
                     (setf (gethash class methods) method)
                     (remove-method generic method)
                     (push (weak-link class (lambda (class) (add-method generic (gethash class methods)))) links))))))))))

(defun break-class-links (packages)
  "Remove the links to PACKAGES' classes from superclasses that aren't in them, and return weak ones."
  (let ((links '()))
    (dolist (class (all-classes) links)
      (when (library-name-p (class-name class) packages)
        (dolist (superclass (sb-mop:class-direct-superclasses class))
          (let ((superclass superclass))
            (unless (library-name-p (class-name superclass) packages)
              (sb-mop:remove-direct-subclass superclass class)
              (push (weak-link class (lambda (class) (sb-mop:add-direct-subclass superclass class))) links))))))))

(defun break-symbol-links (packages)
  "Delete PACKAGES, and return weak links to the symbols that belonged to them."
  (let ((links '()))
    (dolist (package packages)
      (let ((name (package-name package)))
        (do-symbols (symbol package)
          (when (eq (symbol-package symbol) package)
            (let ((externalp (eq (nth-value 1 (find-symbol (symbol-name symbol) package)) :external)))
              (push (weak-link symbol
                               (lambda (symbol)
                                 (let ((package (or (find-package name) (make-package name :use '()))))
                                   (import (list symbol) package)
                                   (when externalp (export (list symbol) package)))))
                    links))))))
    (delete-packages packages)
    links))

(defun shake-by-collecting (packages)
  "Break the links that hold PACKAGES in this image, collect the garbage, and restore the links to what's left.
Return how many links were broken, and how many were restored."
  (sb-ext:without-package-locks
    (let ((links (append (break-method-links packages) (break-class-links packages) (break-symbol-links packages))))
      (clear-hooks)
      (sb-ext:gc :full t)
      (list :broken (length links) :restored (restore-links links)))))
```

Create `guests-collected.lisp`:

```lisp
;;;; guests-collected.lisp --- the guest list, shaken by breaking links

(load "guests.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(load "collector.lisp")

(print (shaker:shake-by-collecting (shaker:library-packages '("TALLY" "SHAKER"))))

(finish-output)

(sb-ext:disable-debugger)

(sb-ext:gc :full t)

(sb-ext:save-lisp-and-die "guests-collected.core" :toplevel (shaker:shaken-toplevel #'tally::launch))
```

### In the REPL

```lisp
(load "builder.lisp")

(nth-value 2 (sbcl "" "--load" "guests-walked.lisp"))

(run-core "guests-walked.core" "")

(defparameter *build* (multiple-value-list (sbcl "" "--load" "guests-collected.lisp")))

(list (third *build*) (read-from-string (first *build*)))

(run-core "guests-collected.core" "")

(list (megabytes "guests-walked.core") (megabytes "guests-collected.core"))
```

### What You Should See

```lisp
* (load "builder.lisp")
T

* (nth-value 2 (sbcl "" "--load" "guests-walked.lisp"))
0

* (run-core "guests-walked.core" "")
""
"Error: The function #:FLATTEN is undefined.
"
1

* (defparameter *build* (multiple-value-list (sbcl "" "--load" "guests-collected.lisp")))
*BUILD*

* (list (third *build*) (read-from-string (first *build*)))
(0 (:BROKEN 8874 :RESTORED 6292))

* (run-core "guests-collected.core" "")
"5
"
""
0

* (list (megabytes "guests-walked.core") (megabytes "guests-collected.core"))
(44.3 49.3)
```

The image that was shaken by walking its code was built without a word of complaint, and then failed on the only thing that it had to do.  The other one gave the right answer: there are five places to set, for Johann, Joe and Eunice, Jake, and Winnie.  Nobody had to tell the shaker about `flatten`, or to keep the whole of `alexandria` just in case.

It paid for that in size, though.  More than two thirds of the links that it broke were put back, because what they led to was still there, and the image is about five megabytes larger than the one that doesn't work.  The libraries are full of references to each other, so if anything at all holds on to one part of them, that part holds on to the next, and so on, until you have nearly all of them back.  And something does.  You have broken every link that the Metaobject Protocol can tell you about, so what's left has to be somewhere inside SBCL, which is where the next exercise goes looking.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-14-commercial/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-16-remembers/">Next &raquo;</a><li>
</ul>
