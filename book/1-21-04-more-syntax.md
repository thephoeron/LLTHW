<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">More Regular Expression Syntax</li>
</ol>

## Exercise 1.21.4

# More Regular Expression Syntax

The last few pieces of the language let you group things together, choose between them, and decide how much to take.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(defun matching (regex &rest strings)
  (remove-if-not (lambda (string) (ppcre:scan regex string)) strings))

(matching "^(ha)+$" "ha" "hahaha" "haa")

(matching "^Hired Girl|Flexible Frank$"
          "Hired Girl" "Flexible Frank" "Hired Girl Mark II")

(matching "^(Hired Girl|Flexible Frank)$"
          "Hired Girl" "Flexible Frank" "Hired Girl Mark II")

(ppcre:scan-to-strings "'.+'" "'Hired Girl' and 'Flexible Frank'")

(ppcre:scan-to-strings "'.+?'" "'Hired Girl' and 'Flexible Frank'")

(ppcre:scan-to-strings "'[^']+'" "'Hired Girl' and 'Flexible Frank'")

(matching "(?i)^pete$" "Pete" "PETE" "Peter")

(defparameter *date*
  "(?x)
   \\b
   \\d{4}      # the year
   - \\d{2}    # the month
   - \\d{2}    # the day
   \\b")

(ppcre:scan-to-strings *date* "Signed on 1970-12-03 by D. B. Davis.")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (defun matching (regex &rest strings)
    (remove-if-not (lambda (string) (ppcre:scan regex string)) strings))
MATCHING

* (matching "^(ha)+$" "ha" "hahaha" "haa")
("ha" "hahaha")

* (matching "^Hired Girl|Flexible Frank$"
            "Hired Girl" "Flexible Frank" "Hired Girl Mark II")
("Hired Girl" "Flexible Frank" "Hired Girl Mark II")

* (matching "^(Hired Girl|Flexible Frank)$"
            "Hired Girl" "Flexible Frank" "Hired Girl Mark II")
("Hired Girl" "Flexible Frank")

* (ppcre:scan-to-strings "'.+'" "'Hired Girl' and 'Flexible Frank'")
"'Hired Girl' and 'Flexible Frank'"
#()

* (ppcre:scan-to-strings "'.+?'" "'Hired Girl' and 'Flexible Frank'")
"'Hired Girl'"
#()

* (ppcre:scan-to-strings "'[^']+'" "'Hired Girl' and 'Flexible Frank'")
"'Hired Girl'"
#()

* (matching "(?i)^pete$" "Pete" "PETE" "Peter")
("Pete" "PETE")

* (defparameter *date*
    "(?x)
   \\b
   \\d{4}      # the year
   - \\d{2}    # the month
   - \\d{2}    # the day
   \\b")
*DATE*

* (ppcre:scan-to-strings *date* "Signed on 1970-12-03 by D. B. Davis.")
"1970-12-03"
#()
```

Parentheses make a *group*, which a quantifier treats as a single thing: `(ha)+` is one or more `ha`s.  A vertical bar means "or".  It has the lowest precedence of anything in the language, so `^Hired Girl|Flexible Frank$` means "either `Hired Girl` at the beginning, or `Flexible Frank` at the end", and that lets the Mark II through.  When you use a bar, put parentheses around the choices.

Quantifiers are *greedy*.  They take as much as they can, and only give some back if the rest of the regex can't match without it.  So `'.+'` runs from the first quotation mark all the way to the last.  A `?` after a quantifier makes it *non-greedy*, and it stops as soon as it can.  The third version does the same by saying what it really means: a quotation mark, then anything that isn't one, and then another.  It's usually the better choice, because it can't go past the next quotation mark, whatever comes after.

`(?i)` at the start of a regex makes it ignore the difference between capitals and small letters.  `(?x)` makes it ignore spaces and newlines, and treat everything from a `#` to the end of the line as a comment.  Regexes get hard to read very quickly.  When one is longer than a few pieces, spread it out like `*date*`, and explain each part.  To match a real space in one of these, use `\s`, or put a backslash in front of it.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-03-syntax/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-05-string-escapes/">Next &raquo;</a><li>
</ul>
