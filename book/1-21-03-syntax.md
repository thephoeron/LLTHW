<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Regular Expression Syntax</li>
</ol>

## Exercise 1.21.3

# Regular Expression Syntax

Here are the parts of the regex language that you'll use every day.  To try them out, it helps to see at a glance which strings match and which don't.

One thing will look odd.  In a regex, `\d` means any digit, but in a Lisp string, you have to type it as `\\d`.  Do that for now, and Exercise 1.21.5 will explain why.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(defun matching (regex &rest strings)
  (remove-if-not (lambda (string) (ppcre:scan regex string)) strings))

(matching "^[A-C]at$" "Cat" "Bat" "Rat" "cat" "Chat")

(matching "^[^0-9]$" "a" "?" "7" "ab")

(matching "^.at$" "Cat" "at" "?at" "Chat")

(matching "^\\d\\d$" "42" "4" "4a" "421")

(matching "^\\w+$" "Pete" "cat_no_1" "two words" "")

(matching "^\\w+\\s\\w+$" "Hired Girl" "HiredGirl" "Hired  Girl")

(matching "^purr*$" "pur" "purr" "purrrrrr" "pu")

(matching "^purr+$" "pur" "purr" "purrrrrr")

(matching "^robots?$" "robot" "robots" "robotss")

(matching "^\\d{4}$" "1970" "197" "19700")

(matching "^\\d{2,3}$" "7" "42" "421" "4213")

(matching "\\bcat\\b" "a cat" "cats" "bobcat" "cat, asleep")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (defun matching (regex &rest strings)
    (remove-if-not (lambda (string) (ppcre:scan regex string)) strings))
MATCHING

* (matching "^[A-C]at$" "Cat" "Bat" "Rat" "cat" "Chat")
("Cat" "Bat")

* (matching "^[^0-9]$" "a" "?" "7" "ab")
("a" "?")

* (matching "^.at$" "Cat" "at" "?at" "Chat")
("Cat" "?at")

* (matching "^\\d\\d$" "42" "4" "4a" "421")
("42")

* (matching "^\\w+$" "Pete" "cat_no_1" "two words" "")
("Pete" "cat_no_1")

* (matching "^\\w+\\s\\w+$" "Hired Girl" "HiredGirl" "Hired  Girl")
("Hired Girl")

* (matching "^purr*$" "pur" "purr" "purrrrrr" "pu")
("pur" "purr" "purrrrrr")

* (matching "^purr+$" "pur" "purr" "purrrrrr")
("purr" "purrrrrr")

* (matching "^robots?$" "robot" "robots" "robotss")
("robot" "robots")

* (matching "^\\d{4}$" "1970" "197" "19700")
("1970")

* (matching "^\\d{2,3}$" "7" "42" "421" "4213")
("42" "421")

* (matching "\\bcat\\b" "a cat" "cats" "bobcat" "cat, asleep")
("a cat" "cat, asleep")
```

Some parts of a regex match one character:

* `[A-C]` matches any character in the range, and `[^0-9]`, with a `^` at the front, any character that *isn't*.
* `.` matches any character except a newline.
* `\d` matches a digit, `\w` a letter, a digit or an underscore, and `\s` a space, a tab or a newline.  In capitals, `\D`, `\W` and `\S` match everything else.

Others say how many times the part just before them may appear:

* `*` means any number of times, including none.
* `+` means at least once.
* `?` means once or not at all.
* `{4}` means exactly four times, and `{2,3}` means two or three.

These are called *quantifiers*, and they apply to the one thing before them, and no more.  In `purr*`, that's the last `r`, and not the whole word, which is why `pur` matches.

`\b` is an anchor, like `^` and `$`.  It matches the edge of a word: a place with a word character on one side, and none on the other.  It's what you need to find the word "cat" without finding "bobcat", and it's also what `find-year` was missing in Exercise 1.21.1.  `\b\d{4}\b` won't be fooled by a part number.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-02-first-regex/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-04-more-syntax/">Next &raquo;</a><li>
</ul>
