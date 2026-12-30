<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Windfall: A Language for Shaking</li>
</ol>

## Exercise 2.26.11

# Windfall: A Language for Shaking


`nuke-lisp-and-die` takes functions, package names and a file, and finds out only at the end of a long build, in another process, whether any of them was wrong: a root that isn't a function, a package to keep that was never loaded, a top-level function that isn't among the roots, and so would be called in an image the walk didn't start from.  Windfall, the chapter's language, is `shake`, a form that states the same things as clauses, `:roots`, `:keep`, `:toplevel`, `:output` and `:executable`, and checks them against the image at macroexpansion time, before anything is pruned, then expands into a call to `nuke-lisp-and-die`.

The checks are against the image the form is expanded in, which is the image being shaken, since `shake` is used in a build script, after the application is loaded: the roots must name functions that exist, the packages to keep must exist, the output must be a file name, and each clause must appear once.

Add to the end of `shaker.lisp`:

```lisp
(define-condition shake-error (error)
  ((form :initarg :form :reader shake-error-form
         :documentation "The part of the SHAKE form that's wrong.")
   (problem :initarg :problem :reader shake-error-problem
            :documentation "What's wrong with it."))
  (:report (lambda (condition stream)
             (format stream "~A: ~S" (shake-error-problem condition) (shake-error-form condition)))))

(defun check-shake (clauses)
  "Check the CLAUSES of a SHAKE form against this image, signalling a SHAKE-ERROR for the first problem."
  (flet ((complain (form problem) (error 'shake-error :form form :problem problem)))
    (dolist (clause clauses)
      (unless (and (consp clause) (member (first clause) '(:roots :keep :toplevel :output :executable)))
        (complain clause "A clause is (:ROOTS ...), (:KEEP ...), (:TOPLEVEL ...), (:OUTPUT ...) or (:EXECUTABLE ...)")))
    (let ((names (mapcar #'first clauses)))
      (unless (= (length names) (length (remove-duplicates names)))
        (complain names "A clause is given twice"))
      (dolist (required '(:roots :toplevel :output))
        (unless (member required names)
          (complain clauses (format nil "There must be a ~S clause" required)))))
    (dolist (clause clauses)
      (destructuring-bind (kind &rest arguments) clause
        (case kind
          ((:roots :toplevel)
           (when (null arguments)
             (complain clause "Name at least one function"))
           (when (and (eq kind :toplevel) (rest arguments))
             (complain clause "There is one top-level function"))
           (dolist (name arguments)
             (unless (and (symbolp name) (fboundp name) (not (macro-function name)) (not (special-operator-p name)))
               (complain clause (format nil "~S doesn't name a function in this image" name)))))
          (:keep
           (dolist (name arguments)
             (unless (and (stringp name) (find-package name))
               (complain clause (format nil "~S doesn't name a package in this image" name)))))
          (:output
           (unless (and (= (length arguments) 1) (stringp (first arguments)))
             (complain clause "The output is one file name, a string")))
          (:executable
           (unless (and (= (length arguments) 1) (member (first arguments) '(t nil)))
             (complain clause "Executable is T or NIL"))))))
    (let ((roots (rest (assoc :roots clauses)))
          (toplevel (second (assoc :toplevel clauses))))
      (unless (member toplevel roots)
        (complain clauses "The top-level function must be one of the roots")))))

(defmacro shake (&body clauses)
  "Shake this image down to what the functions named in the :ROOTS clause reach, keeping the packages
named in :KEEP, and save it to the :OUTPUT file, starting with the :TOPLEVEL function, as an
executable if :EXECUTABLE is T.  The clauses are checked against this image at macroexpansion time."
  (check-shake clauses)
  (let ((roots (rest (assoc :roots clauses))))
    `(nuke-lisp-and-die :roots (list ,@(mapcar (lambda (name) `#',name) roots))
                        :keep ',(rest (assoc :keep clauses))
                        :toplevel #',(second (assoc :toplevel clauses))
                        :output ,(second (assoc :output clauses))
                        :executable ,(second (assoc :executable clauses)))))
```

Create `shake.lisp`:

```lisp
;;;; shake.lisp --- shake and save tally with the SHAKE form

(load "tally.lisp")

(require :sb-introspect)

(load "shaker.lisp")

(shaker:shake
  (:roots tally:main)
  (:keep "TALLY")
  (:toplevel tally:main)
  (:output "shaken-by-form.core"))
```

### In the REPL

```lisp
(require :sb-introspect)

(load "tally.lisp")

(load "shaker.lisp")

(load "builder.lisp")

(macroexpand-1 '(shaker:shake (:roots tally:main) (:keep "TALLY") (:toplevel tally:main) (:output "t.core")))

(macroexpand-1 '(shaker:shake (:roots tally::mane) (:toplevel tally::mane) (:output "t.core")))

(macroexpand-1 '(shaker:shake (:roots tally:main) (:keep "TALY") (:toplevel tally:main) (:output "t.core")))

(macroexpand-1 '(shaker:shake (:roots tally:count-words) (:toplevel tally:main) (:output "t.core")))

(macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main)))

(macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main) (:output "t.core") (:output "u.core")))

(macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main) (:output t.core)))

(nth-value 2 (sbcl "" "--load" "shake.lisp"))

(run-core "shaken-by-form.core" (format nil "one small step~%"))
```

### What You Should See

```lisp
* (require :sb-introspect)
NIL

* (load "tally.lisp")
T

* (load "shaker.lisp")
T

* (load "builder.lisp")
T

* (macroexpand-1 '(shaker:shake (:roots tally:main) (:keep "TALLY") (:toplevel tally:main) (:output "t.core")))
(SHAKER:NUKE-LISP-AND-DIE :ROOTS (LIST #'TALLY:MAIN) :KEEP '("TALLY") :TOPLEVEL
                          #'TALLY:MAIN :OUTPUT "t.core" :EXECUTABLE NIL)
T

* (macroexpand-1 '(shaker:shake (:roots tally::mane) (:toplevel tally::mane) (:output "t.core")))
;; Error (ERROR): TALLY::MANE doesn't name a function in this image: (:ROOTS TALLY::MANE)

* (macroexpand-1 '(shaker:shake (:roots tally:main) (:keep "TALY") (:toplevel tally:main) (:output "t.core")))
;; Error (ERROR): "TALY" doesn't name a package in this image: (:KEEP "TALY")

* (macroexpand-1 '(shaker:shake (:roots tally:count-words) (:toplevel tally:main) (:output "t.core")))
;; Error (ERROR): The top-level function must be one of the roots: ((:ROOTS TALLY:COUNT-WORDS) (:TOPLEVEL TALLY:MAIN) (:OUTPUT "t.core"))

* (macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main)))
;; Error (ERROR): There must be a :OUTPUT clause: ((:ROOTS TALLY:MAIN) (:TOPLEVEL TALLY:MAIN))

* (macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main) (:output "t.core") (:output "u.core")))
;; Error (ERROR): A clause is given twice: (:ROOTS :TOPLEVEL :OUTPUT :OUTPUT)

* (macroexpand-1 '(shaker:shake (:roots tally:main) (:toplevel tally:main) (:output t.core)))
;; Error (ERROR): The output is one file name, a string: (:OUTPUT T.CORE)

* (nth-value 2 (sbcl "" "--load" "shake.lisp"))
0

* (run-core "shaken-by-form.core" (format nil "one small step~%"))
"3
"
""
0
```

The good form expanded into a call to `nuke-lisp-and-die`, with the roots and the top-level function turned into function objects with `#'`.  Every bad form was refused at macroexpansion time, in this image, before any shaking: a misspelt function, a misspelt package, a top-level function that isn't a root, a missing output, a clause given twice, and an output that's a symbol instead of a file name.  The script using the good form built its image in a separate SBCL, which counted three words.

The misspelt function is the check that matters most.  `tally::mane` was read as a new symbol in tally's package, with no function, and without the check the build would have walked from nothing, pruned every library, and saved an image whose top level failed the moment it started.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-10-nuke/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-12-packaging/">Next &raquo;</a><li>
</ul>
