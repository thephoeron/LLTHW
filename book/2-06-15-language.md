<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Variorum: A Language for Data Types</li>
</ol>

## Exercise 2.6.15

# Variorum: A Language for Data Types


Variorum, the language for this chapter's frame, has two forms.  `define-data` names a data type and its variants, and `match` takes a value of the type apart.  As in every chapter of Part Two so far, design it on paper first, from what it has to describe, as Exercise 1.29.16 describes:

* `(define-data name [documentation] (variant field ...) ...)` defines `name` as a type with the given variants.  Each variant is a subtype of `name`, with a constructor named after it that takes its fields by position, `(circle 3)`, a predicate with `-p` on the end, and a reader for each field, named for the variant and the field, `circle-radius`.  A variant prints as the call that would make it, `(CIRCLE 3)`;
* `(match value ((variant name ...) body ...) ... [(otherwise body ...)])` runs the clause whose variant matches, with each name bound to a field, in order.  A `match` must handle every variant of the type, or end with `otherwise`.

This is a definer, a macro whose name starts with `define-`, which the style guide in Exercise 1.1.7 only allows in two cases, and this is one: a definer for a new algebraic data type whose instances have to be first-class.  First-class here means that `find-class`, `typep`, `subtypep`, `print-object`, `describe` and `documentation` all work on the types and their variants as on any class, which is why the next exercise builds them from CLOS classes, with a metaclass of their own, through closer-mop.

### In the REPL

```lisp
(defparameter *shape-design*
  '(define-data shape
     "A flat shape."
     (circle radius)
     (rect width height)
     (triangle base height))
  "The definition of shapes, as data.")

(defparameter *area-design*
  '(match shape
     ((circle r) (* pi r r))
     ((rect w h) (* w h))
     ((triangle b h) (/ (* b h) 2)))
  "The area of a shape, as data.")

(mapcar #'first (cdddr *shape-design*))

(mapcar #'caar (cddr *area-design*))

(set-difference (mapcar #'first (cdddr *shape-design*))
                (mapcar #'caar (butlast (cddr *area-design*))))
```

### What You Should See

```lisp
* (defparameter *shape-design*
    '(define-data shape
       "A flat shape."
       (circle radius)
       (rect width height)
       (triangle base height))
    "The definition of shapes, as data.")
*SHAPE-DESIGN*

* (defparameter *area-design*
    '(match shape
       ((circle r) (* pi r r))
       ((rect w h) (* w h))
       ((triangle b h) (/ (* b h) 2)))
    "The area of a shape, as data.")
*AREA-DESIGN*

* (mapcar #'first (cdddr *shape-design*))
(CIRCLE RECT TRIANGLE)

* (mapcar #'caar (cddr *area-design*))
(CIRCLE RECT TRIANGLE)

* (set-difference (mapcar #'first (cdddr *shape-design*))
                  (mapcar #'caar (butlast (cddr *area-design*))))
(TRIANGLE)
```

The two designs are lists, so before there's a macro, you can already ask them the questions the macro will ask: what variants does `shape` have, and which does the `match` handle.  The last form leaves the `match`'s last clause out, as if someone had forgotten triangles, and the set difference from Exercise 2.6.9 finds the missing variant.  That's the exhaustiveness check, in one line, and the macro in Exercise 2.6.18 does the same, at macroexpansion time, with the variants it finds in the type's class.

The design leaves things out on purpose.  Fields have no types, because the chapter's earlier exercises cover checking them; patterns don't nest, so `(add (num 1) x)` isn't a pattern, only `(add left right)` is; and every variant has a fixed number of fields.  Those keep the macros short, and each is a good extension to try once the language works.  Chapter 2.21 comes back to the first of them, with a language that's built on this one.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-14-adts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-16-define-data/">Next &raquo;</a><li>
</ul>
