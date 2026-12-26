<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-29-00-packaging-libs/">Packaging Lisp Libraries</a></li>
  <li class="active">Package-Inferred Systems</li>
</ol>

## Extra Credit Exercise 2.29.17

# Package-Inferred Systems


`durations.asd` lists every file, and the order they load in, and each file's package is declared in `package.lisp`; it's two descriptions of the same structure, and they can drift apart.  ASDF offers another style, the *package-inferred system*, in which every file is its own package, named after its path in the system, `durations-inferred/units` for `units.lisp`, and starts with its own `defpackage`.  ASDF reads that `defpackage`, and the packages it uses or imports from, and works out the file's dependencies from them: a file that uses `durations-inferred/units` depends on `units.lisp`, without anyone saying so twice.  The system's definition then names only its entry point, a package that collects the others, usually with `uiop:define-package`'s `:use-reexport`, which uses the packages it names and exports what they export.

It suits large projects made of many small packages, which is how its users describe it, and it costs a package per file, with every symbol shared between files exported and imported.  Here a small part of this chapter's library is rewritten in that style, in a directory of its own, as a separate system, `durations-inferred`; ASDF finds it under `~/common-lisp/` like the other.

Create `inferred/durations-inferred.asd`:

```lisp
(defsystem "durations-inferred"
  :description "Part of durations, as a package-inferred system."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :class :package-inferred-system
  :depends-on ("durations-inferred/all"))
```

Create `inferred/units.lisp`:

```lisp
(defpackage :durations-inferred/units
  (:use :cl)
  (:documentation "The units of a duration.")
  (:export #:*units* #:unit-seconds))

(in-package :durations-inferred/units)

(defparameter *units*
  '((#\w . 604800) (#\d . 86400) (#\h . 3600) (#\m . 60) (#\s . 1))
  "Each unit's letter and its length in seconds, from longest to shortest.")

(defun unit-seconds (letter)
  "Return the number of seconds in the unit LETTER, or NIL if it isn't one."
  (cdr (assoc (char-downcase letter) *units*)))
```

Create `inferred/parse.lisp`:

```lisp
(defpackage :durations-inferred/parse
  (:use :cl :durations-inferred/units)
  (:documentation "Reading a duration of a single number and unit.")
  (:export #:parse-simple-duration))

(in-package :durations-inferred/parse)

(defun parse-simple-duration (string)
  "Return the number of seconds STRING describes, a single whole number and unit, such as \"90m\"."
  (let ((seconds (unit-seconds (char string (1- (length string))))))
    (unless seconds
      (error "~S doesn't end with a unit." string))
    (* seconds (parse-integer string :end (1- (length string))))))
```

Create `inferred/all.lisp`:

```lisp
(uiop:define-package :durations-inferred/all
  (:nicknames :durations-inferred)
  (:use-reexport :durations-inferred/units :durations-inferred/parse)
  (:documentation "Everything in durations-inferred."))
```

### In the REPL

```lisp
(asdf:clear-source-registry)

(asdf:load-system "durations-inferred")

(durations-inferred:parse-simple-duration "90m")

durations-inferred:*units*

(asdf:system-depends-on (asdf:find-system "durations-inferred/all"))

(asdf:system-depends-on (asdf:find-system "durations-inferred/parse"))

(asdf:system-depends-on (asdf:find-system "durations-inferred/units"))
```

### What You Should See

```lisp
* (asdf:clear-source-registry)

* (asdf:load-system "durations-inferred")
T

* (durations-inferred:parse-simple-duration "90m")
5400

* durations-inferred:*units*
((#\w . 604800) (#\d . 86400) (#\h . 3600) (#\m . 60) (#\s . 1))

* (asdf:system-depends-on (asdf:find-system "durations-inferred/all"))
("durations-inferred/units" "durations-inferred/parse")

* (asdf:system-depends-on (asdf:find-system "durations-inferred/parse"))
("durations-inferred/units")

* (asdf:system-depends-on (asdf:find-system "durations-inferred/units"))
NIL
```

ASDF found the system, loaded `all.lisp` as its entry point, and from its `define-package` found `parse.lisp` and `units.lisp`, and from `parse.lisp`'s `defpackage` that it needs `units.lisp` first.  Each file is a system of its own, named by its path, and its dependencies are what its package uses.  A package that isn't a file in the system, like `common-lisp`, isn't a dependency, and a package from another system would be found by that system's name, the same way, which is why package-inferred projects name their packages after their files.  The entry package re-exports everything, so a user of the library sees one package, `durations-inferred`, by its nickname.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-16-submitting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-29-18-distributions/">Next &raquo;</a><li>
</ul>
