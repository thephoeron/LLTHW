<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Escaping Early</li>
</ol>

## Exercise 1.19.21

# Escaping Early

`~^` is the escape directive.  At its simplest, it ends the iteration you're in---or, at the top level of a control string, the whole `format`---if there are no arguments left.  That's what makes separators come out right: put `~^` before the separator, and on the last pass, with no arguments left, the iteration stops before printing it.

### In the REPL

```lisp
(format nil "~{~A~^, ~}" '(tom pat lewis-and-clark))

(format nil "~{~A~^, ~}" '(tom))

(format nil "Done.~^ ~D warning~:P.~^ ~D error~:P.")

(format nil "Done.~^ ~D warning~:P.~^ ~D error~:P." 3)

(format nil "Done.~^ ~D warning~:P.~^ ~D error~:P." 1 5)

(format nil "~:{~A~^, ~}" '((tom) (pat) (lewis-and-clark)))

(format nil "~:{~A~:^, ~}" '((tom) (pat) (lewis-and-clark)))
```

### What You Should See

```lisp
* (format nil "~{~A~^, ~}" '(tom pat lewis-and-clark))
"TOM, PAT, LEWIS-AND-CLARK"

* (format nil "~{~A~^, ~}" '(tom))
"TOM"

* (format nil "Done.~^ ~D warning~:P.~^ ~D error~:P.")
"Done."

* (format nil "Done.~^ ~D warning~:P.~^ ~D error~:P." 3)
"Done. 3 warnings."

* (format nil "Done.~^ ~D warning~:P.~^ ~D error~:P." 1 5)
"Done. 1 warning. 5 errors."

* (format nil "~:{~A~^, ~}" '((tom) (pat) (lewis-and-clark)))
"TOMPATLEWIS-AND-CLARK"

* (format nil "~:{~A~:^, ~}" '((tom) (pat) (lewis-and-clark)))
"TOM, PAT, LEWIS-AND-CLARK"
```

The first two forms are the comma-separated list you've been waiting for, with one item and with several.  The next three, from the Standard's own example, use `~^` at the top level: the control string stops as soon as there's nothing left to print, so you can pass as many of the counts as you have.

Inside `~:{`, there's a catch.  Each pass gets its own sublist as its arguments, so `~^` only checks whether that sublist is used up---and since each sublist here has just one element, it always is.  `~^` ends each pass early, and the commas never appear.  `~:^` is the escape you want: inside `~:{` or `~:@{`, it ends the *whole* iteration when the current sublist is the last one.

`~^` can also take prefix parameters, usually `V` or `#`, so you can stop on a condition of your own.  With one parameter, it stops if the parameter is zero; with two, if they're equal; and with three, if the first is less than or equal to the second, and the second is less than or equal to the third.  `~^` with no parameters is the same as `~#^`: stop if the number of arguments left is zero.

Now you can build the English list from the end of Exercise 1.19.19.  `~#[` handles none, one and two items, and the default clause uses `~@{` and `~^` for three or more:

### In the REPL

```lisp
(defparameter *crew-list*
  "~#[nobody~;~A~;~A and ~A~:;~@{~#[~;and ~]~A~^, ~}~]")

(format nil *crew-list*)

(format nil *crew-list* "Tom")

(format nil *crew-list* "Tom" "Pat")

(format nil *crew-list* "Tom" "Pat" "the crew of the Lewis and Clark")
```

### What You Should See

```lisp
* (defparameter *crew-list*
    "~#[nobody~;~A~;~A and ~A~:;~@{~#[~;and ~]~A~^, ~}~]")
*CREW-LIST*

* (format nil *crew-list*)
"nobody"

* (format nil *crew-list* "Tom")
"Tom"

* (format nil *crew-list* "Tom" "Pat")
"Tom and Pat"

* (format nil *crew-list* "Tom" "Pat" "the crew of the Lewis and Clark")
"Tom, Pat, and the crew of the Lewis and Clark"
```

In the default clause, each pass checks how many arguments are left before it prints a name: with exactly one left, it prints `and ` first.  Read it through slowly, keeping track of the arguments, until you're sure why it works.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-20-iteration/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-22-recursive-processing/">Next &raquo;</a><li>
</ul>
