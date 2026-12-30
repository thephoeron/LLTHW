<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Checking Every Case</li>
</ol>

## Exercise 2.6.18

# Checking Every Case


A `match` that leaves out a variant is a bug waiting for that variant, and the macro can find it before the program runs.  From the first pattern's variant, it finds the data type, as the variant's superclass; from the data type's class, it finds the full list of variants; and it refuses the `match` if any is missing, unless there's an `otherwise` clause.  While it's at it, it checks two other mistakes: a pattern whose variant isn't a variant of anything, or belongs to a different type, and a pattern with the wrong number of names for the variant's fields.

Add to the end of `data.lisp`:

```lisp
(defun variant-type (variant)
  "Return the data type that VARIANT, a symbol, belongs to, or signal an error."
  (let ((class (find-class variant nil)))
    (unless (and class (typep class 'data-class)
                 (typep (first (closer-mop:class-direct-superclasses class)) 'data-class))
      (error "~S isn't a variant of any data type." variant))
    (class-name (first (closer-mop:class-direct-superclasses class)))))

(defun check-match (clauses)
  "Signal an error unless CLAUSES name variants of one data type, with the
right number of fields, and cover every variant or end in OTHERWISE."
  (let* ((patterns (remove 'otherwise (mapcar #'first clauses)))
         (type (variant-type (first (first patterns))))
         (variants (data-variants (find-class type))))
    (dolist (pattern patterns)
      (destructuring-bind (variant &rest names) pattern
        (unless (eq (variant-type variant) type)
          (error "~S is a variant of ~S, not ~S." variant (variant-type variant) type))
        (let ((fields (data-fields (find-class variant))))
          (unless (= (length names) (length fields))
            (error "~S has ~D field~:P, ~S, but the pattern ~S names ~D."
                   variant (length fields) fields pattern (length names))))))
    (unless (eq (first (first (last clauses))) 'otherwise)
      (let ((missing (remove-if (lambda (variant) (member variant patterns :key #'first))
                                variants)))
        (when missing
          (error "This match on ~S doesn't handle ~{~S~^, ~}." type missing))))))
```

Replace `match` in `data.lisp` with:

```lisp
(defmacro match (expression &body clauses)
  "Check CLAUSES, evaluate EXPRESSION, and run the clause whose pattern,
(variant name...), names its variant, with each name bound to a field.  A
last clause (otherwise body...) handles any other variant."
  (check-match clauses)
  (let ((value (gensym "VALUE")))
    `(let ((,value ,expression))
       (etypecase ,value
         ,@(loop for (pattern . body) in clauses
                 collect (if (eq pattern 'otherwise)
                             `(t ,@body)
                             (destructuring-bind (variant &rest names) pattern
                               `(,variant
                                 (let ,(loop for name in names
                                             for field in (data-fields (find-class variant))
                                             collect `(,name (slot-value ,value ',field)))
                                   ,@body)))))))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "data.lisp")

(defdata shape
  "A flat shape."
  (circle radius)
  (rect width height)
  (triangle base height))

(defdata cargo
  "Something the ship that takes Lummox home carries."
  (crate contents mass)
  (passenger name))

(macroexpand-1 '(match shape
                  ((circle r) (* pi r r))
                  ((rect w h) (* w h))))

(macroexpand-1 '(match shape
                  ((circle r h) r)
                  (otherwise 0)))

(macroexpand-1 '(match shape
                  ((circle r) r)
                  ((crate c m) m)
                  (otherwise 0)))

(macroexpand-1 '(match shape
                  ((square side) side)
                  (otherwise 0)))

(defun mass (item)
  "Return the mass of ITEM, counting a passenger as 80 kilograms."
  (match item
    ((crate contents mass) (declare (ignore contents)) mass)
    ((passenger name) (declare (ignore name)) 80)))

(reduce #'+ (mapcar #'mass (list (crate "water" 400) (passenger "Betty") (crate "seeds" 3))))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "data.lisp")
T

* (defdata shape
    "A flat shape."
    (circle radius)
    (rect width height)
    (triangle base height))
SHAPE

* (defdata cargo
    "Something the ship that takes Lummox home carries."
    (crate contents mass)
    (passenger name))
CARGO

* (macroexpand-1 '(match shape
                    ((circle r) (* pi r r))
                    ((rect w h) (* w h))))
;; Error (SIMPLE-ERROR): This match on SHAPE doesn't handle TRIANGLE.

* (macroexpand-1 '(match shape
                    ((circle r h) r)
                    (otherwise 0)))
;; Error (SIMPLE-ERROR): CIRCLE has 1 field, (RADIUS), but the pattern (CIRCLE R H) names 2.

* (macroexpand-1 '(match shape
                    ((circle r) r)
                    ((crate c m) m)
                    (otherwise 0)))
;; Error (SIMPLE-ERROR): CRATE is a variant of CARGO, not SHAPE.

* (macroexpand-1 '(match shape
                    ((square side) side)
                    (otherwise 0)))
;; Error (SIMPLE-ERROR): SQUARE isn't a variant of any data type.

* (defun mass (item)
    "Return the mass of ITEM, counting a passenger as 80 kilograms."
    (match item
      ((crate contents mass) (declare (ignore contents)) mass)
      ((passenger name) (declare (ignore name)) 80)))
MASS

* (reduce #'+ (mapcar #'mass (list (crate "water" 400) (passenger "Betty") (crate "seeds" 3))))
483
```

Each bad `match` is refused at macroexpansion time, with an error that says what's wrong in Variorum's terms: a variant left out, a pattern with two names for a one-field variant, a variant of the wrong type, and a name that isn't a variant at all.  Inside a `defun`, the same errors would come when the function was compiled, so a `match` that forgets a variant never runs.

`mass` handles both kinds of cargo and passes the check.  Patterns have to name every field, so the fields a clause doesn't use are declared ignored, which also keeps SBCL from warning about unused variables.

Now add a variant to a type, `(barrel contents litres)` to `cargo` say, and recompile the program.  Every `match` on cargo that doesn't handle barrels is refused, one after another, and the errors are a list of exactly the functions you need to change.  That's what the typed frame offers that the dynamic one doesn't: the compiler finds the places a change affects, before a user does.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-17-match/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-19-costs/">Next &raquo;</a><li>
</ul>
