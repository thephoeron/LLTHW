<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-format/">Format Strings</a></li>
  <li class="active">Plurals</li>
</ol>

## Exercise 1.18.14

# Plurals

English adds an *s* to most nouns when there's more than one, and `~P` does the same: it prints a lower-case `s` unless its argument is the integer 1.  On its own, `~P` consumes its own argument, which isn't much use, because you usually want to print the number too.  So the colon modifier backs up one argument first, as if with `~:*` from Exercise 1.18.18, and tests the argument the previous directive just printed.

### In the REPL

```lisp
(format nil "~D double~:P, ~D double~:P, ~D double~:P" 0 1 2)

(format nil "~D ship~:P" 1.0)

(format nil "~D bab~:@P and ~D bab~:@P" 1 3)

(format nil "~D tr~:@P, ~D win~:P" 7 1)

(format nil "~@(~R~) double~:P" 2)
```

### What You Should See

```lisp
* (format nil "~D double~:P, ~D double~:P, ~D double~:P" 0 1 2)
"0 doubles, 1 double, 2 doubles"

* (format nil "~D ship~:P" 1.0)
"1.0 ships"

* (format nil "~D bab~:@P and ~D bab~:@P" 1 3)
"1 baby and 3 babies"

* (format nil "~D tr~:@P, ~D win~:P" 7 1)
"7 tries, 1 win"

* (format nil "~@(~R~) double~:P" 2)
"Two doubles"
```

The first form prints the same word three times: with 0, with 1 and with 2.  Only 1 is singular; zero gets an *s*, as it does in English.

The second form shows exactly what "the integer 1" means.  The Standard tests the argument with `eql`, so the float `1.0` isn't the integer 1, and `~P` prints an *s* after it.  If your counts might be floats, convert them to integers before you print them, or you'll get "1.0 ships".

The at-sign modifier handles the other common English plural, *y* and *ies*: it prints `y` for 1 and `ies` for anything else.  With the colon too, it backs up first, so `~:@P` goes right after the number, just like `~:P`.  The fourth form, adapted from the Standard's own example, uses both kinds of plural in one control string.

The last form brings together three directives from this chapter: `~R` prints the number in words, `~@(` and `~)` capitalize the first word, as you'll see in the next exercise, and `~:P` looks back at the number to decide whether to add an *s*.

`~P` only knows those two plurals.  English nouns like *child* and *children*, or *goose* and *geese*, need a conditional instead, which you'll learn in Exercise 1.18.19.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-13-money/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-15-case-conversion/">Next &raquo;</a><li>
</ul>
