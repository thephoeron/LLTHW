<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Structures</li>
</ol>

## Exercise 2.5.2

# Structures


`defstruct` defines a new kind of object with named slots, and writes most of the code you need to use it: a constructor called `make-` and the struct's name, which takes a keyword argument for each slot; a predicate that ends in `-p`; a copier called `copy-` and the name; and an accessor for each slot, named for the struct and the slot, which works with `setf`.  A slot can have a default value, and a struct prints in a form you can read back.

Here's Alec's record in the world where the novel starts.

### In the REPL

```lisp
(defstruct traveller
  "Someone moving from world to world."
  (name "nobody")
  (calling "none")
  (cash 0))

(defparameter *alec* (make-traveller :name "Alec" :calling "deacon" :cash 40))

*alec*

(traveller-name *alec*)

(setf (traveller-cash *alec*) 12)

(traveller-p *alec*)

(traveller-p "Alec")

(defparameter *copy* (copy-traveller *alec*))

(setf (traveller-name *copy*) "Alex")

(list (traveller-name *alec*) (traveller-name *copy*))

(make-traveller)

(type-of *alec*)
```

### What You Should See

```lisp
* (defstruct traveller
    "Someone moving from world to world."
    (name "nobody")
    (calling "none")
    (cash 0))
TRAVELLER

* (defparameter *alec* (make-traveller :name "Alec" :calling "deacon" :cash 40))
*ALEC*

* *alec*
#S(TRAVELLER :NAME "Alec" :CALLING "deacon" :CASH 40)

* (traveller-name *alec*)
"Alec"

* (setf (traveller-cash *alec*) 12)
12

* (traveller-p *alec*)
T

* (traveller-p "Alec")
NIL

* (defparameter *copy* (copy-traveller *alec*))
*COPY*

* (setf (traveller-name *copy*) "Alex")
"Alex"

* (list (traveller-name *alec*) (traveller-name *copy*))
("Alec" "Alex")

* (make-traveller)
#S(TRAVELLER :NAME "nobody" :CALLING "none" :CASH 0)

* (type-of *alec*)
TRAVELLER
```

One form wrote seven functions: `make-traveller`, `traveller-p`, `copy-traveller` and the three accessors, plus a reader for each that `setf` can use.  `*alec*` prints as `#S(TRAVELLER ...)`, a form the reader understands, so you could paste it back into the REPL and get an equal struct.  `make-traveller` with no arguments fills every slot with its default.

`copy-traveller` makes a new struct with the same slot values, so changing the copy's name leaves Alec's alone.  It's a shallow copy: if a slot held a list, both structs would hold the same list, as with the shared structure in Exercise 1.4.18.  And `type-of` shows that `defstruct` defined a type, `traveller`, which `typep`, `typecase` and, as Exercise 2.5.10 shows, `defmethod` can all use.

Structs are fast and compact, because the compiler knows their layout: an accessor is usually a single memory reference.  That's their strength, and the next exercise shows the options that make them flexible, and the limit that makes CLOS classes the better default.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-01-generic-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-03-structure-options/">Next &raquo;</a><li>
</ul>
