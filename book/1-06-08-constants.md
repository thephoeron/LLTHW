<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Numeric Constants</li>
</ol>

## Exercise 1.6.8

# Numeric Constants

Common Lisp defines a few numeric constants for you, the most familiar of which is `pi`.  It is a constant, so never try to change its value, and the Standard says it is the best `long-float` approximation of &pi; that the implementation can provide.

This exercise also compares `pi` with itself using all five of Lisp's equality predicates---and then shows why one of them is not to be trusted with numbers.

### In the REPL

```lisp
pi

(= pi pi)

(eq pi pi)

(eql pi pi)

(equal pi pi)

(equalp pi pi)

(typep pi 'long-float)

(type-of pi)

(eq (expt 2 100) (expt 2 100))

(eql (expt 2 100) (expt 2 100))
```

### What You Should See

```lisp
* pi
3.141592653589793d0

* (= pi pi)
T

* (eq pi pi)
T

* (eql pi pi)
T

* (equal pi pi)
T

* (equalp pi pi)
T

* (typep pi 'long-float)
T

* (type-of pi)
DOUBLE-FLOAT

* (eq (expt 2 100) (expt 2 100))
NIL

* (eql (expt 2 100) (expt 2 100))
T
```

`pi` prints as `3.141592653589793d0`; the `d0` tells you it's a double-float.  Yet `(typep pi 'long-float)` is true.  The Standard allows an implementation to have fewer than four internal float formats, so in SBCL, a long-float and a double-float are the same thing, and `type-of` calls `pi` a `DOUBLE-FLOAT`.  In another Lisp, `pi` might be more precise.

All five equality predicates say that `pi` equals itself, but `eq` deserves a closer look.  `eq` asks whether two things are the very same object, and the Standard says numbers with the same value *need not* be `eq`.  `(eq pi pi)` happened to return `T` in SBCL, but you can't rely on it, and the second-to-last form shows why: two bignums with the same value are *not* `eq` in SBCL, because each call to `expt` built a new one.  `eql` treats numbers of the same type and value as equal, so it returns `T`.  To compare numbers, use `=` when you care about mathematical value and `eql` when you also care about type---never `eq`.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-07-floats/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-09-complex/">Next &raquo;</a><li>
</ul>
