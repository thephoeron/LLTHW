<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Checking Patches</li>
</ol>

## Exercise 2.11.17

# Checking Patches


Exercises 2.11.13 to 2.11.15 showed three changes that a running image doesn't take the way you'd expect: redefining an inlined function, redefining a macro whose callers are already compiled, and redefining a structure.  All three can be seen in a patch's definitions before any of them runs, so `live-patch` can refuse them at macroexpansion time, with a message that says what to do instead.

Two of the checks need to ask the image about a name: whether it's a macro, which `macro-function` answers, and whether it's declared `inline`, which the Standard has no function for.  The *CLtL2* environment interface, a set of functions described in the second edition of *Common Lisp the Language* and left out of the Standard, can answer it, through the same `trivial-cltl2` library that told you about variables in Exercise 2.10.9.  Its function for functions is `function-information`, which returns the kind of definition a name has, and a list of what's declared about it.

Add to the end of `patch.lisp`:

```lisp
(defun check-definition (form)
  "Signal an error if FORM is a definition that a running image wouldn't take as expected."
  (multiple-value-bind (kind name) (defined-name form)
    (case kind
      (defstruct
       (error "A live patch can't redefine the structure ~S: the Standard leaves that undefined.  ~
               Use a class for data that changes, or change the source and restart the program." name))
      (:function
       (let ((declarations (nth-value 2 (trivial-cltl2:function-information name))))
         (when (and (eq (first form) 'defmacro) (macro-function name))
           (error "A live patch can't redefine the macro ~S: code already compiled keeps the old expansion.  ~
                   Change it in its file, and load again every file that uses it." name))
         (when (eq (cdr (assoc 'inline declarations)) 'inline)
           (error "A live patch can't redefine ~S, which is declared inline: its callers keep the old body.  ~
                   Patch its callers too, or remove the inline declaration in the source." name))))
      ((:method :class :variable) nil)
      (t (error "A live patch can't contain ~S: it's not a definition." (first form))))))

(defun check-patch (definitions)
  "Signal an error if any of DEFINITIONS can't be applied to a running image as a live patch."
  (mapc #'check-definition definitions))
```

Replace `live-patch` in `patch.lisp` with:

```lisp
(defmacro live-patch (name &body definitions)
  "Apply DEFINITIONS to the running image as one patch called NAME, recording the functions they replace.
Refuse, at macroexpansion time, definitions that a running image wouldn't take as expected."
  (check-patch definitions)
  `(progn
     (push (list ',name ,(old-functions definitions)) *patches*)
     ,@definitions
     ',name))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)

(load "catapult.lisp")

(load "patch.lisp")

(declaim (inline tonnes-to-kilograms))

(defun tonnes-to-kilograms (tonnes)
  "Return TONNES in kilograms."
  (* 1000 tonnes))

(defmacro with-launch-log ((what) &body body)
  "Run BODY, noting in the log that WHAT is being launched."
  `(progn (note "Launching ~A." ,what) ,@body))

(macroexpand-1 '(live-patch pallets
                  (defstruct pallet contents tonnes)))

(macroexpand-1 '(live-patch heavier-pallets
                  (defun tonnes-to-kilograms (tonnes)
                    "Return TONNES in kilograms, with 20 kg of pallet each."
                    (* 1020 tonnes))))

(macroexpand-1 '(live-patch better-log
                  (defmacro with-launch-log ((what) &body body)
                    "Run BODY, noting in the log that WHAT is being launched."
                    `(progn (note "Now launching ~A." ,what) ,@body))))

(macroexpand-1 '(live-patch quick-fix
                  (setf *limit* 150)))

(live-patch higher-limit
  (defparameter *limit* 150
    "The heaviest load the catapult can throw, in tonnes.")
  (defmethod print-object :after ((cargo cargo) stream)
    "Mark CARGO as heavy when it's within 10 tonnes of the limit."
    (when (> (mass cargo) (- *limit* 10))
      (write-string " (heavy)" stream))))

(list *limit* (make-instance 'cargo :what "ore" :mass 145))
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel" "trivial-cltl2") :silent t)
("bordeaux-threads" "lparallel" "trivial-cltl2")

* (load "catapult.lisp")
T

* (load "patch.lisp")
T

* (declaim (inline tonnes-to-kilograms))
NIL

* (defun tonnes-to-kilograms (tonnes)
    "Return TONNES in kilograms."
    (* 1000 tonnes))
TONNES-TO-KILOGRAMS

* (defmacro with-launch-log ((what) &body body)
    "Run BODY, noting in the log that WHAT is being launched."
    `(progn (note "Launching ~A." ,what) ,@body))
WITH-LAUNCH-LOG

* (macroexpand-1 '(live-patch pallets
                    (defstruct pallet contents tonnes)))
;; Error (SIMPLE-ERROR): A live patch can't redefine the structure PALLET: the Standard leaves that undefined.  Use a class for data that changes, or change the source and restart the program.

* (macroexpand-1 '(live-patch heavier-pallets
                    (defun tonnes-to-kilograms (tonnes)
                      "Return TONNES in kilograms, with 20 kg of pallet each."
                      (* 1020 tonnes))))
;; Error (SIMPLE-ERROR): A live patch can't redefine TONNES-TO-KILOGRAMS, which is declared inline: its callers keep the old body.  Patch its callers too, or remove the inline declaration in the source.

* (macroexpand-1 '(live-patch better-log
                    (defmacro with-launch-log ((what) &body body)
                      "Run BODY, noting in the log that WHAT is being launched."
                      `(progn (note "Now launching ~A." ,what) ,@body))))
;; Error (SIMPLE-ERROR): A live patch can't redefine the macro WITH-LAUNCH-LOG: code already compiled keeps the old expansion.  Change it in its file, and load again every file that uses it.

* (macroexpand-1 '(live-patch quick-fix
                    (setf *limit* 150)))
;; Error (SIMPLE-ERROR): A live patch can't contain SETF: it's not a definition.

* (live-patch higher-limit
    (defparameter *limit* 150
      "The heaviest load the catapult can throw, in tonnes.")
    (defmethod print-object :after ((cargo cargo) stream)
      "Mark CARGO as heavy when it's within 10 tonnes of the limit."
      (when (> (mass cargo) (- *limit* 10))
        (write-string " (heavy)" stream))))
HIGHER-LIMIT

* (list *limit* (make-instance 'cargo :what "ore" :mass 145))
(150 #<CARGO ore, 145 t> (heavy))
```

Each refused patch was refused before anything ran, while the macro was being expanded, and the message names the definition, the reason, and what to do instead.  None of them changed the image, because none of their definitions was ever evaluated.  The structure was refused by its kind alone, `tonnes-to-kilograms` because the CLtL2 interface reported its `inline` declaration, and `with-launch-log` because it's already a macro; a new macro, which nothing has used yet, would have been allowed.  A bare `setf` was refused too, because a patch is a group of definitions, and a `setf` changes the image without defining anything; written as a `defparameter`, the same change went through, together with a new method.

The checks are cautious rather than complete.  The macro check would refuse a change to a macro that nothing uses, and the inline check depends on the CLtL2 interface, which SBCL's `sb-cltl2` and most other implementations provide, but the Standard doesn't require.  Being cautious is the right side to err on: a refused patch costs you a minute, while a patch that silently doesn't take can cost an afternoon of wondering why the fix you can see in the image isn't working.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-16-patch-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-18-source-and-image/">Next &raquo;</a><li>
</ul>
