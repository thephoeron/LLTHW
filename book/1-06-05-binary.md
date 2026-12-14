<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Binary Integer Notation</li>
</ol>

## Exercise 1.6.5

# Binary Integer Notation

`#b` reads a *binary*, or base-2, number, made of `0`s and `1`s, and the `~b` directive prints an integer in binary.  Binary notation is handy whenever you care about individual bits, as you will in later chapters.

### In the REPL

```lisp
#b1

#b1011

#b101010101

(format nil "~b" 11)

(format nil "~b" 341)

(type-of #b1)

(type-of #b101)

(+ #b10101 #b101)

#b102
```

### What You Should See

```lisp
* #b1
1

* #b1011
11

* #b101010101
341

* (format nil "~b" 11)
"1011"

* (format nil "~b" 341)
"101010101"

* (type-of #b1)
BIT

* (type-of #b101)
(INTEGER 0 4611686018427387903)

* (+ #b10101 #b101)
26

* #b102
;; Error (READER-ERROR): #b (base 2.) value is not a rational: |102|.
```

`#b1011` is eight plus two plus one, or `11`, and `~b` turns `11` back into `"1011"`.  Did you notice that `(type-of #b1)` returned `BIT`, just like `(type-of 1)` in Exercise 1.6.2?  That's because `#b1` *is* `1`; it was only typed differently.

The counterexample is `#b102`: binary numbers can only contain the digits `0` and `1`, so SBCL signals a `READER-ERROR`; again, the Standard leaves the consequences undefined.

There is also a general form of this syntax, `#nR`, which reads a number in any base *n* from 2 to 36; `#x`, `#o`, and `#b` are shorthand for `#16R`, `#8R`, and `#2R`.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-04-octal/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-06-ratios/">Next &raquo;</a><li>
</ul>
