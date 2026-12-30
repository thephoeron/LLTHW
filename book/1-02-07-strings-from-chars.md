<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-02-00-input-output/">Printing, Strings, and Streams</a></li>
  <li class="active">Strings From Characters</li>
</ol>

## Exercise 1.2.7

# Strings From Characters

Most of the time, you'll want to work with strings instead of characters.  You can get a one-character string object directly from a character object by calling the `string` function on it.  But the `string` function takes only one argument, which must be a *string designator*---a string, a symbol, or a character---and it doesn't know how to do much in terms of type conversion beyond that.

It's also easy to get a string from a list of characters.  Remember the `coerce` function introduced in Exercise 1.2.4?  You can change the type argument from `'list` to `'string`, and then the `coerce` function knows you want to convert the list into a sequence of type string.

### In the REPL

```lisp
(string #\greek_small_letter_lamda)

(string 'lewis-and-clark)

(string 42)

(coerce '(#\( #\greek_small_letter_lamda #\)) 'string)
```

### What You Should See

```lisp
* (string #\greek_small_letter_lamda)
"λ"

* (string 'lewis-and-clark)
"LEWIS-AND-CLARK"

* (string 42)
;; Error (SIMPLE-TYPE-ERROR): 42 is not a string designator.

* (coerce '(#\( #\greek_small_letter_lamda #\)) 'string)
"(λ)"
```

`string` turns a character into a one-character string, and a symbol into a string of its name---in upper case, because that is how the Lisp reader stored the name when you typed it.  But it won't turn a number into a string: `42` isn't a string designator, so you get a type error.  You'll learn several ways to print a number into a string, starting with `format` in Exercise 1.2.12.

<ul class="pager">
  <li class="previous"><a href="/book/1-02-06-char-codes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-02-08-printing/">Next &raquo;</a><li>
</ul>
