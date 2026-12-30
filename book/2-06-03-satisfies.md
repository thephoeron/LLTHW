<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">SATISFIES</li>
</ol>

## Exercise 2.6.3

# SATISFIES


`(satisfies predicate)` is the type of every object for which `predicate` returns true.  It turns any test into a type, which makes it the most general type specifier there is, with one rule: the predicate has to be the *name* of a global function of one argument, not a `lambda` expression, because a type specifier is data and has to make sense wherever it's read.

On its own, `satisfies` is risky, since the predicate will be called on anything, so it's usually combined with `and`, after a type that guards it.

### In the REPL

```lisp
(defun even-integer-p (object)
  "Return true if OBJECT is an even integer."
  (and (integerp object) (evenp object)))

(typep 4 '(satisfies even-integer-p))

(typep "four" '(satisfies even-integer-p))

(typep "four" '(satisfies evenp))

(typep "four" '(and integer (satisfies evenp)))

(typep 4 '(satisfies (lambda (n) (evenp n))))

(defun crew-name-p (object)
  "Return true if OBJECT is the name of one of the crew."
  (and (stringp object)
       (member object '("John Thomas" "Betty" "Lummox") :test #'string=)
       t))

(mapcar (lambda (name) (typep name '(satisfies crew-name-p))) '("John Thomas" "Ftaeml" 42))
```

### What You Should See

```lisp
* (defun even-integer-p (object)
    "Return true if OBJECT is an even integer."
    (and (integerp object) (evenp object)))
EVEN-INTEGER-P

* (typep 4 '(satisfies even-integer-p))
T

* (typep "four" '(satisfies even-integer-p))
NIL

* (typep "four" '(satisfies evenp))
;; Error (TYPE-ERROR): The value "four" is not of type INTEGER

* (typep "four" '(and integer (satisfies evenp)))
NIL

* (typep 4 '(satisfies (lambda (n) (evenp n))))
;; Error (TYPE-ERROR): The SATISFIES predicate name is not a symbol: (LAMBDA (N) (EVENP N))

* (defun crew-name-p (object)
    "Return true if OBJECT is the name of one of the crew."
    (and (stringp object)
         (member object '("John Thomas" "Betty" "Lummox") :test #'string=)
         t))
CREW-NAME-P

* (mapcar (lambda (name) (typep name '(satisfies crew-name-p))) '("John Thomas" "Ftaeml" 42))
(T NIL NIL)
```

`even-integer-p` checks the type of its argument before calling `evenp`, so it's safe on anything, and `(satisfies even-integer-p)` works as a type.  `(satisfies evenp)` isn't safe: `typep` calls `evenp` on a string, and that's an error.  Putting `integer` first, in an `and`, guards it, because `and` types are tested from left to right, and `typep` stops at the first that fails.

A `lambda` expression isn't allowed: SBCL rejects it, because `satisfies` wants a symbol.  `crew-name-p` shows the usual pattern, a named predicate that checks the type it expects and then the property, so that `(satisfies crew-name-p)` can be used as a type anywhere.

The price of `satisfies` is that a predicate is opaque.  The compiler can't look inside it, so it can't reason about the type, and Exercise 2.6.5 shows what that does to `subtypep`.  Prefer a compound type specifier when one says what you mean, and use `satisfies` for the properties no specifier can express.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-02-compound/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-04-deftype/">Next &raquo;</a><li>
</ul>
