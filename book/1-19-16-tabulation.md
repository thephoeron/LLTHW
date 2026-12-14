<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Tabulation</li>
</ol>

## Exercise 1.19.16

# Tabulation

`~T` moves the output to a column, by printing spaces.  `~colnum,colincT` moves to column `colnum`; if the output is already at or past that column, it moves on to the next column that's `colnum` plus a multiple of `colinc`.  Both parameters default to 1.  With the at-sign modifier, `~colrel,colinc@T` moves *relative* to where the output is now: it prints `colrel` spaces, then as many more as it takes to reach a multiple of `colinc`.

Columns are counted from zero, at the start of the line.  That means `~T` needs to know which column the output is in, and the easiest way to make sure it does is to start from a fresh string, with a destination of `nil`.

### In the REPL

```lisp
(format nil "~A~12T~A~%~A~12T~A" "Name" "Ship" "Tom" "Lewis and Clark")

(format nil "Tom~20TPat")

(format nil "Lewis and Clark~10,8TTom")

(format nil "Tom~4@TPat")

(format nil "Tom~3,8@TPat")
```

### What You Should See

```lisp
* (format nil "~A~12T~A~%~A~12T~A" "Name" "Ship" "Tom" "Lewis and Clark")
"Name        Ship
Tom         Lewis and Clark"

* (format nil "Tom~20TPat")
"Tom                 Pat"

* (format nil "Lewis and Clark~10,8TTom")
"Lewis and Clark   Tom"

* (format nil "Tom~4@TPat")
"Tom    Pat"

* (format nil "Tom~3,8@TPat")
"Tom     Pat"
```

The first form is a small table: `~12T` moves to column 12 on each line, so the second column lines up however long the first one is.  The second form moves to column 20 directly.

In the third form, `"Lewis and Clark"` is fifteen characters long, which is already past column 10, so `~10,8T` moves on to column 18, the first of 10, 18, 26 and so on that's still ahead.  If `colinc` were 0, it wouldn't move at all.

The last two forms use relative tabulation.  `~4@T` prints four spaces after `Tom`, wherever `Tom` happened to end.  `~3,8@T` prints three spaces, which brings the output to column 6, and then two more, to reach column 8, the next multiple of 8: that's how a tab key works.

The Standard admits that `format` can't always tell which column the output is in---a stream may not keep track, for instance.  When it can't, it may guess, by counting from the last newline it printed, or by assuming the output started at column zero; and at worst, `~T` may simply print two spaces.  When you need columns you can count on, format the text into a string with a destination of `nil`, and then print the string.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-15-case-conversion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-17-justification/">Next &raquo;</a><li>
</ul>
