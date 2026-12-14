<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">Symbol Names</li>
</ol>

## Exercise 1.13.5

# Symbol Names

Every symbol has a *name*, which is a string, and `symbol-name` returns it.  When the Lisp reader reads a symbol, it converts its name to upper case by default, which is why the symbols you type print in capitals.  You can stop the reader from changing a name by writing the symbol between vertical bars, as in `|myCamelCaseSymbol|`, and `intern` creates or finds a symbol with exactly the name you give it, case and all.

### In the REPL

```lisp
(symbol-name 'pi)

(symbol-name 'Pi)

(intern "myCamelCaseSymbol")

(symbol-name '|myCamelCaseSymbol|)

(symbol-name 'cl-user::|myCamelCaseSymbol|)

(export '|myCamelCaseSymbol|)

(symbol-name 'cl-user:|myCamelCaseSymbol|)

(eq 'mycamelcasesymbol '|myCamelCaseSymbol|)
```

### What You Should See

```lisp
* (symbol-name 'pi)
"PI"

* (symbol-name 'Pi)
"PI"

* (intern "myCamelCaseSymbol")
|myCamelCaseSymbol|
NIL

* (symbol-name '|myCamelCaseSymbol|)
"myCamelCaseSymbol"

* (symbol-name 'cl-user::|myCamelCaseSymbol|)
"myCamelCaseSymbol"

* (export '|myCamelCaseSymbol|)
T

* (symbol-name 'cl-user:|myCamelCaseSymbol|)
"myCamelCaseSymbol"

* (eq 'mycamelcasesymbol '|myCamelCaseSymbol|)
NIL
```

`pi` and `Pi` are the same symbol, with the name `"PI"`, because the reader upper-cases both.  `intern` created a symbol whose name keeps its mixed case, and the printer shows it between vertical bars so that you could read it back in exactly.  Its second value, `NIL`, says that the symbol didn't exist before.

Every symbol also belongs to a *package*, and its full name includes the package: `cl-user::|myCamelCaseSymbol|`, with two colons, refers to a symbol in the `COMMON-LISP-USER` package whether it's exported or not.  Once you `export` it, a single colon will do, as in `cl-user:|myCamelCaseSymbol|`.  When you are working in the symbol's own package, you can leave the prefix off entirely.

The last form is the counterexample.  Typing `mycamelcasesymbol` without bars gives you the symbol named `"MYCAMELCASESYMBOL"`, which is a different symbol, so `eq` returns `NIL`.  The reader's case conversion is controlled by the current *readtable*; upper case is only the default.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-04-first-class-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-06-packages/">Next &raquo;</a><li>
</ul>
