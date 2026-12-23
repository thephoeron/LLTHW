<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">Comparing Characters and Strings</li>
</ol>

## Exercise 1.13.9

# Comparing Characters and Strings

Characters and strings have their own comparison predicates, and they come in pairs: one that respects case, and one that ignores it.  For characters, `char=`, `char<` and friends respect case, while `char-equal`, `char-lessp` and friends ignore it.  For strings, it's `string=` and `string<`, and `string-equal` and `string-lessp`.  The string predicates also take keyword arguments to compare just part of each string.

### In the REPL

```lisp
(char= #\G #\G)

(char= #\G #\g)

(char-equal #\G #\g)

(char< #\a #\b #\c)

(char< #\a #\B)

(char-lessp #\a #\B)

(string= "Gail" "Gail")

(string= "Gail" "gail")

(string-equal "Gail" "gail")

(string= "Gilead" "Gail" :end1 1 :end2 1)

(string< "Gail" "Gilead")

(string< "Gilead" "Gail")

(string/= "Gail" "Gall")

(string= 'gail "GAIL")

(string= 'gail "Gail")
```

### What You Should See

```lisp
* (char= #\G #\G)
T

* (char= #\G #\g)
NIL

* (char-equal #\G #\g)
T

* (char< #\a #\b #\c)
T

* (char< #\a #\B)
NIL

* (char-lessp #\a #\B)
T

* (string= "Gail" "Gail")
T

* (string= "Gail" "gail")
NIL

* (string-equal "Gail" "gail")
T

* (string= "Gilead" "Gail" :end1 1 :end2 1)
T

* (string< "Gail" "Gilead")
1

* (string< "Gilead" "Gail")
NIL

* (string/= "Gail" "Gall")
2

* (string= 'gail "GAIL")
T

* (string= 'gail "Gail")
NIL
```

`char=` and `string=` care about case; `char-equal` and `string-equal` don't.  That's the same pairing you saw between `equal` and `equalp`, but these predicates tell the reader exactly what type they expect, and they signal an error if they get something else.  The text adventure you'll write in Chapter 1.15 uses `string-equal` to match the player's commands, so that `LOOK` and `look` work the same way.

`:end1` and `:end2` say where to stop in each string, so `(string= "Gilead" "Gail" :end1 1 :end2 1)` compares only the first letters.  There are `:start1` and `:start2` keywords too.

The ordering predicates sort characters by their codes, which you met in Exercise 1.2.6.  In SBCL, as in any implementation that uses Unicode, all of `A` to `Z` come before all of `a` to `z`, so `#\a` isn't `char<` `#\B`; the Standard leaves the order of upper and lower case to the implementation.  Beyond those letters, case tells you nothing about the order: an accented capital, like `É`, has a higher code than `a`.  `char-lessp` ignores case, so it puts `a` before `B` the way a dictionary does.

The string ordering predicates return a generalized boolean.  When the answer is true, they return the *mismatch index*: the position of the first character where the strings differ.  `"Gail"` and `"Gilead"` first differ at position 1, and `"Gail"` and `"Gall"` at position 2.

Finally, the string predicates accept *string designators*: a symbol stands for its name.  `gail` is read as the symbol `GAIL`, whose name is `"GAIL"`, so it's `string=` to `"GAIL"` but not to `"Gail"`.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-08-comparing-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-10-and-or-not/">Next &raquo;</a><li>
</ul>
