<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">Equality Predicates: EQUALP</li>
</ol>

## Exercise 1.13.6

# Equality Predicates: EQUALP

`equalp` is the most forgiving of the four.  It works like `equal`, but it ignores the case of characters, it compares numbers by their value whatever their type, and it looks inside every kind of array, not just strings and bit-vectors.  It also looks inside hash tables, which you'll meet in the next chapter, and structures, which come in Chapter 2.5.

### In the REPL

```lisp
(equalp "Gail" "GAIL")

(equalp #\g #\G)

(equalp 3 3.0)

(equalp 1/2 0.5)

(equalp (vector 1 2) (vector 1 2.0))

(equalp '(gilead "GAIL") '(gilead "gail"))

(equalp 'gail 'gail)

(equalp 'gail "GAIL")

(equalp 0.0 -0.0)

(assoc "gail" '(("Gilead" . :agent) ("Gail" . :agent)) :test #'equalp)
```

### What You Should See

```lisp
* (equalp "Gail" "GAIL")
T

* (equalp #\g #\G)
T

* (equalp 3 3.0)
T

* (equalp 1/2 0.5)
T

* (equalp (vector 1 2) (vector 1 2.0))
T

* (equalp '(gilead "GAIL") '(gilead "gail"))
T

* (equalp 'gail 'gail)
T

* (equalp 'gail "GAIL")
NIL

* (equalp 0.0 -0.0)
T

* (assoc "gail" '(("Gilead" . :agent) ("Gail" . :agent)) :test #'equalp)
("Gail" . :AGENT)
```

Case no longer matters, for strings or for characters.  Numbers are compared the way `=` compares them, so `3` and `3.0` are `equalp`, and so are `1/2` and `0.5`, and so are `0.0` and `-0.0`.  Vectors are compared element by element with `equalp`, so `#(1 2)` and `#(1 2.0)` match, and lists are too, which is why the two lists with differently cased strings inside them are `equalp`.

Symbols aren't changed at all.  `equalp` compares them with `eq`, so `gail` is `equalp` to itself but not to the string `"GAIL"`, even though the symbol's name is that very string.  When you want to compare a symbol's name with a string, Exercise 1.13.9 shows you how.

`equalp` makes a good test for case-insensitive lookups, like the `assoc` that finds `"Gail"` when you ask for `"gail"`.  Being forgiving has a cost, though: it does more work than the other three, and it will happily call things equal that you might want kept apart.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-05-equal/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-07-choosing-equality/">Next &raquo;</a><li>
</ul>
