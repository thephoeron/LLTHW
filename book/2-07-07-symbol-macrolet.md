<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">SYMBOL-MACROLET</li>
</ol>

## Exercise 2.7.7

# SYMBOL-MACROLET


A *symbol macro* is a symbol that expands into a form wherever it's used as a variable.  Exercise 1.11.19 introduced the global kind, `define-symbol-macro`; `symbol-macrolet` makes local ones.  Because the symbol expands into a form, `setf`, `incf` and the other modify macros work through it on the place the form names, which makes symbol macros the tool for giving a short name to a long place.

`with-slots`, from Exercise 2.5.6, is built on `symbol-macrolet`: each slot name becomes a symbol macro for `(slot-value object 'slot)`.

### In the REPL

```lisp
(defparameter *household* (list :cook (list :name "Minerva" :hours 3)
                                :pilot (list :name "Lazarus" :hours 1))
  "Who does what, and for how long.")

(symbol-macrolet ((cook-hours (getf (getf *household* :cook) :hours)))
  (incf cook-hours 2)
  cook-hours)

*household*

(macroexpand-1 '(with-slots (name) traveller (setf name "Lazarus")))

(let ((counts (make-array 3 :initial-element 0)))
  (symbol-macrolet ((first-count (aref counts 0))
                    (last-count (aref counts 2)))
    (incf first-count)
    (setf last-count (+ first-count 10))
    counts))
```

### What You Should See

```lisp
* (defparameter *household* (list :cook (list :name "Minerva" :hours 3)
                                  :pilot (list :name "Lazarus" :hours 1))
    "Who does what, and for how long.")
*HOUSEHOLD*

* (symbol-macrolet ((cook-hours (getf (getf *household* :cook) :hours)))
    (incf cook-hours 2)
    cook-hours)
5

* *household*
(:COOK (:NAME "Minerva" :HOURS 5) :PILOT (:NAME "Lazarus" :HOURS 1))

* (macroexpand-1 '(with-slots (name) traveller (setf name "Lazarus")))
(LET ((#:G659 TRAVELLER))
  (DECLARE (IGNORABLE #:G659))
  (DECLARE (SB-PCL::%VARIABLE-REBINDING #:G659 TRAVELLER))
  (SYMBOL-MACROLET ((NAME (SLOT-VALUE #:G659 'NAME)))
    (SETF NAME "Lazarus")))
T

* (let ((counts (make-array 3 :initial-element 0)))
    (symbol-macrolet ((first-count (aref counts 0))
                      (last-count (aref counts 2)))
      (incf first-count)
      (setf last-count (+ first-count 10))
      counts))
#(1 0 11)
```

`cook-hours` stands for a nested `getf`, and `incf` on it changes the list inside `*household*`, from 3 hours to 5, exactly as if the long form had been written out.  The expansion of `with-slots` shows the same mechanism: a `symbol-macrolet` that turns `name` into a `slot-value` form, so that the `setf` inside sets the slot.  The exact names in SBCL's expansion include a gensym for the object, and differ from run to run.

The array example gives names to two elements, so that the body reads like code with variables, while every use is really an `aref`.

The style guide in Exercise 1.1.7 has one warning about symbol macros: they mustn't disguise expensive work, or work with side effects, as a variable reference, because a reader who sees `cook-hours` expects a variable, which costs nothing to read twice.  A symbol macro for a place is fine; one that calls a function that takes a second, or prints, isn't.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-06-macrolet/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-08-eval-when/">Next &raquo;</a><li>
</ul>
