<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-06-00-extended-types/">Extended Types</a></li>
  <li class="active">Types and Classes</li>
</ol>

## Exercise 2.6.1

# Types and Classes


A *type* is a set of objects.  The type `integer` is the set of all integers, `string` is the set of all strings, and `t` is the set of everything.  A type is named by a *type specifier*, which can be a symbol, like `integer`, or a list, like `(integer 0 100)`, which you'll meet in the next exercise.  `typep` asks whether an object belongs to a type.

A *class* is something different: an object that describes the structure and behaviour of its instances, and that generic functions dispatch on, as in Chapter 2.5.  Every class names a type, the set of its instances.  But not every type is a class: "the integers from 0 to 100" is a perfectly good set of objects, and nothing has that as its class.

### In the REPL

```lisp
(list (typep 7 'integer) (typep 7 'number) (typep 7 'string) (typep 7 t))

(type-of 7)

(type-of 70000000000000000000)

(type-of "Minerva")

(type-of '(1 2 3))

(class-of 7)

(class-of '(1 2 3))

(typep 7 '(integer 0 100))

(find-class 'integer)
```

### What You Should See

```lisp
* (list (typep 7 'integer) (typep 7 'number) (typep 7 'string) (typep 7 t))
(T T NIL T)

* (type-of 7)
(INTEGER 0 4611686018427387903)

* (type-of 70000000000000000000)
(INTEGER 4611686018427387904)

* (type-of "Minerva")
(SIMPLE-ARRAY CHARACTER (7))

* (type-of '(1 2 3))
CONS

* (class-of 7)
#<BUILT-IN-CLASS COMMON-LISP:FIXNUM>

* (class-of '(1 2 3))
#<BUILT-IN-CLASS COMMON-LISP:CONS>

* (typep 7 '(integer 0 100))
T

* (find-class 'integer)
#<BUILT-IN-CLASS COMMON-LISP:INTEGER>
```

`7` belongs to many types at once, `integer`, `number` and `t` among them, because types are sets and sets overlap.  `type-of` picks one of them to report, and the Standard leaves it to the implementation which one, as long as it's a type the object belongs to.  SBCL reports a range for `7`, the non-negative integers that fit in a fixnum; a very large integer gets a range with no upper bound; and a string is reported with its element type and length.

`class-of` always returns a class object, and its answers are coarser: `7` is a `fixnum`, and the list is a `cons`.  `(integer 0 100)` is a type, and `7` belongs to it, but it isn't a class, and can't be: `find-class` only takes symbols, and finds a class for `integer`, but there's nothing it could find for a range.

Keep the two ideas apart, and the rest of the chapter is simple.  Types are for describing and checking values, with `typep`, `check-type` and declarations; classes are for building objects and dispatching on them.  Common Lisp lets them meet where they agree, so that every class can be used as a type, and the built-in types that are classes can be used in methods.

<ul class="pager">
  <li class="previous"><a href="/book/2-06-00-extended-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-06-02-compound/">Next &raquo;</a><li>
</ul>
