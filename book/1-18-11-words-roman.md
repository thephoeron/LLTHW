<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Numbers in Words and Roman Numerals</li>
</ol>

## Exercise 1.18.11

# Numbers in Words and Roman Numerals

You met `~R` in Exercise 1.2.13, and its four modifier combinations in Exercise 1.18.4.  Now look at each of its jobs more closely.  With a prefix parameter, `~R` prints an integer in that radix, and takes the same parameters as `~D` after it: `~radix,mincol,padchar,commachar,comma-intervalR`.  Without any parameters, it prints the integer in English words or Roman numerals, depending on its modifiers.

### In the REPL

```lisp
(format nil "~2R | ~3R | ~16R | ~36R" 1956 1956 1956 1956)

(format nil "~2,12,'0R" 1956)

(format nil "~R" 1956)

(format nil "~:R" 1956)

(format nil "~@R" 1956)

(format nil "~:@R" 1999)
```

### What You Should See

```lisp
* (format nil "~2R | ~3R | ~16R | ~36R" 1956 1956 1956 1956)
"11110100100 | 2200110 | 7A4 | 1IC"

* (format nil "~2,12,'0R" 1956)
"011110100100"

* (format nil "~R" 1956)
"one thousand nine hundred fifty-six"

* (format nil "~:R" 1956)
"one thousand nine hundred fifty-sixth"

* (format nil "~@R" 1956)
"MCMLVI"

* (format nil "~:@R" 1999)
"MDCCCCLXXXXVIIII"
```

The first form prints the same number in four radixes, from binary to base 36, which uses all ten digits and all twenty-six letters.  `~10R` is the same as `~D`, which is why the Standard describes `~D` in terms of it.  The second form pads a binary number to twelve digits with zeros, just as `~D`'s parameters would.

The next two forms print a number in words: as a cardinal number, the way you'd count things, and as an ordinal number, the way you'd put things in order.  Words are handy for text that reads like prose, and you'll see in Exercise 1.18.15 how to capitalize them at the start of a sentence.

The last two forms print Roman numerals.  `~@R` uses the usual form, in which a smaller numeral before a larger one is subtracted from it, as in the CM and the VI of MCMLVI.  `~:@R` uses the older form, which only ever adds: 1999 is MDCCCCLXXXXVIIII, with four Cs, four Xs and four Is.

Every example in this exercise uses a modest positive number.  The Standard shows what `~R` prints for 4---four, fourth, IV and IIII---but it gives no rules for spelling out larger numbers in words, so the hyphens and spacing you see here are what implementations print in practice, not what the Standard requires.  Nor does it say how large a number it must be able to print in words or Roman numerals, and the Romans had no numeral for zero or for negative numbers.  Implementations differ at the edges, so if you need to print very large numbers in words, or numbers outside the usual range of Roman numerals, try them in your own Lisp first, and don't count on the result being the same in another one.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-10-integers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-12-floating-point/">Next &raquo;</a><li>
</ul>
