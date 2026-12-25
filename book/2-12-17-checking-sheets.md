<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Checking Sheets</li>
</ol>

## Exercise 2.12.17

# Checking Sheets


Some sheets can't work, and the macro can tell from their text.  A name bound twice is ambiguous.  A formula that reads itself, or a group of formulas that read each other in a circle, has no order in which to compute, and `sheet-order` would never finish looking for one.  And a body that sets a formula's name would overwrite a value that the formula owns, which the next change to its inputs would silently overwrite again; Cells refuses that too, as Exercise 2.12.14 mentioned, but only when it happens.  `sheet` can refuse all three at macroexpansion time, before any cell exists.

Finding a circle is a depth-first search over the formulas, as in Exercise 2.9.17: follow each formula to the cells it reads, keeping the path so far, and stop when a name on the path comes round again.  The setting check walks the body for `setf`, `incf`, `decf` and `push` forms whose place is a formula's name.

Add to the end of `sheet.lisp`:

```lisp
(defun find-circle (bindings)
  "Return a list of names, starting and ending with the same one, along which BINDINGS' formulas read each other, or NIL."
  (let ((names (mapcar #'first bindings)))
    (labels ((visit (name path)
               (if (member name path)
                   (reverse (cons name (subseq path 0 (1+ (position name path)))))
                   (some (lambda (read) (visit read (cons name path)))
                         (mentions (second (assoc name bindings)) names)))))
      (some (lambda (name) (visit name '())) names))))

(defun sets-formula (body formulas)
  "Return the first of FORMULAS that BODY sets with SETF, INCF, DECF or PUSH, or NIL."
  (cond ((atom body) nil)
        ((and (member (first body) '(setf incf decf push))
              (member (if (eq (first body) 'push) (third body) (second body)) formulas))
         (if (eq (first body) 'push) (third body) (second body)))
        ((eq (first body) 'quote) nil)
        (t (or (sets-formula (car body) formulas) (sets-formula (cdr body) formulas)))))

(defun check-sheet (bindings body)
  "Signal an error, at macroexpansion time, if the sheet of BINDINGS and BODY can't work."
  (let* ((names (mapcar #'first bindings))
         (duplicate (find-if (lambda (name) (> (count name names) 1)) names))
         (circle (find-circle bindings))
         (formulas (remove-if-not (lambda (name) (formula-p (assoc name bindings) names)) names))
         (set (sets-formula body formulas)))
    (cond (duplicate
           (error "The cell ~S is defined more than once." duplicate))
          ((and circle (= (length circle) 2))
           (error "The formula for ~S reads itself." (first circle)))
          (circle
           (error "These formulas read each other in a circle: ~{~S~^ -> ~}." circle))
          (set
           (error "~S is a formula, and can't be set; set the cells it reads instead." set)))))
```

Replace `sheet` in `sheet.lisp` with:

```lisp
(defmacro sheet ((&rest bindings) &body body)
  "Make a cell for each of BINDINGS, inputs and formulas, and run BODY with each cell's name standing for its value.
Refuse, at macroexpansion time, a sheet that can't work."
  (check-sheet bindings body)
  (let* ((names (mapcar #'first bindings))
         (variables (mapcar (lambda (name) (gensym (symbol-name name))) names))
         (access (mapcar (lambda (name variable) `(,name (cell-value ,variable))) names variables)))
    `(let* ,(loop for name in (sheet-order bindings)
                  for binding = (assoc name bindings)
                  collect `(,(nth (position name names) variables)
                            ,(if (formula-p binding names)
                                 `(symbol-macrolet ,access (formula ',name ,(second binding)))
                                 `(make-cell ,(second binding) ',name))))
       (macrolet ((cell (name)
                    (cdr (assoc name ',(mapcar #'cons names variables)))))
         (symbol-macrolet ,access
           ,@body)))))
```

### In the REPL

```lisp
(load "cells.lisp")

(load "sheet.lisp")

(macroexpand-1 '(sheet ((crew 4) (crew 5)) crew))

(macroexpand-1 '(sheet ((crew 4) (air (* air 2))) air))

(macroexpand-1 '(sheet ((fuel 900)
                        (range (* fuel each))
                        (each (/ range 3)))
                  range))

(macroexpand-1 '(sheet ((air 3000)
                        (crew 4)
                        (air-days (floor air (* crew 25))))
                  (setf air-days 60)))

(sheet ((air 3000)
        (crew 4)
        (air-days (floor air (* crew 25))))
  (incf crew)
  (decf air 500)
  air-days)
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (load "sheet.lisp")
T

* (macroexpand-1 '(sheet ((crew 4) (crew 5)) crew))
;; Error (SIMPLE-ERROR): The cell CREW is defined more than once.

* (macroexpand-1 '(sheet ((crew 4) (air (* air 2))) air))
;; Error (SIMPLE-ERROR): The formula for AIR reads itself.

* (macroexpand-1 '(sheet ((fuel 900)
                          (range (* fuel each))
                          (each (/ range 3)))
                    range))
;; Error (SIMPLE-ERROR): These formulas read each other in a circle: RANGE -> EACH -> RANGE.

* (macroexpand-1 '(sheet ((air 3000)
                          (crew 4)
                          (air-days (floor air (* crew 25))))
                    (setf air-days 60)))
;; Error (SIMPLE-ERROR): AIR-DAYS is a formula, and can't be set; set the cells it reads instead.

* (sheet ((air 3000)
          (crew 4)
          (air-days (floor air (* crew 25))))
    (incf crew)
    (decf air 500)
    air-days)
20
```

All four bad sheets were refused while the macro was being expanded, so none of them made a cell, and each message names the cells involved.  The circle message follows the circle round, from `range` through `each` and back.  A body that changes the inputs, with `incf` and `decf`, which work on symbol macros as on variables, was accepted, and ran.

The setting check is as cautious as the walk it's built on: it would refuse a `setf` of a local variable that shadows a formula's name, and it doesn't see a formula set through a function that the body calls.  The circle check is exact, for formulas written in the sheet, because the formulas' text is all there is.  As in Chapter 2.9, the checks cost nothing at run time, and they turn mistakes that would hang or quietly misbehave into a message at the moment the code is compiled.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-16-compiling-sheets/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-18-dashboard/">Next &raquo;</a><li>
</ul>
