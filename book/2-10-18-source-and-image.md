<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Keeping Source and Image in Step</li>
</ol>

## Exercise 2.10.18

# Keeping Source and Image in Step


Every fix in this chapter so far has lived only in the image.  That's fine while the program runs, but the program will be started again one day, from its source files, and every fix that isn't in them will be lost, and the bug it fixed will come back.  So each live fix needs a second home in the source, and a check that the source, loaded fresh, behaves like the patched image.

The simplest discipline is to write each patch into a file of its own, as a `live-patch` form, at the moment you apply it, and to load that file after the program's own.  A fresh start then applies the same patches in the same order.  Later, when you next work on the program properly, you move each patch's definitions into the files where they belong, and take the patch out.

The check runs in a fresh Lisp, started with `uiop:run-program`, from Exercise 1.26.7, so that nothing in your image can leak into it.  It needs your Quicklisp, which it finds in your home folder, where Quicklisp installs itself by default.

Create `patches.lisp`:

```lisp
;;;; patches.lisp --- live patches applied to the catapult, loaded after catapult.lisp

(live-patch gentle-medicine
  (defun gentle-p (cargo)
    "Return true if CARGO should be launched gently."
    (member (what cargo) '("medicine" "eggs") :test #'string=))
  (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: slower for gentle loads."
    (if (gentle-p cargo) 2.3 2.4)))
```

Create `fresh-check.lisp`:

```lisp
;;;; fresh-check.lisp --- load the catapult and its patches into a fresh Lisp, and print some speeds

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))

(ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)

(load "catapult.lisp")

(load "patch.lisp")

(load "patches.lisp")

(print (list (mapcar #'first *patches*)
             (mapcar #'launch-speed (list (make-instance 'cargo :what "eggs" :mass 2)
                                          (make-instance 'cargo :what "wheat" :mass 100)))))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)

(load "catapult.lisp")

(load "patch.lisp")

(load "patches.lisp")

(list (mapcar #'first *patches*)
      (mapcar #'launch-speed (list (make-instance 'cargo :what "eggs" :mass 2)
                                   (make-instance 'cargo :what "wheat" :mass 100))))

(uiop:run-program (list "sbcl" "--script" "fresh-check.lisp")
                  :directory *default-pathname-defaults* :output :string)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)
("bordeaux-threads" "lparallel" "trivial-cltl2")

* (load "catapult.lisp")
T

* (load "patch.lisp")
T

* (load "patches.lisp")
T

* (list (mapcar #'first *patches*)
        (mapcar #'launch-speed (list (make-instance 'cargo :what "eggs" :mass 2)
                                     (make-instance 'cargo :what "wheat" :mass 100))))
((GENTLE-MEDICINE) (2.3 2.4))

* (uiop:run-program (list "sbcl" "--script" "fresh-check.lisp")
                    :directory *default-pathname-defaults* :output :string)
"
((GENTLE-MEDICINE) (2.3 2.4)) "
NIL
0
```

The fresh Lisp, which knew nothing of your image, loaded the same files and printed the same patches and the same speeds as your REPL, so the source and the image agree, for what the check looks at.  The output is a string, with the newline that `print` writes before an object and the space it writes after; `uiop:run-program` returned it because of `:output :string`, along with the error output, which wasn't captured, and the exit code, 0, for success.  `:directory` ran the fresh Lisp in your `live` folder, so it found the files there.  The `sbcl` command has to be on your path for this to work; for another implementation, use its command and its option for running a script.

The check can only be as good as what it compares.  Here it's two speeds, which is enough to show the idea; in a real program, the fresh Lisp would run the program's test suite, from Chapter 1.20, and the comparison would be between its results and the image's.  A habit that goes with it: when you change the image at the REPL, make the change in the file first, and evaluate it from there, with your editor's command for evaluating a form, so the file and the image never differ in the first place.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-17-checking-patches/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-19-costs/">Next &raquo;</a><li>
</ul>
