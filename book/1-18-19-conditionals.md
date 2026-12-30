<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Conditionals</li>
</ol>

## Exercise 1.18.19

# Conditionals

`~[` and `~]` surround a set of *clauses*, separated by `~;`, and choose exactly one of them to process.  Plain `~[` consumes an argument, which must be an integer, and chooses that clause, counting from zero.  If there's no clause with that number, none is chosen, and no error is signaled: the output simply carries on after `~]`.  If the last separator is `~:;` instead of `~;`, the last clause is a default, chosen whenever no other clause is.  And a prefix parameter, as in `~n[`, chooses a clause by its own value, without consuming an argument at all.

### In the REPL

```lisp
(format nil "~[zero~;one~;two~]" 1)

(format nil "[~[zero~;one~;two~]]" 5)

(format nil "~[zero~;one~:;many~]" 5)

(format nil "~:[no~;yes~] ~:[no~;yes~]" nil 0)

(format nil "~@[~A ~]Broadbent" nil)

(format nil "~@[~A ~]Broadbent" "Dak")

(format nil "~#[no doubles~;~A~;~A and ~A~:;~A, ~A, and more~]" "Dak" "Rog")
```

### What You Should See

```lisp
* (format nil "~[zero~;one~;two~]" 1)
"one"

* (format nil "[~[zero~;one~;two~]]" 5)
"[]"

* (format nil "~[zero~;one~:;many~]" 5)
"many"

* (format nil "~:[no~;yes~] ~:[no~;yes~]" nil 0)
"no yes"

* (format nil "~@[~A ~]Broadbent" nil)
"Broadbent"

* (format nil "~@[~A ~]Broadbent" "Dak")
"Dak Broadbent"

* (format nil "~#[no doubles~;~A~;~A and ~A~:;~A, ~A, and more~]" "Dak" "Rog")
"Dak and Rog"
```

The first three forms choose clauses by number, including one that's out of range, and one that falls through to the default.

`~:[` is the conditional you'll use most.  It consumes one argument and has exactly two clauses: the first if the argument is false, and the second if it's true.  Notice the order: false comes first, which is the opposite of `if` from Chapter 1.13.  Remember also that any object other than `nil` is true, so `0` chooses the second clause.

`~@[` has a single clause, which is processed only if the argument is true.  If it is, the argument isn't consumed; it's left for the clause to use, as `~A` uses `"Dak"` here.  If the argument is false, it is consumed, and the clause is skipped.  This makes `~@[` the natural way to print optional parts of a message.

The last form uses the `#` parameter from Exercise 1.18.3 to choose a clause by the number of arguments left.  Each clause knows exactly how many arguments it will get, so it can use them directly, and the `~:;` default handles three or more.  Try it with none, one and four arguments.

The Standard's own examples build an English list---"none", "FOO", "FOO and BAR", "FOO, BAR, and BAZ"---by combining `~#[` with the iteration you'll learn next, and the `~^` from Exercise 1.18.21.  By the end of those two exercises you'll be able to write it yourself.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-18-skipping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-20-iteration/">Next &raquo;</a><li>
</ul>
