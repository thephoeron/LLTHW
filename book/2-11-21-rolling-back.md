<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Rolling Back a Patch</li>
</ol>

## Extra Credit Exercise 2.11.21

# Rolling Back a Patch


A patch can make things worse, and the quickest way out, while you work out why, is to take it back out.  `live-patch` already records each function a patch replaces, and the function it was, so taking a patch out is a matter of putting each one back: with `setf` of `fdefinition` for a function that had a definition, and `fmakunbound` for one that was new.

Add to the end of `patch.lisp`:

```lisp
(defun roll-back (name)
  "Put back the functions that the live patch called NAME replaced, and forget the patch."
  (let ((patch (or (assoc name *patches*)
                   (error "There's no live patch called ~S." name))))
    (loop for (function-name . old) in (second patch)
          do (if old
                 (setf (fdefinition function-name) old)
                 (fmakunbound function-name)))
    (setf *patches* (remove patch *patches*))
    name))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)

(load "catapult.lisp")

(load "patch.lisp")

(defparameter *eggs* (make-instance 'cargo :what "eggs" :mass 2))

(launch-speed *eggs*)

(live-patch gentle-medicine
  (defun gentle-p (cargo)
    "Return true if CARGO should be launched gently."
    (member (what cargo) '("medicine" "eggs") :test #'string=))
  (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: slower for gentle loads."
    (if (gentle-p cargo) 2.3 2.4)))

(list (launch-speed *eggs*) (fboundp 'gentle-p))

(roll-back 'gentle-medicine)

(list (launch-speed *eggs*) (fboundp 'gentle-p) *patches*)

(roll-back 'gentle-medicine)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)
("bordeaux-threads" "lparallel" "trivial-cltl2")

* (load "catapult.lisp")
T

* (load "patch.lisp")
T

* (defparameter *eggs* (make-instance 'cargo :what "eggs" :mass 2))
*EGGS*

* (launch-speed *eggs*)
2.4

* (live-patch gentle-medicine
    (defun gentle-p (cargo)
      "Return true if CARGO should be launched gently."
      (member (what cargo) '("medicine" "eggs") :test #'string=))
    (defun launch-speed (cargo)
      "Return the speed, in km/s, to give CARGO: slower for gentle loads."
      (if (gentle-p cargo) 2.3 2.4)))
GENTLE-MEDICINE

* (list (launch-speed *eggs*) (fboundp 'gentle-p))
(2.3 #<FUNCTION GENTLE-P>)

* (roll-back 'gentle-medicine)
GENTLE-MEDICINE

* (list (launch-speed *eggs*) (fboundp 'gentle-p) *patches*)
(2.4 NIL NIL)

* (roll-back 'gentle-medicine)
;; Error (SIMPLE-ERROR): There's no live patch called GENTLE-MEDICINE.
```

Rolling back put the old `launch-speed` back, so the eggs went back to 2.4 km/s, and made `gentle-p` undefined again, because it didn't exist before the patch.  The patch is gone from `*patches*`, so rolling it back a second time is an error, not a silent mistake.

Functions are the easy part, because a function is a value that can be kept and put back.  A patch that adds a method can be rolled back with `remove-method`, as in Exercise 2.11.9, which means recording the method objects, from `find-method`, after the patch is applied.  A patch that changes a class or a variable can't be rolled back so simply: instances already updated to a new class layout keep their new layout, and an old value of a variable may have been used by then.  So roll-back is a quick way out for function changes, and the slow way, restarting from the source in Exercise 2.11.18, stays the reliable one for everything else.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-20-reloading/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-00-reactive/">Next &raquo;</a><li>
</ul>
