<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Hexadecimal Integer Notation</li>
</ol>

## Exercise 1.6.3

# Hexadecimal Integer Notation

You don't have to type integers in decimal.  The reader macro `#x` reads the digits that follow it as a *hexadecimal*, or base-16, number, using the letters `A` to `F` for the digits ten to fifteen.  Going the other way, the `~x` directive tells `format` to print an integer in hexadecimal.

### In the REPL

```lisp
#xFF

#x00

#x0123456789ABCDEF

(format nil "~x" 255)

(type-of #xFF)

(+ #xDEADBEEF #xFF)

#xff

#xFG
```

### What You Should See

```lisp
* #xFF
255

* #x00
0

* #x0123456789ABCDEF
81985529216486895

* (format nil "~x" 255)
"FF"

* (type-of #xFF)
(INTEGER 0 4611686018427387903)

* (+ #xDEADBEEF #xFF)
3735928814

* #xff
255

* #xFG
;; Error (READER-ERROR): #x (base 16.) value is not a rational: FG.
```

`#xFF` reads as `255`, and `#x0123456789ABCDEF` as a much larger number, using every hexadecimal digit in turn.  But notice what the REPL prints: decimal numbers, every time.  `#x` is only a way of *typing* an integer---once it has been read, `#xFF` is the same object as `255`, which is why `type-of` describes it as an ordinary integer and why adding two hexadecimal numbers gives you an ordinary decimal result.  When you want to *see* a number in hexadecimal, ask `format` for it with `~x`.

The hexadecimal digits can be upper or lower case, so `#xff` is also `255`.  The last form is a counterexample: `G` isn't a hexadecimal digit, so the reader can't make a number out of `#xFG`.  SBCL signals a `READER-ERROR`, but the Standard leaves the consequences undefined, so never rely on that error to catch bad input.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-02-more-integers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-04-octal/">Next &raquo;</a><li>
</ul>
