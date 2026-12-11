<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">Predicate Functions</li>
</ol>

## Exercise 1.15.2

# Predicate Functions

A *predicate* is a function that answers a yes-or-no question about its arguments, returning a generalized boolean.  Common Lisp has dozens of them.  Most of their names end in `p`, as the style guide in Exercise 1.1.7 explained: `numberp`, `stringp` and `evenp` add a bare "p" to a single word, while a name that already has dashes, like `bit-vector-p`, adds "-p".  A few older predicates, like `null` and `atom`, have no suffix at all.

Writing your own predicate is just writing a function that returns true or false, with a name that follows the same convention.

### In the REPL

```lisp
(numberp 42)

(numberp "42")

(stringp "Gilead")

(symbolp 'gilead)

(symbolp nil)

(listp nil)

(consp nil)

(null nil)

(null '(gilead))

(evenp 42)

(digit-char-p #\7)

(digit-char-p #\G)

(defun new-man-p (person)
  (getf person :new-man))

(new-man-p '(:name "Gilead" :new-man t))

(new-man-p '(:name "Gail" :new-man :yes))

(new-man-p '(:name "Jerry"))
```

### What You Should See

```lisp
* (numberp 42)
T

* (numberp "42")
NIL

* (stringp "Gilead")
T

* (symbolp 'gilead)
T

* (symbolp nil)
T

* (listp nil)
T

* (consp nil)
NIL

* (null nil)
T

* (null '(gilead))
NIL

* (evenp 42)
T

* (digit-char-p #\7)
7

* (digit-char-p #\G)
NIL

* (defun new-man-p (person)
    (getf person :new-man))
NEW-MAN-P

* (new-man-p '(:name "Gilead" :new-man t))
T

* (new-man-p '(:name "Gail" :new-man :yes))
:YES

* (new-man-p '(:name "Jerry"))
NIL
```

The type predicates ask what kind of object you have.  Look at `nil` again: it is a symbol, it is a list, and it is not a cons---the empty list has no car and no cdr to hold, as you saw in Exercise 1.4.1.  `null` asks the one question that matters most for conditionals: is this the false value?

`digit-char-p` shows a predicate returning a generalized boolean.  Instead of `t`, it returns the digit's weight, `7`, which is both true and useful; for a character that isn't a digit, it returns `nil`.  Not every predicate does this: the Standard says exactly which ones return `t` and which return something else, so check the HyperSpec when the difference matters to you.

`new-man-p` is a predicate of your own.  It looks up `:new-man` in a property list, as you did in Chapter 1.5, and returns whatever it finds.  For Gilead that's `T`; for Gail it's `:YES`, which is just as true; and for Jerry, whose plist has no `:new-man` property at all, `getf` returns `nil`.  The function never mentions true or false, but it is a predicate all the same---the name tells the reader how to use it.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-01-generalized-booleans/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-03-eq/">Next &raquo;</a><li>
</ul>
