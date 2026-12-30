<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Splitting and Replacing</li>
</ol>

## Exercise 1.21.8

# Splitting and Replacing

Two more jobs turn up again and again: cutting a string into pieces, and changing the parts of it that match.  In Exercises 1.3.10 and 1.3.11, you did both by hand.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(ppcre:split " " "go   north  quickly")

(ppcre:split "\\s+" "go   north  quickly")

(ppcre:split "\\s*,\\s*" "motors , switches,wire,  solder")

(ppcre:split "\\s*,\\s*" "motors,,wire,")

(ppcre:split "\\s*,\\s*" "motors,,wire," :limit 10)

(ppcre:regex-replace "priest" "A priest who trains priests" "soldier")

(ppcre:regex-replace-all "priest" "A priest who trains priests" "soldier")

(ppcre:regex-replace-all "(\\d{4})-(\\d{2})-(\\d{2})"
                         "From 1970-12-03 to 2000-12-15"
                         "\\3/\\2/\\1")

(ppcre:regex-replace-all "\\$(\\d+)" "Motors at $20, switches at $3"
                         (lambda (match dollars)
                           (declare (ignore match))
                           (format nil "$~D" (* 2 (parse-integer dollars))))
                         :simple-calls t)
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (ppcre:split " " "go   north  quickly")
("go" "" "" "north" "" "quickly")

* (ppcre:split "\\s+" "go   north  quickly")
("go" "north" "quickly")

* (ppcre:split "\\s*,\\s*" "motors , switches,wire,  solder")
("motors" "switches" "wire" "solder")

* (ppcre:split "\\s*,\\s*" "motors,,wire,")
("motors" "" "wire")

* (ppcre:split "\\s*,\\s*" "motors,,wire," :limit 10)
("motors" "" "wire" "")

* (ppcre:regex-replace "priest" "A priest who trains priests" "soldier")
"A soldier who trains priests"
T

* (ppcre:regex-replace-all "priest" "A priest who trains priests" "soldier")
"A soldier who trains soldiers"
T

* (ppcre:regex-replace-all "(\\d{4})-(\\d{2})-(\\d{2})"
                           "From 1970-12-03 to 2000-12-15"
                           "\\3/\\2/\\1")
"From 03/12/1970 to 15/12/2000"
T

* (ppcre:regex-replace-all "\\$(\\d+)" "Motors at $20, switches at $3"
                           (lambda (match dollars)
                             (declare (ignore match))
                             (format nil "$~D" (* 2 (parse-integer dollars))))
                           :simple-calls t)
"Motors at $40, switches at $6"
T
```

`split` takes a regex that describes what comes *between* the pieces.  A single space splits at every space, so three in a row leave empty strings behind, just as your own `split-string` did.  `\s+` treats any run of white space as one separator.  An empty piece in the middle is kept, because it may mean something, but empty ones at the end are dropped, as they are in Perl.  If you need those, too, give `split` a `:limit` with room to spare.

`regex-replace` changes the first match, and `regex-replace-all` changes them all.  In the replacement, `\1`, `\2` and so on stand for the registers, so you can put them back in a different order.

The replacement can also be a function.  With `:simple-calls t`, it's called with the text of the match, followed by each of its registers, and whatever string it returns goes in.  That means that you can compute anything you like in the middle of a replacement, such as doubling every price.  Both functions return a new string, and leave the old one alone.  They also return a second value, which tells you whether anything matched.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-07-every-match/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-09-parse-trees/">Next &raquo;</a><li>
</ul>
