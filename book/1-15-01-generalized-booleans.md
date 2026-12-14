<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">Generalized Booleans: T, NIL, and Everything Else</li>
</ol>

## Exercise 1.15.1

# Generalized Booleans: T, NIL, and Everything Else

You've been using `if` since Chapter 1.1, and Exercise 1.15.11 takes a close look at it.  For now, all you need is its shape: `(if test then else)` evaluates *test*, then evaluates *then* when the test is true and *else* when it is false.  That makes it the perfect tool for asking Lisp what it thinks is true.

The examples in this chapter borrow their names from *Assignment in Eternity*: Joe Greene, the agent code-named Gilead; Gail; their chief, Kettle Belly Baldwin; Speedtalk, the language of the New Men; and Jerry, who has a story of his own.

### In the REPL

```lisp
(if nil :true :false)

(if '() :true :false)

(eq nil '())

(if t :true :false)

(if 0 :true :false)

(if "" :true :false)

(if 'gilead :true :false)

(member 'gail '(gilead baldwin gail))

(member 'jerry '(gilead baldwin gail))

(if (member 'gail '(gilead baldwin gail)) :found :missing)

(defvar *speedtalk*)

(if *speedtalk* :true :false)
```

### What You Should See

```lisp
* (if nil :true :false)
:FALSE

* (if '() :true :false)
:FALSE

* (eq nil '())
T

* (if t :true :false)
:TRUE

* (if 0 :true :false)
:TRUE

* (if "" :true :false)
:TRUE

* (if 'gilead :true :false)
:TRUE

* (member 'gail '(gilead baldwin gail))
(GAIL)

* (member 'jerry '(gilead baldwin gail))
NIL

* (if (member 'gail '(gilead baldwin gail)) :found :missing)
:FOUND

* (defvar *speedtalk*)
*SPEEDTALK*

* (if *speedtalk* :true :false)
;; Error (UNBOUND-VARIABLE): The variable *SPEEDTALK* is unbound.
```

`nil` and `()` are the same object, and it is the only false value in Common Lisp.  Everything else is true: not just `t`, but also `0`, the empty string, and any symbol you care to name.  If you've programmed in C, Python or JavaScript, where zero is false, this is worth remembering.  In Lisp, zero is a perfectly good number, and only `nil` means "no".

Because any object can stand for true, a function that answers a question can return something more useful than `t`.  `member` is a good example.  When it finds what you're looking for, it returns the rest of the list starting at the match---`(GAIL)` here---which is true, and which you can also use.  When it doesn't, it returns `nil`.  The Standard calls a value used like this a *generalized boolean*, and you'll meet many functions that return one.

The last two forms are a trap.  `defvar` with no initial value creates a special variable but leaves it *unbound*, as you saw in Exercise 1.8.5: it has no value at all, not even `nil`.  Asking whether it's true doesn't return false; it signals an `unbound-variable` error, because there is nothing to test.  If you need to know whether a variable has a value, `boundp` will tell you without the error.  Type `abort`, or choose the abort restart, to get back to the REPL, as you learned in Exercise 1.3.3.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-00-conditionals/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-02-predicates/">Next &raquo;</a><li>
</ul>
