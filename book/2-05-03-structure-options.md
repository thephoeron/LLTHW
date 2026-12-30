<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Structure Options</li>
</ol>

## Exercise 2.5.3

# Structure Options


`defstruct` takes options in a list with the struct's name.  `:conc-name` changes the prefix of the accessors; `:constructor` renames the constructor, or adds another that takes its arguments by position, a *BOA constructor*, for "by order of arguments"; `:include` builds one struct on another, inheriting its slots; and `:type` builds the struct out of a list or a vector instead of making a new type.  A slot can also be `:read-only`, which leaves `setf` off its accessor.

### In the REPL

```lisp
(defstruct (world (:conc-name w-)
                  (:constructor make-world (name ruler &optional (money "dollars"))))
  "One of the worlds Alec wakes up in."
  (name "" :read-only t)
  ruler
  money)

(defparameter *kansas* (make-world "Kansas" "the President"))

(list (w-name *kansas*) (w-ruler *kansas*) (w-money *kansas*))

(setf (w-ruler *kansas*) "the Governor")

(setf (w-name *kansas*) "Texas")

(defstruct (minister (:include traveller-base))
  "A traveller with a church."
  church)

(defstruct traveller-base
  "What every traveller has."
  name)

(defstruct (minister (:include traveller-base))
  "A traveller with a church."
  church)

(let ((m (make-minister :name "Alec" :church "the Churches of God")))
  (list (traveller-base-name m) (minister-name m) (traveller-base-p m)))

(defstruct (point (:type list))
  "A point stored as a plain list."
  x y)

(make-point :x 3 :y 4)
```

### What You Should See

```lisp
* (defstruct (world (:conc-name w-)
                    (:constructor make-world (name ruler &optional (money "dollars"))))
    "One of the worlds Alec wakes up in."
    (name "" :read-only t)
    ruler
    money)
WORLD

* (defparameter *kansas* (make-world "Kansas" "the President"))
*KANSAS*

* (list (w-name *kansas*) (w-ruler *kansas*) (w-money *kansas*))
("Kansas" "the President" "dollars")

* (setf (w-ruler *kansas*) "the Governor")
"the Governor"

* (setf (w-name *kansas*) "Texas")
;; Error (UNDEFINED-FUNCTION): The function (COMMON-LISP:SETF COMMON-LISP-USER::W-NAME) is undefined.

* (defstruct (minister (:include traveller-base))
    "A traveller with a church."
    church)
;; Error (SIMPLE-ERROR): Class is not yet defined or was undefined: TRAVELLER-BASE

* (defstruct traveller-base
    "What every traveller has."
    name)
TRAVELLER-BASE

* (defstruct (minister (:include traveller-base))
    "A traveller with a church."
    church)
MINISTER

* (let ((m (make-minister :name "Alec" :church "the Churches of God")))
    (list (traveller-base-name m) (minister-name m) (traveller-base-p m)))
("Alec" "Alec" T)

* (defstruct (point (:type list))
    "A point stored as a plain list."
    x y)
POINT

* (make-point :x 3 :y 4)
(3 4)
```

`w-name` and `w-ruler` are the accessors that `:conc-name` asked for, and `make-world` takes its arguments by position, with the money optional.  `setf` works on the ruler, but there's no `setf` function for the name, which is read-only, so assigning it is an error.

The first `minister` fails, because `:include` needs the struct it includes to exist already: the order of definitions matters for structs in a way it doesn't for functions.  Once `traveller-base` is defined, `minister` gets its `name` slot, and its own accessor for it, `minister-name`, as well as the parent's, and a minister is a `traveller-base` too.  That's the only kind of inheritance structs have: one parent each.

The `point` built on a list isn't a new type at all; it's a list with accessors, which is sometimes handy for data you already have as lists.

There's one more limit, and it's the one that matters at the REPL.  The Standard says the consequences of redefining a struct are undefined, and in SBCL, redefining one incompatibly while instances exist offers you restarts and leaves the old instances behind.  CLOS classes can be redefined freely, and their instances are updated to match, as Exercise 2.5.16 shows, which is why they're the better default for anything you're still developing.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-02-structures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-04-classes/">Next &raquo;</a><li>
</ul>
