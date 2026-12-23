<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Justification</li>
</ol>

## Exercise 1.18.17

# Justification

`~mincol,colinc,minpad,padchar<` and `~>` justify the text between them in a field at least `mincol` columns wide.  Inside, `~;` splits the text into *segments*, and the padding is divided evenly between them: the first segment is pushed to the left edge, the last to the right edge, and any segments in between are spaced out across the middle.  A single segment is pushed to the right.  The colon modifier adds padding before the first segment, and the at-sign modifier adds padding after the last one.

### In the REPL

```lisp
(format nil "~30<Tom~;and~;Pat~>|")

(format nil "~10<Tom~>|~10:@<Tom~>|~10@<Tom~>|")

(format nil "~30:<Tom~;Pat~>|")

(format nil "~30,,,'.<Tom~;Pat~>|")

(format nil "~10<~A~;~A~>|" "Lewis and Clark" "Tom")

(format nil "~5,5<~A~>|" "Bartlett")
```

### What You Should See

```lisp
* (format nil "~30<Tom~;and~;Pat~>|")
"Tom          and           Pat|"

* (format nil "~10<Tom~>|~10:@<Tom~>|~10@<Tom~>|")
"       Tom|   Tom    |Tom       |"

* (format nil "~30:<Tom~;Pat~>|")
"            Tom            Pat|"

* (format nil "~30,,,'.<Tom~;Pat~>|")
"Tom........................Pat|"

* (format nil "~10<~A~;~A~>|" "Lewis and Clark" "Tom")
"Lewis and ClarkTom|"

* (format nil "~5,5<~A~>|" "Bartlett")
"  Bartlett|"
```

The first form spreads three segments over thirty columns.  The second shows the three ways to place a single segment: on the right, by default; centred, with both modifiers; and on the left, with the at-sign, which puts all the padding after it.  The third puts padding before the first segment, so the two names sit apart from each other and from the left edge, and the fourth pads with dots.

The last two forms show what happens when the text doesn't fit.  In the fifth, the segments are already wider than ten columns, so the field just grows to hold them, with `minpad` padding characters between them; `minpad` defaults to 0, so the names run together.  Give it a `minpad` of 1, as `~10,,1<`, to keep them apart.  In the sixth, `colinc` is 5, so the field grows five columns at a time: `"Bartlett"` needs eight, and the next width that fits is ten.

There's one more separator, used only after the first segment: `~:;`.  It turns the first segment into text to print *only if the rest won't fit on the current line*.  Its prefix parameters are the number of columns to keep spare and the width of the line, which is 72 if `format` can't find out the width of its destination; a destination of `nil` is one such case.

### In the REPL

```lisp
(defparameter *crew* "Tom, Pat, and the rest of the crew of the Lewis and Clark")

(format nil "Crew: ~<~%~:;~A~>." *crew*)

(format nil "Crew: ~<~%~0,40:;~A~>." *crew*)
```

### What You Should See

```lisp
* (defparameter *crew* "Tom, Pat, and the rest of the crew of the Lewis and Clark")
*CREW*

* (format nil "Crew: ~<~%~:;~A~>." *crew*)
"Crew: Tom, Pat, and the rest of the crew of the Lewis and Clark."

* (format nil "Crew: ~<~%~0,40:;~A~>." *crew*)
"Crew: 
Tom, Pat, and the rest of the crew of the Lewis and Clark."
```

In the first `format` form, the first segment is a newline, and the line is 72 columns wide, so the crew list fits and the newline is thrown away.  In the second, the line is only 40 columns wide, so the list won't fit, and the newline comes first, starting the list on a line of its own.  This is how you'd wrap long items in a list across several lines.

Justification is an older way to lay out text than the pretty printer you'll meet in Exercise 1.18.25, and the two don't mix: the Standard makes it an error to use `~<...~:;...~>` in the same control string as the pretty-printing directives, or to put most of them inside an ordinary `~<...~>`.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-16-tabulation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-18-skipping/">Next &raquo;</a><li>
</ul>
