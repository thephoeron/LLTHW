<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Arrays, Vectors, and Sequences</li>
</ol>

## Exercise 1.7.1

# Arrays, Vectors, and Sequences

You've been working with sequences since Chapter 1.3, where `length`, `elt` and `subseq` worked on strings, and with lists since Chapter 1.4.  Now meet the third member of the family.  An *array* is a collection of elements laid out in one or more dimensions, each element reached by its position, or *index*.  An array with exactly one dimension is a *vector*, and vectors, like lists, are sequences.  The function `vector` builds one from its arguments, and the Lisp printer shows it with the `#( )` syntax.

### In the REPL

```lisp
(defparameter *agents* (vector "Friday" "Boss" "Ian" "Janet"))

*agents*

(typep *agents* 'vector)

(typep *agents* 'sequence)

(length *agents*)

(elt *agents* 0)

(typep "Friday" 'vector)

(typep #2A((1 2) (3 4)) 'array)

(typep #2A((1 2) (3 4)) 'sequence)

(length #2A((1 2) (3 4)))

(car *agents*)
```

### What You Should See

```lisp
* (defparameter *agents* (vector "Friday" "Boss" "Ian" "Janet"))
*AGENTS*

* *agents*
#("Friday" "Boss" "Ian" "Janet")

* (typep *agents* 'vector)
T

* (typep *agents* 'sequence)
T

* (length *agents*)
4

* (elt *agents* 0)
"Friday"

* (typep "Friday" 'vector)
T

* (typep #2A((1 2) (3 4)) 'array)
T

* (typep #2A((1 2) (3 4)) 'sequence)
NIL

* (length #2A((1 2) (3 4)))
;; Error (TYPE-ERROR): The value #2A((1 2) (3 4)) is not of type SEQUENCE

* (car *agents*)
;; Error (TYPE-ERROR): The value #("Friday" "Boss" "Ian" "Janet") is not of type LIST
```

`*agents*` is a vector of four strings, and since it is also a sequence, `length` and `elt` work on it just as they did on strings in Chapter 1.3.  That's no accident: a string *is* a vector, one whose elements are all characters, so `(typep "Friday" 'vector)` is true as well.

`#2A((1 2) (3 4))` is a two-dimensional array---a grid of two rows and two columns, which you'll learn to make yourself in Exercise 1.7.4.  It is an array, but it is not a sequence, so `length` refuses it.  And list operations like `car` work on neither kind: a vector is not a chain of cons-cells, so there is nothing for `car` to take apart.

The Standard says `length` and `car` should signal a `type-error` when they're given something other than a sequence or a list, so you'll see both errors in any implementation, though the wording of the messages varies.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-00-arrays-vectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-02-make-array/">Next &raquo;</a><li>
</ul>
