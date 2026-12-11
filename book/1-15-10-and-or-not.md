<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">AND, OR, and NOT</li>
</ol>

## Exercise 1.15.10

# AND, OR, and NOT

`and` and `or` look like logical operators, and you've used them that way since Chapter 1.1.  But they're macros, not functions, and that makes them control flow.  `and` evaluates its forms from left to right, and stops at the first one that returns `nil`; `or` evaluates its forms from left to right, and stops at the first one that returns anything else.  `not` is an ordinary function.

### In the REPL

```lisp
(and 1 2 3)

(and 1 nil (print "never printed"))

(and)

(or nil nil 'gail)

(or (print "printed") (print "never printed"))

(or)

(defun nickname (person)
  (or (getf person :nickname) (getf person :name) "nobody"))

(nickname '(:name "Baldwin" :nickname "Kettle Belly"))

(nickname '(:name "Gilead"))

(nickname '())

(not nil)

(not 0)

(not '(gilead))
```

### What You Should See

```lisp
* (and 1 2 3)
3

* (and 1 nil (print "never printed"))
NIL

* (and)
T

* (or nil nil 'gail)
GAIL

* (or (print "printed") (print "never printed"))

"printed" 
"printed"

* (or)
NIL

* (defun nickname (person)
    (or (getf person :nickname) (getf person :name) "nobody"))
NICKNAME

* (nickname '(:name "Baldwin" :nickname "Kettle Belly"))
"Kettle Belly"

* (nickname '(:name "Gilead"))
"Gilead"

* (nickname '())
"nobody"

* (not nil)
T

* (not 0)
NIL

* (not '(gilead))
NIL
```

`and` returns the value of its last form when all of them are true, so `(and 1 2 3)` returns `3`, not `T`.  When it meets a false value, it stops: the `print` after the `nil` never runs.  This is called *short-circuit evaluation*, and you can rely on it.  `or` returns the first true value it finds, and doesn't evaluate anything after it, so only one string is printed.

With no forms at all, `and` returns `T` and `or` returns `NIL`---there is nothing to make `and` false, and nothing to make `or` true.

`nickname` puts `or` to its most common use: picking the first of several possible values.  It returns Kettle Belly Baldwin's nickname when there is one, then falls back to the person's name, then to `"nobody"`.  You'll see this idiom everywhere, because it says exactly what it means.

`not` returns `T` for `nil` and `NIL` for anything else.  It's the same function as `null`, which you met in Exercise 1.15.2; the difference is only in what they tell the reader.  Use `null` when you're asking whether a list is empty, and `not` when you're turning a true value into a false one.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-09-comparing-characters-strings/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-11-if/">Next &raquo;</a><li>
</ul>
