<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Prefix Parameters</li>
</ol>

## Exercise 1.18.3

# Prefix Parameters

Many directives take *prefix parameters*: values written between the tilde and the directive character, separated by commas, that customize what the directive does.  A parameter is either a decimal number, with an optional sign, or a single quote followed by a character.  You can leave a parameter out to keep its default, but you still need its comma if a later parameter follows it.

Two special parameters take their values from somewhere else.  `V`, written in either case, takes its value from the next argument; if that argument is `nil`, it's as if you'd left the parameter out.  And `#` stands for the number of arguments that haven't been used yet.

### In the REPL

```lisp
(format nil "~5D|" 42)

(format nil "~5,'0D|" 42)

(format nil "~10,,,'.A|" "Dak")

(format nil "~VD|" 8 42)

(format nil "~VD|" nil 42)

(format nil "~V,,,'*A|" 6 "Rog")

(format nil "~#[no doubles~;one double~;two doubles~]" "Dak" "Rog")
```

### What You Should See

```lisp
* (format nil "~5D|" 42)
"   42|"

* (format nil "~5,'0D|" 42)
"00042|"

* (format nil "~10,,,'.A|" "Dak")
"Dak.......|"

* (format nil "~VD|" 8 42)
"      42|"

* (format nil "~VD|" nil 42)
"42|"

* (format nil "~V,,,'*A|" 6 "Rog")
"Rog***|"

* (format nil "~#[no doubles~;one double~;two doubles~]" "Dak" "Rog")
"two doubles"
```

The first two forms print an integer with `~D`, whose first parameter is the minimum number of columns to fill, and whose second is the character to pad with: a space by default, or `'0` for leading zeros.  The third pads a string with `~A` to ten columns with dots; `~A` has four parameters, and the dots go in the fourth, so the two parameters between them are left out, leaving just their commas.

The `V` forms take their parameters at run time.  In the fourth form, `V` takes 8 from the arguments, and `~D` then takes 42.  In the fifth, the argument for `V` is `nil`, so `~D` uses its default width and pads nothing at all.  In the sixth, `V` supplies the width, and a quoted character in the fourth place supplies the padding.  `V` is how you choose a width with a variable, rather than building a new control string each time.

The last form uses `#`.  You'll meet `~[` properly in Exercise 1.18.19; for now, all you need to know is that it chooses one of the clauses between `~[` and `~]`, counting from zero, by the number it's given.  With two arguments left to use, `#` is 2, so `format` chooses the third clause.  Try it with one argument, and with none.

The Standard leaves the consequences undefined if you give a directive more parameters than it accepts, so check a directive's parameters before you add one.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-02-destinations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-04-modifiers/">Next &raquo;</a><li>
</ul>
