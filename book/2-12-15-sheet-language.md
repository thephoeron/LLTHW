<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Weathervane: A Language of Sheets</li>
</ol>

## Exercise 2.12.15

# Weathervane: A Language of Sheets


The cells library works, but a group of cells written with it is noisy: every cell needs a variable, every read a `cell-value`, and every change a `setf` of `cell-value`.  A spreadsheet is quieter.  Each cell has a name, and a formula reads other cells by their names, as if they were variables.  Weathervane, the chapter's language, brings that to Lisp: a `sheet` form names its cells in a list of bindings, like `let`'s, where a binding whose form mentions another cell of the sheet is a formula, and any other binding is an input.  In the body, and in the formulas, each cell's name reads its value, and `setf` of an input's name sets it.

```lisp
(sheet ((air 3000)
        (crew 4)
        (air-days (floor air (* crew 25)))
        (warning (if (< air-days 14) :low :ok)))
  (setf crew 10)
  warning)
```

This exercise writes the analysis that the macro, in the next exercise, will use: which names each formula mentions, which bindings are inputs and which are formulas, and an order in which to make the cells so that every formula's inputs exist before it does.  The order is by height, as in Exercise 2.12.7, but worked out from the formulas' text at macroexpansion time, rather than from cells at run time.

Create `sheet.lisp`:

```lisp
;;;; sheet.lisp --- sheets: named input cells and formulas in one form

(defun mentions (form names)
  "Return the members of NAMES that FORM mentions, outside quoted data."
  (cond ((symbolp form) (if (member form names) (list form) '()))
        ((atom form) '())
        ((eq (first form) 'quote) '())
        (t (union (mentions (car form) names) (mentions (cdr form) names)))))

(defun formula-p (binding names)
  "Return true if BINDING's form mentions any of NAMES, which makes it a formula."
  (and (mentions (second binding) names) t))

(defun sheet-order (bindings)
  "Return the names of BINDINGS, inputs first, and each formula after the cells it reads."
  (let ((names (mapcar #'first bindings)))
    (labels ((height (name)
               (let ((reads (mentions (second (assoc name bindings)) names)))
                 (if reads
                     (1+ (reduce #'max (mapcar #'height reads)))
                     0))))
      (stable-sort (copy-list names) #'< :key #'height))))
```

### In the REPL

```lisp
(load "sheet.lisp")

(defparameter *dora* '((air-days (floor air (* crew 25)))
                       (warning (if (< air-days 14) :low :ok))
                       (air 3000)
                       (crew 4)
                       (label '(air crew))))

(defparameter *names* (mapcar #'first *dora*))

(mapcar (lambda (binding) (list (first binding) (formula-p binding *names*))) *dora*)

(sort (mentions (second (first *dora*)) *names*) #'string<)

(sheet-order *dora*)
```

### What You Should See

```lisp
* (load "sheet.lisp")
T

* (defparameter *dora* '((air-days (floor air (* crew 25)))
                         (warning (if (< air-days 14) :low :ok))
                         (air 3000)
                         (crew 4)
                         (label '(air crew))))
*DORA*

* (defparameter *names* (mapcar #'first *dora*))
*NAMES*

* (mapcar (lambda (binding) (list (first binding) (formula-p binding *names*))) *dora*)
((AIR-DAYS T) (WARNING T) (AIR NIL) (CREW NIL) (LABEL NIL))

* (sort (mentions (second (first *dora*)) *names*) #'string<)
(AIR CREW)

* (sheet-order *dora*)
(AIR CREW LABEL AIR-DAYS WARNING)
```

`air-days` and `warning` mention other cells, so they're formulas; `air` and `crew` are inputs, and so is `label`, because the names in its quoted list are data, not reads.  `air-days` reads `air` and `crew` (the `sort` only makes the order of `union`'s result predictable), and `sheet-order` puts the three inputs first, in the order they were written, then `air-days`, then `warning`, which reads `air-days`.

`mentions` is the same kind of walk as in Exercise 2.9.15, with the same limit: a local variable in a formula with the same name as a cell would be mistaken for the cell.  And `sheet-order`, like the task order of Chapter 2.9, would never finish if two formulas read each other.  Exercise 2.12.17 checks for that before ordering.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-14-cells-library/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-16-compiling-sheets/">Next &raquo;</a><li>
</ul>
