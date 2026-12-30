<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Getting the Parts You Want</li>
</ol>

## Exercise 1.21.6

# Getting the Parts You Want

Finding a date is a start, but what you usually want is the year, the month and the day.  Every pair of parentheses in a regex does a second job: as well as grouping, it remembers the text that matched inside it.  That's called a *register*, or a *capturing group*.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(ppcre:scan-to-strings "(\\d{4})-(\\d{2})-(\\d{2})"
                       "Signed on 1970-12-03.")

(ppcre:register-groups-bind (year month day)
    ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on 1970-12-03.")
  (list :year year :month month :day day))

(ppcre:register-groups-bind ((#'parse-integer year month day))
    ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on 1970-12-03.")
  (list :year year :month month :day day))

(ppcre:register-groups-bind (year)
    ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on a Thursday.")
  (list :year year))

(defun parse-price (text)
  (ppcre:register-groups-bind ((#'parse-integer dollars cents))
      ("^\\$(\\d+)(?:\\.(\\d{2}))?$" text)
    (+ (* 100 dollars) (or cents 0))))

(parse-price "$18.50")

(parse-price "$350")

(parse-price "$18.5")

(parse-price "350 dollars")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (ppcre:scan-to-strings "(\\d{4})-(\\d{2})-(\\d{2})"
                         "Signed on 1970-12-03.")
"1970-12-03"
#("1970" "12" "03")

* (ppcre:register-groups-bind (year month day)
      ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on 1970-12-03.")
    (list :year year :month month :day day))
(:YEAR "1970" :MONTH "12" :DAY "03")

* (ppcre:register-groups-bind ((#'parse-integer year month day))
      ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on 1970-12-03.")
    (list :year year :month month :day day))
(:YEAR 1970 :MONTH 12 :DAY 3)

* (ppcre:register-groups-bind (year)
      ("(\\d{4})-(\\d{2})-(\\d{2})" "Signed on a Thursday.")
    (list :year year))
NIL

* (defun parse-price (text)
    (ppcre:register-groups-bind ((#'parse-integer dollars cents))
        ("^\\$(\\d+)(?:\\.(\\d{2}))?$" text)
      (+ (* 100 dollars) (or cents 0))))
PARSE-PRICE

* (parse-price "$18.50")
1850

* (parse-price "$350")
35000

* (parse-price "$18.5")
NIL

* (parse-price "350 dollars")
NIL
```

`scan-to-strings` returns the registers as its second value, in a vector.  `register-groups-bind` is more convenient: it binds each register to a variable, in order, and evaluates its body.  If the regex doesn't match, it skips the body and returns `NIL`.

Registers are always strings.  If you put a function in front of some of the variables, as in the third form, each of them is passed through it first, so you get numbers instead.  You can have several of these lists, with a different function for each, and write `nil` in place of a register that you don't need.

`parse-price` turns a price into a number of cents.  Its cents are optional, so there's a `?` after them.  They need parentheses so that the `?` applies to the dot and the digits together, but we don't want to remember the dot, and that's what `(?:...)` is for: it's a group that doesn't make a register.  When a register takes no part in a match, as with `$350`, its variable is `NIL`, and the function isn't called.  The `(or cents 0)` is there for that.

The last two forms return `NIL`, because the regex is anchored at both ends, and neither string is a price from beginning to end.  `$18.5` is probably a mistake, and it's better to say so than to guess.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-05-string-escapes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-07-every-match/">Next &raquo;</a><li>
</ul>
