<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Case Conversion</li>
</ol>

## Exercise 1.18.15

# Case Conversion

`~(` and `~)` surround part of a control string, and change the case of the text it produces.  The modifiers on `~(` choose how.

### In the REPL

```lisp
(format nil "~(~A~)" "DAK AND ROG")

(format nil "~:(~A~)" "dak and rog")

(format nil "~@(~A~)" "dAK AND ROG")

(format nil "~:@(~A~)" "dak and rog")

(format nil "~(~A~) and ~:(~A~)" 'penny 'capek)

(format nil "~@(~R~) and ~(~@R~)" 14 14)

(format nil "~@(how is ~:(DAK BROADBENT~)?~)")
```

### What You Should See

```lisp
* (format nil "~(~A~)" "DAK AND ROG")
"dak and rog"

* (format nil "~:(~A~)" "dak and rog")
"Dak And Rog"

* (format nil "~@(~A~)" "dAK AND ROG")
"Dak and rog"

* (format nil "~:@(~A~)" "dak and rog")
"DAK AND ROG"

* (format nil "~(~A~) and ~:(~A~)" 'penny 'capek)
"penny and Capek"

* (format nil "~@(~R~) and ~(~@R~)" 14 14)
"Fourteen and xiv"

* (format nil "~@(how is ~:(DAK BROADBENT~)?~)")
"How is dak broadbent?"
```

With no modifiers, `~(` converts every upper-case letter to lower case.  The colon capitalizes every word, as `string-capitalize` would; the at-sign capitalizes just the first word and makes the rest lower case, which is what you want at the start of a sentence; and both together convert every lower-case letter to upper case.

Case conversion works on the output of everything inside it, not just on literal text.  That's what makes it useful with symbols, which `~A` prints in upper case, as in the fifth form; and with `~R`, whose words come out in lower case and whose Roman numerals come out in upper case.  The sixth form, which follows an example in the Standard, starts a sentence with a number in words, and prints a Roman numeral in lower case, as you might for the pages at the front of a book.

Case conversions can be nested, and when they are, the outer one wins.  In the last form, the inner `~:(` would capitalize each word of `DAK BROADBENT`, but the outer `~@(` capitalizes only the first word of everything inside it, so the name comes out in lower case.  The Standard uses the same example, and says plainly that this is the result: if you want the name capitalized inside a sentence, capitalize it yourself, outside of `format`, and print it without case conversion.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-14-plurals/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-16-tabulation/">Next &raquo;</a><li>
</ul>
