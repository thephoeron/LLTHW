<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Checking Types</li>
</ol>

## Exercise 2.6.6

# Checking Types


There are three ways to check a type at run time, and they differ in what happens when the check fails.  `check-type` takes a place and a type, and signals a correctable error, with a `store-value` restart that asks for a new value and stores it in the place.  `assert` with a `typep` test signals an error with a message of your own.  `etypecase`, from Exercise 2.3.3, chooses a branch by type, and signals an error if none fits.

Here they are guarding a function that loads cargo onto the ship that takes Lummox home.

### In the REPL

```lisp
(deftype crate-mass ()
  "A crate's mass, in kilograms."
  '(integer 1 1000))

(defun load-crate (manifest name mass)
  "Return MANIFEST with a crate called NAME, of MASS kilograms, added."
  (check-type name string)
  (check-type mass crate-mass "a mass from 1 to 1000 kilograms")
  (acons name mass manifest))

(load-crate '() "water" 400)

(load-crate '() "water" 4000)

(handler-bind ((type-error (lambda (condition)
                             (declare (ignore condition))
                             (store-value 999))))
  (load-crate '() "water" 4000))

(defun describe-cargo (item)
  "Return a description of ITEM, which must be a string or a crate."
  (etypecase item
    (string (format nil "a loose ~A" item))
    (cons (format nil "a crate of ~A, ~D kg" (car item) (cdr item)))))

(list (describe-cargo "rope") (describe-cargo '("seeds" . 3)))

(describe-cargo 42)
```

### What You Should See

```lisp
* (deftype crate-mass ()
    "A crate's mass, in kilograms."
    '(integer 1 1000))
CRATE-MASS

* (defun load-crate (manifest name mass)
    "Return MANIFEST with a crate called NAME, of MASS kilograms, added."
    (check-type name string)
    (check-type mass crate-mass "a mass from 1 to 1000 kilograms")
    (acons name mass manifest))
LOAD-CRATE

* (load-crate '() "water" 400)
(("water" . 400))

* (load-crate '() "water" 4000)
;; Error (TYPE-ERROR): The value of MASS is 4000, which is not a mass from 1 to 1000 kilograms.

* (handler-bind ((type-error (lambda (condition)
                               (declare (ignore condition))
                               (store-value 999))))
    (load-crate '() "water" 4000))
(("water" . 999))

* (defun describe-cargo (item)
    "Return a description of ITEM, which must be a string or a crate."
    (etypecase item
      (string (format nil "a loose ~A" item))
      (cons (format nil "a crate of ~A, ~D kg" (car item) (cdr item)))))
DESCRIBE-CARGO

* (list (describe-cargo "rope") (describe-cargo '("seeds" . 3)))
("a loose rope" "a crate of seeds, 3 kg")

* (describe-cargo 42)
;; Error (TYPE-ERROR): 42 fell through ETYPECASE expression. Wanted one of (STRING CONS).
```

The second call fails, with an error that names the place, `mass`, its value, and the description given to `check-type`, "a mass from 1 to 1000 kilograms", which is clearer than the type specifier would be.  At the REPL, the debugger offers the `store-value` restart, which asks you for a new value.

The `handler-bind` chooses that restart in code, with 999 as the new value, and `check-type` stores it in `mass` and checks again, so the crate is loaded at 999 kilograms.  That's what makes `check-type` *correctable*: the place is a variable, so a new value can be put there and the function can carry on.  Exercise 1.19.11 used restarts the same way.

`etypecase` signals a `type-error` too, listing the types it expected.  Use it where a value can be one of several types and each needs different handling; use `check-type` at the start of a function, to guard its arguments; and keep `assert` for checks that aren't about types.  All three run in any compiled code, at every safety level, because they're ordinary code, not declarations.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-05-subtypep/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-07-declaring/">Next &raquo;</a><li>
</ul>
