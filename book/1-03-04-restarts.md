<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Restarts</li>
</ol>

## Exercise 1.3.4

# Restarts

`ABORT` is almost always there when you need it---the Standard encourages every implementation to provide it around any code you run---but it throws away whatever you were in the middle of.  Many errors offer you better options.  A restart is a way to *recover* from an error and let the computation carry on, as if the problem had never happened.

When the debugger asks you for a value, it reads and evaluates what you type, so you can type any Lisp form.

### In the REPL

```lisp
(+ *waldoes* 1)
> use-value
> 10

*waldoes*
> abort

(+ *waldoes* 1)
> store-value
> 5

*waldoes*

(defparameter *answer* "forty-two")

(check-type *answer* integer)
> store-value
> 42

*answer*
```

### What You Should See

```lisp
* (+ *waldoes* 1)

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *WALDOES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *WALDOES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *WALDOES* #<NULL-LEXENV>)
0] use-value

Enter a form to be evaluated: 10
11

* *waldoes*

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *WALDOES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *WALDOES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *WALDOES* #<NULL-LEXENV>)
0] abort

* (+ *waldoes* 1)

debugger invoked on a UNBOUND-VARIABLE @B80077E5C4 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The variable *WALDOES* is unbound.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [CONTINUE   ] Retry using *WALDOES*.
  1: [USE-VALUE  ] Use specified value.
  2: [STORE-VALUE] Set specified value and use it.
  3: [ABORT      ] Exit debugger, returning to top level.

(SB-INT:SIMPLE-EVAL-IN-LEXENV *WALDOES* #<NULL-LEXENV>)
0] store-value

Enter a form to be evaluated: 5
6

* *waldoes*
5

* (defparameter *answer* "forty-two")
*ANSWER*

* (check-type *answer* integer)

debugger invoked on a SIMPLE-TYPE-ERROR @B800CDDEF7 in thread
#<THREAD tid=335 "main thread" RUNNING {1200038003}>:
  The value of *ANSWER* is "forty-two", which is not of type INTEGER.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [STORE-VALUE] Supply a new value for *ANSWER*.
  1: [ABORT      ] Exit debugger, returning to top level.

("top level form") [toplevel]
   source: (SB-KERNEL:CHECK-TYPE-ERROR-TRAP '*ANSWER* #:G337 'INTEGER)
0] store-value

Enter a form to be evaluated: 42
NIL

* *answer*
42
```

Asking for the value of `*waldoes*`, which has never been defined, signals an `UNBOUND-VARIABLE` error, and this time SBCL's debugger offers four restarts; other Lisps may offer different ones.  `USE-VALUE` asks you for a value to use *just this once*: you typed `10`, and `(+ *waldoes* 1)` carried on and returned `11`.  But `*waldoes*` is still unbound, as the next form shows---`USE-VALUE` didn't store anything.

`STORE-VALUE` is different: it uses the value you give it *and* stores it in the variable.  After choosing it and typing `5`, the addition returned `6`, and from then on `*waldoes*` is `5`.

The last part of the exercise shows that you can offer restarts in your own code.  `check-type` checks that a variable holds a value of the type you expect, and if it doesn't, it signals an error with a `STORE-VALUE` restart, so whoever is at the keyboard can supply a correct value and carry on.  Did you notice that, apart from the one `ABORT` after checking `*waldoes*`, every error in this exercise was fixed in place, and the program kept going?  This is what makes the debugger your friend: an error in Lisp is a question, not a crash.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-03-debugger/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-05-warnings-errors/">Next &raquo;</a><li>
</ul>
