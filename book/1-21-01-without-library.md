<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Patterns without a Library</li>
</ol>

## Exercise 1.21.1

# Patterns without a Library

Your programs will have to read text that was written for people: a log, a letter, a line that somebody typed in a hurry.  What you want is in there somewhere, and you know what it looks like, but you don't know exactly where it is.  The Standard gives you a few tools for this, and you've used most of them already.  See how far they take you.

### In the REPL

```lisp
(search "1970" "Mota Staff, patented in 1970.")

(position-if #'digit-char-p "Mota Staff, patented in 1970.")

(defun find-year (text)
  (loop for start from 0 to (- (length text) 4)
        for candidate = (subseq text start (+ start 4))
        when (every #'digit-char-p candidate)
          return candidate))

(find-year "Mota Staff, patented in 1970.")

(find-year "Ardmore hid from 1970 to 2000.")

(find-year "Nobody remembers when.")

(find-year "Part number 48812 is out of stock.")
```

### What You Should See

```lisp
* (search "1970" "Mota Staff, patented in 1970.")
24

* (position-if #'digit-char-p "Mota Staff, patented in 1970.")
24

* (defun find-year (text)
    (loop for start from 0 to (- (length text) 4)
          for candidate = (subseq text start (+ start 4))
          when (every #'digit-char-p candidate)
            return candidate))
FIND-YEAR

* (find-year "Mota Staff, patented in 1970.")
"1970"

* (find-year "Ardmore hid from 1970 to 2000.")
"1970"

* (find-year "Nobody remembers when.")
NIL

* (find-year "Part number 48812 is out of stock.")
"4881"
```

`search` finds one piece of text inside another, as long as you know every character of it.  `position-if` finds the first character that passes a test.  Neither of them can look for "a year", so you have to write a function that does.

`find-year` tries every place where a year could start, and checks whether the next four characters are all digits.  It does the job, until it meets a part number.  `4881` isn't a year.  It's the first four digits of something longer.  You could fix that by looking at the character on each side, and then remember that there isn't one at the beginning or the end of the text.  After that, you'll want dates, with a month and a day, and by then the function will be a page long, and you'll hate the sight of it.

The trouble is that `find-year` is a list of instructions for *finding* a year, when all you wanted to say was what a year *looks like*.  A description like that is called a *pattern*: "four digits in a row, with no digit before or after them".  If you could write the pattern down, you could leave the finding to somebody else's code.  In the rest of this chapter, you'll learn three ways to do that.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-00-regex/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-02-first-regex/">Next &raquo;</a><li>
</ul>
