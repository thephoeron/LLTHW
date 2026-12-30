<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Asking an Object What It Is</li>
</ol>

## Exercise 1.24.8

# Asking an Object What It Is

Every object in Lisp knows its own type.  You've used `typecase` since Exercise 1.13.15 to choose between types that you already had in mind.  Now ask the object an open question: what are you?

### In the REPL

```lisp
(load "diary.lisp")

(type-of 687)

(type-of "Peewee")

(type-of :invisible)

(type-of (find-package :diary))

(class-of 687)

(class-name (class-of "Peewee"))

(typep 687 'integer)

(eq (type-of 687) 'integer)

(typep :invisible 'diary:ink)

(typep :green 'diary:ink)

(subtypep 'diary:entry-too-long 'error)

(subtypep 'diary:ink 'string)

(subtypep '(satisfies evenp) 'integer)
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (type-of 687)
(INTEGER 0 4611686018427387903)

* (type-of "Peewee")
(SIMPLE-ARRAY CHARACTER (6))

* (type-of :invisible)
KEYWORD

* (type-of (find-package :diary))
PACKAGE

* (class-of 687)
#<BUILT-IN-CLASS COMMON-LISP:FIXNUM>

* (class-name (class-of "Peewee"))
SB-KERNEL:SIMPLE-CHARACTER-STRING

* (typep 687 'integer)
T

* (eq (type-of 687) 'integer)
NIL

* (typep :invisible 'diary:ink)
T

* (typep :green 'diary:ink)
NIL

* (subtypep 'diary:entry-too-long 'error)
T
T

* (subtypep 'diary:ink 'string)
NIL
T

* (subtypep '(satisfies evenp) 'integer)
NIL
NIL
```

`type-of` gives you a type, but which one?  An object belongs to a great many types at once.  687 is a number, an integer, and an integer between 0 and 1000, among other things.  Your Lisp picks one, and another Lisp may pick another.  So never compare the result with a type that you expect, as the eighth form does.  687 certainly is an integer, and the answer is still `NIL`.  Ask `typep` instead, which is made for that question.  Keep `type-of` for messages, and for your own curiosity.

`class-of` is steadier.  Every object has exactly one class, and `class-name` turns it into a symbol.  You can still get a surprise, though.  SBCL has special classes of its own, for some kinds of strings and numbers, and the Standard would have been happy with `string` and `integer`.  In Chapter 2.5, you'll make classes of your own, and in Chapter 2.21, you'll ask a class what's inside it.

`typep` knows about the types that you define, too.  `:invisible` is an `ink`, and `:green` isn't.

`subtypep` compares two types, without any object at all.  It returns two values, and you need both.  The first is the answer, and the second tells you whether it's sure.  `NIL` and `T` mean "no".  `NIL` and `NIL`, as in the last form, mean "I don't know".  `satisfies` can hold any function, and Lisp can't tell what `evenp` would say about every object there is.  It's an unusual thing for a program to say, and rather an admirable one.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-07-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-09-packages/">Next &raquo;</a><li>
</ul>
