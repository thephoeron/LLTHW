<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">Choosing an Equality Predicate</li>
</ol>

## Exercise 1.13.7

# Choosing an Equality Predicate

Now that you've met all four, put them side by side.  This exercise defines a function, `compare`, that asks all four predicates the same question and returns their answers in a list, in order from strictest to most forgiving: `eq`, `eql`, `equal`, `equalp`.

### In the REPL

```lisp
(defun compare (a b)
  (list (eq a b) (eql a b) (equal a b) (equalp a b)))

(compare 'gilead 'gilead)

(compare 1/2 1/2)

(compare 3 3.0)

(compare (list 1 2) (list 1 2))

(compare "Gail" "Gail")

(compare "Gail" "GAIL")

(compare (vector 1 2) (vector 1 2))

(compare 'gail "GAIL")
```

### What You Should See

```lisp
* (defun compare (a b)
    (list (eq a b) (eql a b) (equal a b) (equalp a b)))
COMPARE

* (compare 'gilead 'gilead)
(T T T T)

* (compare 1/2 1/2)
(NIL T T T)

* (compare 3 3.0)
(NIL NIL NIL T)

* (compare (list 1 2) (list 1 2))
(NIL NIL T T)

* (compare "Gail" "Gail")
(NIL NIL T T)

* (compare "Gail" "GAIL")
(NIL NIL NIL T)

* (compare (vector 1 2) (vector 1 2))
(NIL NIL NIL T)

* (compare 'gail "GAIL")
(NIL NIL NIL NIL)
```

Read each result from left to right, and notice that once a predicate says `T`, every predicate to its right says `T` too.  Each one accepts everything the one before it accepts, and a little more: `eql` adds numbers and characters, `equal` adds lists, strings and bit-vectors, and `equalp` adds case-insensitivity, numbers of different types, and arrays.  The only pair nothing accepts is a symbol and a string.

The result for `1/2` shows why you shouldn't use `eq` for numbers: in SBCL, two ratios with the same value are separate objects, so `eq` says no even though the numbers are identical.

So which should you use?  As a rule of thumb, use the strictest one that gives the answer you mean:

* `eq` for symbols and keywords, and when you really do mean "the same object".
* `eql` for numbers of a known type and characters, and anything `eq` would work for.  It's the default for good reason.
* `equal` for lists, strings and trees, when case matters.
* `equalp` when you want case-insensitive strings, numbers compared by value, or arrays compared by their contents.

The choice comes up again in the next chapter.  These four predicates are the only tests the Standard promises you can give a *hash table*, which uses the one you choose to tell its keys apart, so everything you've learned here will apply there, too.

When you know the type of what you're comparing, there's often a better choice than any of these four: predicates made for one type, which the next two exercises cover.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-06-equalp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-08-comparing-numbers/">Next &raquo;</a><li>
</ul>
