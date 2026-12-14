<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Sequence Operations</li>
</ol>

## Exercise 1.3.8

# Sequence Operations

User input is messy: people type extra spaces, inconsistent capitals, and punctuation you didn't ask for.  Common Lisp gives you plenty of tools to clean it up.  `string-trim` removes unwanted characters from both ends of a string, and `string-left-trim` and `string-right-trim` from one end.  `string-upcase` and `string-downcase` change the case of every letter.  `remove` removes every occurrence of an item from a sequence, and `remove-if` and `remove-if-not` remove the elements that do, or don't, satisfy a test function.

### In the REPL

```lisp
(string-trim " " "   hello   ")

(string-left-trim " " "   hello   ")

(string-trim " .!" "  ...hello!!  ")

(string-upcase "Hello, Waldo!")

(string-downcase "YES")

(string-upcase 'yes)

(string-upcase 42)

(remove #\- "555-0199")

(remove-if #'digit-char-p "R2D2")

(remove-if-not #'digit-char-p "Call 555-0199 now")
```

### What You Should See

```lisp
* (string-trim " " "   hello   ")
"hello"

* (string-left-trim " " "   hello   ")
"hello   "

* (string-trim " .!" "  ...hello!!  ")
"hello"

* (string-upcase "Hello, Waldo!")
"HELLO, WALDO!"

* (string-downcase "YES")
"yes"

* (string-upcase 'yes)
"YES"

* (string-upcase 42)
;; Error (SIMPLE-TYPE-ERROR): 42 is not a string designator.

* (remove #\- "555-0199")
"5550199"

* (remove-if #'digit-char-p "R2D2")
"RD"

* (remove-if-not #'digit-char-p "Call 555-0199 now")
"5550199"
```

The first argument to `string-trim` is a sequence of the characters to remove---a string works fine---so `" .!"` trims spaces, periods, and exclamation marks from both ends, and leaves the middle alone.

`string-upcase` accepts any *string designator*: a string, a symbol (which designates its name), or a character.  A number is not a string designator, so `(string-upcase 42)` signals an error.  If you need to turn a number into a string, you will see how in the next exercise.

`remove` takes out every `#\-` from the phone number.  `remove-if` with `#'digit-char-p` removes all the digits from `"R2D2"`, and `remove-if-not` does the opposite, keeping only the digits---a quick way to pull a phone number out of a sentence.  None of these functions change the original string.  When there is something to change, they return a new string; when there isn't, the Standard allows them to hand back the original string itself.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-07-more-sequences/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-09-concatenation/">Next &raquo;</a><li>
</ul>
