<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-08-00-variables/">Variables, Parameters, and Constants</a></li>
  <li class="active">Symbols and Variables</li>
</ol>

## Exercise 1.8.1

# Symbols and Variables

You've been writing `(defparameter *name* value)` since Chapter 1.1, and it's time to look at what that actually does.  It makes a *variable*: a place that holds a value, which your code can refer to by name.  The name is a symbol---the same kind of object you met in Exercise 1.1.5---but the symbol is not the variable.  The symbol is only the name; the variable is the association between that name and a value.  `symbol-name` gives you a symbol's name as a string, and `symbol-value` gives you the value of the global variable a symbol names.

### In the REPL

```lisp
(defparameter *suit* "Oscar")

*suit*

'*suit*

(symbolp '*suit*)

(symbol-name '*suit*)

(symbol-value '*suit*)

(symbol-value 'peewee)
```

### What You Should See

```lisp
* (defparameter *suit* "Oscar")
*SUIT*

* *suit*
"Oscar"

* '*suit*
*SUIT*

* (symbolp '*suit*)
T

* (symbol-name '*suit*)
"*SUIT*"

* (symbol-value '*suit*)
"Oscar"

* (symbol-value 'peewee)
;; Error (UNBOUND-VARIABLE): The variable PEEWEE is unbound.
```

Typing `*suit*` at the REPL evaluates it as a variable, so you get its value, `"Oscar"`.  Quoting it with `'` stops the evaluation, so you get the symbol itself, `*SUIT*`, which the printer shows in upper case.  `symbolp` confirms that it is a symbol, and `symbol-name` returns its name as a string---asterisks included, because they are part of the name.

`symbol-value` takes the symbol and looks up the value of the global variable it names, which is the same `"Oscar"` you got by evaluating `*suit*` directly.  The symbol `peewee` exists---the Lisp reader made it as soon as you typed it---but it doesn't name a variable with a value, so `symbol-value` signals an `unbound-variable` error, just as the Standard says it should.  A symbol without a value is called *unbound*, and you'll see this error a lot in this chapter.

<ul class="pager">
  <li class="previous"><a href="/book/1-08-00-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-08-02-inspecting/">Next &raquo;</a><li>
</ul>
