<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Numbers</li>
</ol>

## Exercise 1.3.12

# Numbers

Everything a user types arrives as text, so when you ask for a number, you have to turn that text into one.  `parse-integer` reads an integer from a string, ignoring whitespace at either end.  It accepts a `:radix` for numbers in other bases, and `:junk-allowed` to make it more forgiving.

For other kinds of numbers, like floats, you can use the reader---as long as you remember Exercise 1.3.2, and bind `*read-eval*` to `nil` first.

### In the REPL

```lisp
(parse-integer "42")

(parse-integer "  -17  ")

(parse-integer "ff" :radix 16)

(parse-integer "101010" :radix 2)

(parse-integer "42 waldoes")

(parse-integer "42 waldoes" :junk-allowed t)

(parse-integer "waldoes" :junk-allowed t)

(parse-integer "3.14")

(let ((*read-eval* nil))
  (read-from-string "3.14"))

(let ((*read-eval* nil))
  (numberp (read-from-string "hello")))
```

### What You Should See

```lisp
* (parse-integer "42")
42
2

* (parse-integer "  -17  ")
-17
7

* (parse-integer "ff" :radix 16)
255
2

* (parse-integer "101010" :radix 2)
42
6

* (parse-integer "42 waldoes")
;; Error (SB-INT:SIMPLE-PARSE-ERROR): junk in string "42 waldoes"

* (parse-integer "42 waldoes" :junk-allowed t)
42
2

* (parse-integer "waldoes" :junk-allowed t)
NIL
0

* (parse-integer "3.14")
;; Error (SB-INT:SIMPLE-PARSE-ERROR): junk in string "3.14"

* (let ((*read-eval* nil))
    (read-from-string "3.14"))
3.14
4

* (let ((*read-eval* nil))
    (numberp (read-from-string "hello")))
NIL
```

`parse-integer` happily reads `"42"`, and `"  -17  "` with its spaces and minus sign, returning the number and the position where it stopped.  With `:radix 16`, `"ff"` is `255`, and with `:radix 2`, `"101010"` is `42`.

But by default, `parse-integer` is strict: the whole string, apart from whitespace, must be an integer.  `"42 waldoes"` signals a `PARSE-ERROR`---SBCL names its own subclass of it in the error line.  With `:junk-allowed t`, it reads as much as it can instead and stops at the first character that doesn't belong; and if there's no number at all, it returns `NIL` rather than signalling an error.  `"3.14"` isn't an integer, so `parse-integer` rejects it too.

To read a float, use `read-from-string` with `*read-eval*` bound to `nil`.  But the reader will read *any* object, so always check that you got a number: reading `"hello"` gives you a symbol, and `numberp` tells you it isn't a number.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-11-replacing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-13-streams/">Next &raquo;</a><li>
</ul>
