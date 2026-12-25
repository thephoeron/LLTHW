<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Macros Already Expanded</li>
</ol>

## Exercise 2.11.14

# Macros Already Expanded


A macro does its work when the code that uses it is compiled, or evaluated for the first time; after that, the code holds the expansion, not the macro call.  So redefining a macro changes only code compiled afterwards.  Functions compiled earlier keep the old expansion, exactly as callers kept the old body of an inline function in the last exercise, and nothing tells you which functions those are.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defmacro with-launch-log ((what) &body body)
  "Run BODY, noting in the log that WHAT is being launched."
  `(progn (note "Launching ~A." ,what)
          ,@body))

(defun launch (cargo)
  "Throw CARGO towards Earth, with a note in the log first."
  (with-launch-log ((what cargo))
    (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo))))

(defmacro with-launch-log ((what) &body body)
  "Run BODY, noting in the log that WHAT is being launched, and that it was."
  `(progn (note "Launching ~A." ,what)
          (prog1 (progn ,@body)
            (note "Launched ~A." ,what))))

(defparameter *catapult* (start-catapult))

(ship "wheat" 100)

(sleep 0.2)

(recent 3)

(defun launch (cargo)
  "Throw CARGO towards Earth, with a note in the log first."
  (with-launch-log ((what cargo))
    (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo))))

(ship "rice" 50)

(sleep 0.2)

(recent 3)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defmacro with-launch-log ((what) &body body)
    "Run BODY, noting in the log that WHAT is being launched."
    `(progn (note "Launching ~A." ,what)
            ,@body))
WITH-LAUNCH-LOG

* (defun launch (cargo)
    "Throw CARGO towards Earth, with a note in the log first."
    (with-launch-log ((what cargo))
      (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo))))
LAUNCH

* (defmacro with-launch-log ((what) &body body)
    "Run BODY, noting in the log that WHAT is being launched, and that it was."
    `(progn (note "Launching ~A." ,what)
            (prog1 (progn ,@body)
              (note "Launched ~A." ,what))))
WITH-LAUNCH-LOG

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (recent 3)
("Launching wheat." "wheat: 100 t at 2.4 km/s")

* (defun launch (cargo)
    "Throw CARGO towards Earth, with a note in the log first."
    (with-launch-log ((what cargo))
      (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo))))
LAUNCH

* (ship "rice" 50)
"rice"

* (sleep 0.2)
NIL

* (recent 3)
("Launching rice." "rice: 50 t at 2.4 km/s" "Launched rice.")

* (stop-catapult *catapult*)
:STOPPED
```

The wheat was launched by the `launch` that had the first macro's expansion, so its log has no "Launched" line, even though the new macro was already defined.  Evaluating the same `defun` again expanded the new macro, and the rice got both lines.

In a project, this is why changing a macro means recompiling every file that uses it, and why ASDF, which only knows about files, can't do it for you unless the files that use the macro say they depend on the file that defines it.  In a running image, it means evaluating every function that uses the macro again.  SBCL can tell you which those are, through `sb-introspect:who-macroexpands`, for code compiled from files, but that's an extension, and the Standard offers no way to ask.  Retcon, the chapter's language, in Exercise 2.11.17, refuses to redefine a macro in a live patch for this reason, and says what to do instead.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-13-inline/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-15-structures/">Next &raquo;</a><li>
</ul>
