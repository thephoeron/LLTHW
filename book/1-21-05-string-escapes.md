<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">String Escapes</li>
</ol>

## Exercise 1.21.5

# String Escapes

Two languages use the backslash here, and they get in each other's way.  In a regex, `\d` means a digit, and `\.` means a real dot and not "any character".  But before `cl-ppcre` ever sees your regex, the Lisp reader has read it as a string, and in a string, a backslash means "take the next character as it is", as you learned in Exercise 1.2.2.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(length "\d")

(length "\\d")

(write-line "\\$\\d+\\.\\d{2}")

(ppcre:scan-to-strings "\\$\\d+\\.\\d{2}" "One staff: $350.00")

(ppcre:scan-to-strings "\$\d+\.\d{2}" "One staff: $350.00")

(defun find-text (text lines)
  (remove-if-not (lambda (line) (ppcre:scan text line)) lines))

(defparameter *notes*
  '("Ask Scheer about the stock." "Jeff (the scout) needs a map."
    "The motor costs $18.50."))

(find-text "stock." *notes*)

(find-text "$18.50" *notes*)

(find-text "(the" *notes*)

(ppcre:quote-meta-chars "(the")

(defun find-text (text lines)
  (remove-if-not (lambda (line)
                   (ppcre:scan (ppcre:quote-meta-chars text) line))
                 lines))

(find-text "$18.50" *notes*)

(find-text "(the" *notes*)
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (length "\d")
1

* (length "\\d")
2

* (write-line "\\$\\d+\\.\\d{2}")
\$\d+\.\d{2}
"\\$\\d+\\.\\d{2}"

* (ppcre:scan-to-strings "\\$\\d+\\.\\d{2}" "One staff: $350.00")
"$350.00"
#()

* (ppcre:scan-to-strings "\$\d+\.\d{2}" "One staff: $350.00")
NIL

* (defun find-text (text lines)
    (remove-if-not (lambda (line) (ppcre:scan text line)) lines))
FIND-TEXT

* (defparameter *notes*
    '("Ask Scheer about the stock." "Jeff (the scout) needs a map."
      "The motor costs $18.50."))
*NOTES*

* (find-text "stock." *notes*)
("Ask Scheer about the stock.")

* (find-text "$18.50" *notes*)
NIL

* (find-text "(the" *notes*)
;; Error (SIMPLE-ERROR): Opening paren has no matching closing paren. at position 0 in string "(the"

* (ppcre:quote-meta-chars "(the")
"\\(the"
T

* (defun find-text (text lines)
    (remove-if-not (lambda (line)
                     (ppcre:scan (ppcre:quote-meta-chars text) line))
                   lines))
FIND-TEXT

* (find-text "$18.50" *notes*)
("The motor costs $18.50.")

* (find-text "(the" *notes*)
("Jeff (the scout) needs a map.")
```

`"\d"` is a string of one character, the letter `d`.  The reader took the backslash as an instruction to itself, and threw it away.  To get a backslash into the string, you have to type two.  Printing a regex with `write-line` shows you what `cl-ppcre` will see, and it's the first thing to try when one of your regexes doesn't match.

The fifth form shows what happens when you forget.  With all its backslashes gone, the regex is `$d+.d{2}`, which looks for the end of the string, and then for some `d`s after it.  That can never match anything.  Nobody warns you, because it's a perfectly good regex.  It's just not yours.

Then there's `find-text`, which is a different kind of trap.  It worked the first time, so it looks finished.  But whatever its caller types in is used as a regex.  A price with a dollar sign finds nothing, and a parenthesis signals an error.  If the caller is a stranger, on the Internet, then you've given a stranger a way to break your program.  `quote-meta-chars` puts a backslash in front of every character that has a special meaning, so that the text matches only itself.  Use it whenever you put text that you didn't write into a regex.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-04-more-syntax/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-06-registers/">Next &raquo;</a><li>
</ul>
