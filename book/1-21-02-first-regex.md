<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Your First Regular Expression</li>
</ol>

## Exercise 1.21.2

# Your First Regular Expression

A *regular expression*, or *regex*, is a pattern for text, written as a string in a small language of its own.  Most programming languages have them, and nearly all of those use the same syntax, which came from Perl.  In Common Lisp, they come from the library `cl-ppcre`; the letters stand for "Portable Perl-Compatible Regular Expressions".  Its package has the nickname `PPCRE`.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(ppcre:scan "1970" "Hired Girl, patented in 1970.")

(ppcre:scan "1971" "Hired Girl, patented in 1970.")

(ppcre:scan "[0-9][0-9][0-9][0-9]" "Hired Girl, patented in 1970.")

(ppcre:scan-to-strings "[0-9][0-9][0-9][0-9]"
                       "Hired Girl, patented in 1970.")

(ppcre:scan "Pete" "Where is Pete?")

(ppcre:scan "^Pete" "Where is Pete?")

(ppcre:scan "^Pete" "Pete hates snow.")

(ppcre:scan "^Pete$" "Pete hates snow.")

(ppcre:scan "^Pete$" "Pete")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (ppcre:scan "1970" "Hired Girl, patented in 1970.")
24
28
#()
#()

* (ppcre:scan "1971" "Hired Girl, patented in 1970.")
NIL

* (ppcre:scan "[0-9][0-9][0-9][0-9]" "Hired Girl, patented in 1970.")
24
28
#()
#()

* (ppcre:scan-to-strings "[0-9][0-9][0-9][0-9]"
                         "Hired Girl, patented in 1970.")
"1970"
#()

* (ppcre:scan "Pete" "Where is Pete?")
9
13
#()
#()

* (ppcre:scan "^Pete" "Where is Pete?")
NIL

* (ppcre:scan "^Pete" "Pete hates snow.")
0
4
#()
#()

* (ppcre:scan "^Pete$" "Pete hates snow.")
NIL

* (ppcre:scan "^Pete$" "Pete")
0
4
#()
#()
```

`scan` takes a regex and a string, and looks for the first place in the string that matches.  If it finds one, it returns four values.  The first two are the positions where the match starts and ends, which are just what you need for `subseq`.  The other two are for *registers*, which you'll get to in Exercise 1.21.6.  If there's no match, it returns `NIL`.  `scan-to-strings` does the same, but gives you the text that matched instead of its position.

Letters and digits in a regex match themselves, so `1970` matches only `1970`.  Square brackets make a *character class*, which matches any one of the characters inside it.  `[0-9]` is any digit, and four of them in a row are four digits in a row.  That's the whole of `find-year` from the last exercise, in twenty characters.

A regex can match anywhere in a string, unless you tie it down.  `^` matches the beginning of the string, and `$` matches the end, or just before a newline at the end.  They don't match any characters, only places, so they're called *anchors*.  With both of them, as in the last two forms, the regex has to describe the entire string.  Forgetting them is the most common mistake there is when you use a regex to check whether some input is valid.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-01-without-library/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-03-syntax/">Next &raquo;</a><li>
</ul>
