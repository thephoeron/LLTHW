<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Retcon: A Language of Patches</li>
</ol>

## Exercise 2.11.16

# Retcon: A Language of Patches


A real fix is rarely one `defun`.  The fix in Exercise 2.11.11 was one function, but a change to how the catapult aims might need a new function, a changed one, and a new method, all of which belong together: applied together, described together, and, if it goes wrong, taken out together.  Typed one form at a time at the REPL, they're just a series of changes to the image, and nothing records that they were one fix, or what they replaced.

Retcon, the chapter's language, gives a fix a name.  A `live-patch` form holds the definitions of one fix, in the ordinary forms you'd write anyway, `defun`, `defmethod` and the rest, and records, before it applies them, what each function was before, under the patch's name.  It's a macro, so it can look at the definitions before any of them runs, which the next exercise uses to refuse the changes that wouldn't work in a running image.

Create `patch.lisp`:

```lisp
;;;; patch.lisp --- live patches: named groups of definitions for a running image

(defvar *patches* '()
  "The live patches applied so far, newest first, each a list of its name and what it replaced.")

(defun defined-name (form)
  "Return the kind of definition FORM is, and the name it defines, as two values."
  (destructuring-bind (operator name &rest rest) form
    (declare (ignore rest))
    (values (case operator
              ((defun defgeneric defmacro) :function)
              (defmethod :method)
              ((defclass define-condition) :class)
              ((defvar defparameter) :variable)
              (t operator))
            name)))

(defun old-functions (definitions)
  "Return a form that makes a list of each function that DEFINITIONS replace, with its name."
  `(list ,@(loop for form in definitions
                 for (kind name) = (multiple-value-list (defined-name form))
                 when (eq kind :function)
                   collect `(cons ',name (and (fboundp ',name) (fdefinition ',name))))))

(defmacro live-patch (name &body definitions)
  "Apply DEFINITIONS to the running image as one patch called NAME, recording the functions they replace."
  `(progn
     (push (list ',name ,(old-functions definitions)) *patches*)
     ,@definitions
     ',name))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(load "patch.lisp")

(defparameter *catapult* (start-catapult))

(macroexpand-1 '(live-patch gentle-medicine
                  (defun launch-speed (cargo)
                    "Return the speed, in km/s, to give CARGO."
                    (if (string= (what cargo) "medicine") 2.3 2.4))))

(live-patch gentle-medicine
  (defun gentle-p (cargo)
    "Return true if CARGO should be launched gently."
    (member (what cargo) '("medicine" "eggs") :test #'string=))
  (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: slower for gentle loads."
    (if (gentle-p cargo) 2.3 2.4)))

(ship "eggs" 2)

(ship "wheat" 100)

(sleep 0.2)

(recent 2)

(mapcar #'first *patches*)

(second (first *patches*))

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (load "patch.lisp")
T

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (macroexpand-1 '(live-patch gentle-medicine
                    (defun launch-speed (cargo)
                      "Return the speed, in km/s, to give CARGO."
                      (if (string= (what cargo) "medicine") 2.3 2.4))))
(PROGN
 (PUSH
  (LIST 'GENTLE-MEDICINE
        (LIST
         (CONS 'LAUNCH-SPEED
               (AND (FBOUNDP 'LAUNCH-SPEED) (FDEFINITION 'LAUNCH-SPEED)))))
  *PATCHES*)
 (DEFUN LAUNCH-SPEED (CARGO)
   "Return the speed, in km/s, to give CARGO."
   (IF (STRING= (WHAT CARGO) "medicine")
       2.3
       2.4))
 'GENTLE-MEDICINE)
T

* (live-patch gentle-medicine
    (defun gentle-p (cargo)
      "Return true if CARGO should be launched gently."
      (member (what cargo) '("medicine" "eggs") :test #'string=))
    (defun launch-speed (cargo)
      "Return the speed, in km/s, to give CARGO: slower for gentle loads."
      (if (gentle-p cargo) 2.3 2.4)))
GENTLE-MEDICINE

* (ship "eggs" 2)
"eggs"

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (recent 2)
("eggs: 2 t at 2.3 km/s" "wheat: 100 t at 2.4 km/s")

* (mapcar #'first *patches*)
(GENTLE-MEDICINE)

* (second (first *patches*))
((GENTLE-P) (LAUNCH-SPEED . #<FUNCTION LAUNCH-SPEED {B800E6A5CB}>))

* (stop-catapult *catapult*)
:STOPPED
```

The expansion is the definitions themselves, wrapped in a `progn`, after a form that records the function each one replaces, read from the image just before the definitions run.  So a `live-patch` does exactly what the definitions would do on their own, which keeps Retcon honest: it adds a name and a record, and changes nothing else about how Lisp works.

The patch applied two definitions, a new function and a changed one, and the catapult picked up both with the next load.  The record shows the patch's name and what it replaced: `gentle-p` had no definition before, so its entry is `nil`, and `launch-speed`'s entry is the old function, which Extra Credit Exercise 2.11.21 will put back.  `defined-name` sorts definitions by kind, and only functions are recorded for now.

The patch uses the ordinary definers, not new ones: a patch is a group of definitions you could have typed one at a time, and reading one needs no new vocabulary beyond the name at the top.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-15-structures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-17-checking-patches/">Next &raquo;</a><li>
</ul>
