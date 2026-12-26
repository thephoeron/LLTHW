<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Padding the Printer Directives</li>
</ol>

## Exercise 1.18.8

# Padding the Printer Directives

`~A` and `~S` take four prefix parameters, all about padding: `~mincol,colinc,minpad,padcharA`.  The output is padded on the right until it's at least `mincol` columns wide, with at least `minpad` copies of `padchar`, added `colinc` at a time.  The defaults are 0 for `mincol` and `minpad`, 1 for `colinc`, and a space for `padchar`, so with no parameters there's no padding at all.  The at-sign modifier pads on the left instead.

### In the REPL

```lisp
(format nil "~10A|" "Tom")

(format nil "~10@A|" "Tom")

(format nil "~10,,,'.A|" "Pat")

(format nil "~3A|" "Lewis and Clark")

(format nil "~,,2A|" "Tom")

(format nil "~7,3A|" "Pat")

(format nil "~10S|" "Tom")

(format nil "~:A ~A ~:A" nil nil '(nil))
```

### What You Should See

```lisp
* (format nil "~10A|" "Tom")
"Tom       |"

* (format nil "~10@A|" "Tom")
"       Tom|"

* (format nil "~10,,,'.A|" "Pat")
"Pat.......|"

* (format nil "~3A|" "Lewis and Clark")
"Lewis and Clark|"

* (format nil "~,,2A|" "Tom")
"Tom  |"

* (format nil "~7,3A|" "Pat")
"Pat      |"

* (format nil "~10S|" "Tom")
"\"Tom\"     |"

* (format nil "~:A ~A ~:A" nil nil '(nil))
"() NIL (NIL)"
```

The first three forms are the common cases: pad to ten columns on the right, on the left, and with dots instead of spaces.  The fourth shows that `mincol` is a minimum, not a maximum; `"Lewis and Clark"` is wider than three columns, so it's printed whole, with no padding, and nothing is cut off.  The fifth uses `minpad` to insist on two padding characters, however short the text.

The sixth is the subtle one.  `"Pat"` takes three columns, and `colinc` is 3, so padding is added three columns at a time: one step brings it to six columns, which is still less than seven, and a second step brings it to nine.  `colinc` is handy when you want output to line up on regular stops, like tab stops.

`~S` pads exactly the same way, but it counts the quotation marks it prints, so `"Tom"` with its quotation marks takes five of the ten columns.

The colon modifier changes how `~A` and `~S` print `nil`: on its own, as the argument, it comes out as `()`, the empty list, instead of `NIL`.  Inside a list, like `(nil)`, it's still printed as `NIL`.

The third printer directive, `~W`, takes no prefix parameters at all, so it can't pad.  Instead, its modifiers change the printer variables while it prints: the colon binds `*print-pretty*` to true, and the at-sign binds `*print-level*` and `*print-length*` to `nil`, so nothing is abbreviated.

### In the REPL

```lisp
(let ((*print-length* 2))
  (format nil "~W | ~@W" '(1 2 3 4 5) '(1 2 3 4 5)))
```

### What You Should See

```lisp
* (let ((*print-length* 2))
    (format nil "~W | ~@W" '(1 2 3 4 5) '(1 2 3 4 5)))
"(1 2 ...) | (1 2 3 4 5)"
```

With `*print-length*` set to 2, `~W` obeys it and prints only the first two elements, with an ellipsis for the rest.  `~@W` lifts the limit, just for that one argument.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-07-newlines/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-09-unprintable-objects/">Next &raquo;</a><li>
</ul>
