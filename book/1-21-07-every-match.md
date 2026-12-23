<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Finding Every Match</li>
</ol>

## Exercise 1.21.7

# Finding Every Match

`scan` stops at the first match.  When a text has many, there's a whole family of operators that go on to the end.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(defparameter *log* "1970-11-02 Belle: bought 3 motors
1970-11-05 Dan: sold 2 robots
1970-11-09 Belle: bought 12 switches
1970-12-03 Miles: sold 5 robots")

(ppcre:all-matches-as-strings "\\d{4}-\\d{2}-\\d{2}" *log*)

(ppcre:count-matches "sold" *log*)

(ppcre:all-matches "sold" *log*)

(ppcre:do-matches-as-strings (name "[A-Z][a-z]+" *log*)
  (format t "~A was here.~%" name))

(ppcre:do-register-groups (thing) ("(\\w+)$" *log*)
  (print thing))

(ppcre:do-register-groups (thing) ("(?m)(\\w+)$" *log*)
  (print thing))

(defun count-things (log)
  (let ((totals (make-hash-table :test 'equal)))
    (ppcre:do-register-groups ((#'parse-integer count) thing)
        ("(?m)(\\d+) (\\w+)$" log totals)
      (incf (gethash thing totals 0) count))))

(gethash "robots" (count-things *log*))
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (defparameter *log* "1970-11-02 Belle: bought 3 motors
1970-11-05 Dan: sold 2 robots
1970-11-09 Belle: bought 12 switches
1970-12-03 Miles: sold 5 robots")
*LOG*

* (ppcre:all-matches-as-strings "\\d{4}-\\d{2}-\\d{2}" *log*)
("1970-11-02" "1970-11-05" "1970-11-09" "1970-12-03")

* (ppcre:count-matches "sold" *log*)
2

* (ppcre:all-matches "sold" *log*)
(50 54 119 123)

* (ppcre:do-matches-as-strings (name "[A-Z][a-z]+" *log*)
    (format t "~A was here.~%" name))
Belle was here.
Dan was here.
Belle was here.
Miles was here.
NIL

* (ppcre:do-register-groups (thing) ("(\\w+)$" *log*)
    (print thing))

"robots"
NIL

* (ppcre:do-register-groups (thing) ("(?m)(\\w+)$" *log*)
    (print thing))

"motors"
"robots"
"switches"
"robots"
NIL

* (defun count-things (log)
    (let ((totals (make-hash-table :test 'equal)))
      (ppcre:do-register-groups ((#'parse-integer count) thing)
          ("(?m)(\\d+) (\\w+)$" log totals)
        (incf (gethash thing totals 0) count))))
COUNT-THINGS

* (gethash "robots" (count-things *log*))
7
T
```

`all-matches-as-strings` returns a list of everything that matched, and `count-matches` tells you how many there were.  `all-matches` gives you positions, two for each match.

The macros whose names begin with `do-` work like `dolist`: they bind a variable to each match in turn, and evaluate their body.  `do-register-groups` binds the registers of each match, as `register-groups-bind` does for one.

`$` needs some care here.  It normally means the end of the whole string, so the first attempt to print the last word of each line found only one.  With `(?m)`, for "multi-line", `^` and `$` match at the beginning and the end of *every line*.

`count-things` puts it all together.  For each line, it takes a number and the word after it, and adds the number to a total for that word, in a hash table, as you did in Exercise 1.14.8.  The last item in the list after the regex is the value to return at the end, just as in `dolist`.  In four lines of Lisp, you've turned a piece of text into data that you can ask questions of.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-06-registers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-08-split-replace/">Next &raquo;</a><li>
</ul>
