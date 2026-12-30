<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">What SBCL Infers</li>
</ol>

## Extra Credit Exercise 2.6.21

# What SBCL Infers


SBCL doesn't wait for declarations to reason about types.  As it compiles a function, it works out what it can: the types of constants, the result types of the standard functions it calls, and the types that tests like `integerp` establish inside an `if`.  It uses what it learns to choose faster code, and to warn about calls that can't succeed, and `describe` on a function shows the type it derived for it.

Where inference stops is at the edges of what SBCL can see: a call to a global function that might be redefined, whose result could be anything.

### In the REPL

```lisp
(require :sb-introspect)

(defun half-mass (mass)
  "Return half of MASS, as an integer."
  (floor mass 2))

(defun crate-label (name mass)
  "Return a label for a crate called NAME, of MASS kilograms."
  (if (and (stringp name) (integerp mass))
      (format nil "~A: ~D kg" name mass)
      :invalid))

(defun lengths (names)
  "Return the length of each of NAMES."
  (mapcar #'length names))

(defun first-char (name)
  "Return the first character of NAME, a string."
  (declare (string name))
  (char name 0))

(dolist (name '(half-mass crate-label lengths first-char))
  (format t "~&~A: ~S~%" name
          (sb-introspect:function-type (symbol-function name))))
```

### What You Should See

```lisp
* (require :sb-introspect)
("SB-INTROSPECT")

* (defun half-mass (mass)
    "Return half of MASS, as an integer."
    (floor mass 2))
HALF-MASS

* (defun crate-label (name mass)
    "Return a label for a crate called NAME, of MASS kilograms."
    (if (and (stringp name) (integerp mass))
        (format nil "~A: ~D kg" name mass)
        :invalid))
CRATE-LABEL

* (defun lengths (names)
    "Return the length of each of NAMES."
    (mapcar #'length names))
LENGTHS

* (defun first-char (name)
    "Return the first character of NAME, a string."
    (declare (string name))
    (char name 0))
FIRST-CHAR

* (dolist (name '(half-mass crate-label lengths first-char))
    (format t "~&~A: ~S~%" name
            (sb-introspect:function-type (symbol-function name))))
HALF-MASS: (FUNCTION (T) (VALUES INTEGER (OR FLOAT (RATIONAL 0 (2))) &OPTIONAL))
CRATE-LABEL: (FUNCTION (T T)
              (VALUES (OR SIMPLE-STRING (MEMBER :INVALID)) &OPTIONAL))
LENGTHS: (FUNCTION (T) (VALUES LIST &OPTIONAL))
FIRST-CHAR: (FUNCTION (STRING) (VALUES CHARACTER &OPTIONAL))
NIL
```

Each line is the type SBCL derived for a function.  `half-mass` takes anything, since nothing was declared, but returns two values from `floor`: SBCL knows that the first is an integer, and that the second, the remainder after dividing by 2, is either a float or a rational from 0 up to 2, not including 2.  `crate-label` returns either a string, from `format nil`, or the keyword `:invalid`, so its result type is `(or simple-string (member :invalid))`, worked out with no declarations at all.  `lengths` returns a list, and `first-char` a character, the second because its argument was declared a string, and `char` on a string returns a character.

`sb-introspect` is a contributed module that ships with SBCL, which `require` loads.  `describe` on each function prints the same derived type, in its `Derived type:` line, along with everything else it knows.

Inference is why SBCL can warn about mistakes in code with no declarations at all, and why a few well-placed declarations, on the arguments of a function, often make the rest of it fast: SBCL infers the types of everything computed from them.  It's also why the Standard's permission to treat calls within a file as calls to known functions, mentioned in Exercise 2.4.20, matters: inference can follow a call into a function it knows will stay the same.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-20-recursive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-00-metaprogramming/">Next &raquo;</a><li>
</ul>
