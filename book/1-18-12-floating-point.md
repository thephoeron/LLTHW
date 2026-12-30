<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Floating-Point Numbers</li>
</ol>

## Exercise 1.18.12

# Floating-Point Numbers

Three directives print floating-point numbers: `~F` in fixed-format notation, `~E` in exponential notation, and `~G`, which chooses between them.  They take many parameters, but the two you'll use most are the first two: `w`, the width of the whole field, and `d`, the number of digits after the decimal point.

### In the REPL

```lisp
(format nil "~8,2F|" 3.14159)

(format nil "~,2F|~,4F|" 2.5 2.5)

(format nil "~,2@F|~,2F|" 3.14159 -3.14159)

(format nil "~8,2,,,'0F|" 3.14159)

(format nil "~8,2,,'*F|" 123456.7)

(format nil "~,2,2F|" 3.14159)
```

### What You Should See

```lisp
* (format nil "~8,2F|" 3.14159)
"    3.14|"

* (format nil "~,2F|~,4F|" 2.5 2.5)
"2.50|2.5000|"

* (format nil "~,2@F|~,2F|" 3.14159 -3.14159)
"+3.14|-3.14|"

* (format nil "~8,2,,,'0F|" 3.14159)
"00003.14|"

* (format nil "~8,2,,'*F|" 123456.7)
"********|"

* (format nil "~,2,2F|" 3.14159)
"314.16|"
```

`~w,d,k,overflowchar,padcharF` rounds the number to `d` digits after the decimal point and pads it on the left to `w` columns.  Leave out `w`, as in the second form, and the field is just as wide as it needs to be; trailing zeros are added to make up `d` digits.  As with `~D`, the at-sign modifier prints a plus sign for a number that isn't negative.  `padchar` changes the padding, and `overflowchar` says what to do when the number won't fit: print `w` copies of it, as in the fifth form, rather than a field wider than you asked for.  The scale factor `k` multiplies the number by a power of ten before printing it, so `3.14159` with a `k` of 2 prints as `314.16`.

### In the REPL

```lisp
(format nil "~,3,2,,,,'EE|" 31415.9)

(format nil "~12,3,2,,,,'EE|" 31415.9)

(format nil "~,3,2,2,,,'EE|" 31415.9)

(format nil "~,2,,,,,'EG|~,3,,,,,'EG|" 3.5 31415.9)
```

### What You Should See

```lisp
* (format nil "~,3,2,,,,'EE|" 31415.9)
"3.142E+04|"

* (format nil "~12,3,2,,,,'EE|" 31415.9)
"   3.142E+04|"

* (format nil "~,3,2,2,,,'EE|" 31415.9)
"31.42E+03|"

* (format nil "~,2,,,,,'EG|~,3,,,,,'EG|" 3.5 31415.9)
"3.5    |3.142E+4|"
```

`~w,d,e,k,overflowchar,padchar,exponentcharE` adds `e`, the number of digits in the exponent, and `exponentchar`, the letter that marks it.  This exercise always gives `exponentchar` as `'E`, because if you leave it out, the Standard says the letter is the one `prin1` would use for that kind of float, which depends on `*read-default-float-format*` and on your implementation.  Here the scale factor is 1 unless you say otherwise, so one digit comes before the decimal point; a `k` of 2 puts two digits there.

`~G` uses the size of the number to choose.  For 3.5, it prints with `~F`, then adds spaces where an exponent would have gone, so a column of numbers still lines up.  For 31415.9, it uses `~E`, because the number has more digits before the decimal point than the `d` of 3 you asked for.

Every number in this exercise was chosen so that rounding it isn't a close call.  When a number is exactly halfway between two results---like 6.375 printed with two digits after the decimal point---the Standard lets an implementation round either way, so the output can differ between Lisps.  And if you leave out both `w` and `d`, these directives print the number much as `prin1` would, which is also free to differ in its details from one implementation to another.  Give the parameters, and avoid ties, and the output is the same everywhere.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-11-words-roman/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-13-money/">Next &raquo;</a><li>
</ul>
