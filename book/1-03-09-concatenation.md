<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Concatenation</li>
</ol>

## Exercise 1.3.9

# Concatenation

To join strings together, use `concatenate`.  Its first argument is the type of sequence you want back---for strings, `'string`---and the rest are the sequences to join.  For building a string out of different kinds of values, `format` with `nil` as its destination, which you met in Chapter 1.2, is often easier.

### In the REPL

```lisp
(concatenate 'string "Hello, " "Waldo" "!")

(concatenate 'string "Number " 42)

(format nil "Number ~A" 42)

(format nil "~A, ~A!" "Hello" "Waldo")

(format nil "~{~A~^, ~}" '("red" "green" "blue"))

(concatenate 'vector "abc" "def")
```

### What You Should See

```lisp
* (concatenate 'string "Hello, " "Waldo" "!")
"Hello, Waldo!"

* (concatenate 'string "Number " 42)
;; Error (TYPE-ERROR): The value 42 is not of type SEQUENCE

* (format nil "Number ~A" 42)
"Number 42"

* (format nil "~A, ~A!" "Hello" "Waldo")
"Hello, Waldo!"

* (format nil "~{~A~^, ~}" '("red" "green" "blue"))
"red, green, blue"

* (concatenate 'vector "abc" "def")
#(#\a #\b #\c #\d #\e #\f)
```

`concatenate` joins `"Hello, "`, `"Waldo"`, and `"!"` into one string.  But it only joins *sequences*, so it signals an error when you give it the number `42`.  `format nil` doesn't mind: `~A` prints any object as a human-readable string, so it's the easiest way to mix strings and numbers.

`"~{~A~^, ~}"` is a handy `format` recipe for joining several strings with a separator.  `~{` and `~}` loop over a list, `~A` prints each element, and `~^` stops before the separator after the last element.

The last form shows why `concatenate` asks for a result type.  It can join any sequences into any kind of sequence, so asking for a `'vector` gives you a vector of characters instead of a string.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-08-sequence-operations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-10-splitting/">Next &raquo;</a><li>
</ul>
