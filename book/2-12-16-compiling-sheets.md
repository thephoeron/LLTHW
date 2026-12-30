<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Compiling Sheets</li>
</ol>

## Exercise 2.12.16

# Compiling Sheets


The `sheet` macro expands into the cells library of this chapter's earlier exercises.  Each cell becomes a variable, with a generated name, bound in a `let*` in the order that `sheet-order` gives, to `make-cell` for an input and to the `formula` macro of Exercise 2.12.6 for a formula.  Each cell's own name becomes a *symbol macro*, through `symbol-macrolet`, which expands into a call to `cell-value` on its variable, so that a formula, or the body, can read the cell by its name, and `setf` of the name becomes `setf` of `cell-value`, which propagates the change.

The body sometimes needs the cell itself, not its value, to observe it, so the expansion also defines a local macro, `cell`, with `macrolet`, that turns a cell's name into its variable.

Add to the end of `sheet.lisp`:

```lisp
(defmacro sheet ((&rest bindings) &body body)
  "Make a cell for each of BINDINGS, inputs and formulas, and run BODY with each cell's name standing for its value."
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

(macroexpand-1 '(sheet ((crew 4)
                        (air-days (floor 3000 (* crew 25))))
                  (setf crew 5)
                  air-days))

(sheet ((air 3000)
        (crew 4)
        (air-days (floor air (* crew 25)))
        (warning (if (< air-days 14) :low :ok)))
  (observe (cell warning) (lambda (new old) (format t "~&Minerva: air is ~A, was ~A.~%" new old)))
  (list (list air-days warning)
        (progn (setf crew 10) (list air-days warning))
        (progn (setf air 6000) (list air-days warning))))
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (load "sheet.lisp")
T

* (macroexpand-1 '(sheet ((crew 4)
                          (air-days (floor 3000 (* crew 25))))
                    (setf crew 5)
                    air-days))
(LET* ((#:CREW904 (MAKE-CELL 4 'CREW))
       (#:AIR-DAYS905
        (SYMBOL-MACROLET ((CREW (CELL-VALUE #:CREW904))
                          (AIR-DAYS (CELL-VALUE #:AIR-DAYS905)))
          (FORMULA 'AIR-DAYS
            (FLOOR 3000 (* CREW 25))))))
  (MACROLET ((CELL (NAME)
               (CDR
                (ASSOC NAME '((CREW . #:CREW904) (AIR-DAYS . #:AIR-DAYS905))))))
    (SYMBOL-MACROLET ((CREW (CELL-VALUE #:CREW904))
                      (AIR-DAYS (CELL-VALUE #:AIR-DAYS905)))
      (SETF CREW 5)
      AIR-DAYS)))
T

* (sheet ((air 3000)
          (crew 4)
          (air-days (floor air (* crew 25)))
          (warning (if (< air-days 14) :low :ok)))
    (observe (cell warning) (lambda (new old) (format t "~&Minerva: air is ~A, was ~A.~%" new old)))
    (list (list air-days warning)
          (progn (setf crew 10) (list air-days warning))
          (progn (setf air 6000) (list air-days warning))))
Minerva: air is LOW, was OK.
Minerva: air is OK, was LOW.
((30 :OK) (12 :LOW) (24 :OK))
```

The expansion is ordinary code from the earlier exercises: a `let*` of a cell and a formula, under `symbol-macrolet`s that make `crew` and `air-days` stand for their values, with the local `cell` macro alongside.  Nothing in it is new; the macro only writes what you'd otherwise write by hand.

In the sheet itself, the body read `air-days` and `warning` as if they were variables, and `setf` of `crew` and `air` propagated through both formulas, glitch-free, with the warning's observer reporting each change of state.  The formulas never mention `cell-value`, and the body never mentions a cell object except through `cell`, which is all a spreadsheet's user sees too: names and formulas.

The symbol macros make the sheet's names behave like variables in every way that matters here, including inside closures, which keep calling `cell-value` when they run, so a closure made in the body always sees the cell's current value.  The next exercise makes the macro refuse sheets that can't work.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-15-sheet-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-17-checking-sheets/">Next &raquo;</a><li>
</ul>
