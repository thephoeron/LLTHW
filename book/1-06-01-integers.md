<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Integers</li>
</ol>

## Exercise 1.6.1

# Integers

The simplest numbers in Lisp are *integers*: whole numbers, positive or negative, with no fractional part.  You type them just as you would write them, and like every number, an integer evaluates to itself.

### In the REPL

```lisp
5

-5

1

+5

123456789012345678901234567890

(* 99999999999 99999999999)

1,000
```

### What You Should See

```lisp
* 5
5

* -5
-5

* 1
1

* +5
5

* 123456789012345678901234567890
123456789012345678901234567890

* (* 99999999999 99999999999)
9999999999800000000001

* 1,000
1
;; Error (READER-ERROR): Comma not inside a backquote.
```

`5`, `-5`, and `1` evaluate to themselves.  A leading plus sign is allowed but not needed, so `+5` is just `5`.

The next two forms show something that sets Common Lisp apart from many languages: integers have no size limit.  The ANSI Standard says so explicitly---there is no limit on the magnitude of an integer---so a thirty-digit number is no trouble at all, and multiplying two eleven-digit numbers gives you the exact answer, not an approximation or an overflow error.  You only run out of integers when you run out of memory.

The last form is a counterexample.  You can't group digits with commas the way you might write numbers by hand.  Did you notice that Lisp printed `1` before the error?  The comma isn't part of a number, so the reader stopped at it and returned `1`; then it tried to read the comma itself, which is part of the backquote syntax you met in Exercise 1.4.20.  A comma outside a backquote is invalid, and SBCL signals a `READER-ERROR`.  When you choose `ABORT`, SBCL goes on to read the rest of the line, `000`, which is just the number `0`, so you'll see a `0` as well.  Type `1000`, with no separators at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-00-math/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-02-more-integers/">Next &raquo;</a><li>
</ul>
