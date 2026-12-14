<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-format/">Format Strings</a></li>
  <li class="active">Integers</li>
</ol>

## Exercise 1.19.10

# Integers

`~D` prints an integer in decimal, and `~B`, `~O` and `~X` print it in binary, octal and hexadecimal.  All four take the same parameters: `~mincol,padchar,commachar,comma-intervalD`.  `mincol` and `padchar` pad the number on the left, as you saw in Exercise 1.19.3; the colon modifier groups the digits, with `commachar` between each group of `comma-interval` digits, which default to a comma and 3; and the at-sign modifier always prints the sign.

### In the REPL

```lisp
(format nil "~8D|~8,'0D|~@D|~@D" 1956 1956 1956 -1956)

(format nil "~:D | ~,,' ,4:B | ~,,'.,2:X" 1234567 255 48879)

(format nil "~10:D|" 1234567)

(format nil "~B ~O ~X ~X" 10 10 255 -255)

(format nil "~8,'0B" 5)

(format nil "~D | ~D | ~5D|" 3.5 "Tom" 'pat)
```

### What You Should See

```lisp
* (format nil "~8D|~8,'0D|~@D|~@D" 1956 1956 1956 -1956)
"    1956|00001956|+1956|-1956"

* (format nil "~:D | ~,,' ,4:B | ~,,'.,2:X" 1234567 255 48879)
"1,234,567 | 1111 1111 | BE.EF"

* (format nil "~10:D|" 1234567)
" 1,234,567|"

* (format nil "~B ~O ~X ~X" 10 10 255 -255)
"1010 12 FF -FF"

* (format nil "~8,'0B" 5)
"00000101"

* (format nil "~D | ~D | ~5D|" 3.5 "Tom" 'pat)
"3.5 | Tom | PAT|"
```

The first form pads to eight columns, with spaces and then with zeros, and prints the sign with the at-sign modifier; a negative number always gets its minus sign, with or without it.

The second form groups digits three ways: the usual commas every three digits; a space every four binary digits; and a period every two hexadecimal digits, which is how you'd show the bytes of a number.  Notice that the parameters you don't need still need their commas, so that `commachar` and `comma-interval` end up in the third and fourth places.  The third form shows that the minimum width counts the commas too.

`~B`, `~O` and `~X` print in their radixes with no prefix like `#x`, with letters for the hexadecimal digits from ten to fifteen; a negative number gets a minus sign, just as with `~D`.  `~8,'0B` is the usual way to print a byte as eight binary digits, leading zeros and all.

The last form shows what happens when the argument isn't an integer.  `~D` then prints it as if with `~A`, in decimal, so `3.5`, the string `"Tom"` and the symbol `PAT` come out the same way `~A` would print them, padding included.  That's handy when a value might be either a number or something like `nil`, but don't use `~D` on purpose for something that isn't an integer; use `~A`, and say what you mean.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-09-unprintable-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-11-words-roman/">Next &raquo;</a><li>
</ul>
