<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Expressions, Parentheses, and Return Values</li>
</ol>

## Exercise 1.1.3

# Expressions, Parentheses, and Return Values

In the pedantic spirit of programming, it is worth reminding you that *everything* you type at the REPL or in your Lisp source code files will be *read as* or *expanded into* an S-Expression and evaluated if possible.  Quoting is one way you can disable evaluation for a nested S-Expression, but some S-Expressions are never evaluated.  If your Lisp implementation can't read or evaluate what you've entered, it will signal an error, and you will normally be dropped into the debugger.

### In the REPL

```lisp
(+ 1 1)

{+ 1 1}
```

### What You Should See

```lisp
* (+ 1 1)
2

* {+ 1 1}
;; Error (UNBOUND-VARIABLE): The variable {+ is unbound.
```

The first form is a valid S-Expression, and returns `2` as expected.  The second one isn't what it looks like: braces aren't part of standard Lisp syntax---they are ordinary constituent characters, reserved for programmers to give meaning to if they wish---so the Lisp reader reads `{+` as a symbol, and evaluating a symbol that has no value is an error.

When a form signals an error, SBCL enters its *debugger*.  It prints a description of the error, then a numbered list of *restarts*, which are the ways you can recover, and changes the prompt to `0]`.  For now, all you need is the way back: type `abort` and press <kbd>Enter</kbd>, or type the number shown next to `ABORT`, and you'll be back at the normal prompt.  Every Common Lisp implementation has a debugger, but what it prints, and how you leave it, varies from one to the next.  Rather than paste the whole debugger session, this book shows an error as a single comment line, like the one above: the standard type of condition that was signalled, and SBCL's message.  Your Lisp may report a more specific type of its own.  You'll learn to read the full debugger output in Chapter 1.3.

Common Lisp only has S-Expressions; imperative programming languages, for example, differentiate between *statements* and *expressions*, by ruling that statements cause changes to the environment and return nothing, while expressions are used for their return values.  In the tradition of the Lisp family of programming languages, the syntax is minimalist by design---so in Lisp, even a destructive, in-place operation is represented as an S-Expression that returns a value.  Many destructive operations are named with a prepended "N", such as `nconc` and `nreverse`, to make it obvious that they have side-effects.

### In the REPL

```lisp
(defvar *test-list-a* (list 1 2 3))

(defvar *test-list-b* (list 'd 'e 'f))

(append *test-list-a* *test-list-b*)

*test-list-a*

*test-list-b*

(nconc *test-list-a* *test-list-b*)

*test-list-a*
```

### What You Should See

```lisp
* (defvar *test-list-a* (list 1 2 3))
*TEST-LIST-A*

* (defvar *test-list-b* (list 'd 'e 'f))
*TEST-LIST-B*

* (append *test-list-a* *test-list-b*)
(1 2 3 D E F)

* *test-list-a*
(1 2 3)

* *test-list-b*
(D E F)

* (nconc *test-list-a* *test-list-b*)
(1 2 3 D E F)

* *test-list-a*
(1 2 3 D E F)
```

First you define two variables, each holding a fresh list.  `append` returns a *new* list built from its arguments, and when you look at the two variables afterwards, you can see that the original lists haven't changed.  `nconc` returns the same-looking list, but it gets there by a destructive, in-place concatenation: the variable `*test-list-a*` still names the same list, but that list's last cons-cell now points to the list in `*test-list-b*` instead of terminating at `NIL`.

Expressions, in an abstract sense, are *expected to* return a value; S-Expressions in Common Lisp almost always do, as well, but there are some exceptions.  A function call, for example, is expected to return the value of the last form in its body as the value of the entire function.

### In the REPL

```lisp
((lambda (x) (+ x x)) 2)

((lambda (x) (+ x x) (* x x)) 10)

((lambda (x)
   (let ((sum (+ x x))
         (product (* x x)))
     (values sum product)))
 10)

(values)
```

### What You Should See

```lisp
* ((lambda (x) (+ x x)) 2)
4

* ((lambda (x) (+ x x) (* x x)) 10)
100

* ((lambda (x)
     (let ((sum (+ x x))
           (product (* x x)))
       (values sum product)))
   10)
20
100

* (values)

```

The first form is a call to an anonymous function, whose body has only one form, `(+ x x)`; so the call returns `(+ 2 2)`, which is `4`.  In the second function, the value of `(+ x x)` is not used, so it is essentially lost; the function body moves on to the next form, `(* x x)`, which is the last form of the body, so the call only returns `(* 10 10)`, which is `100`.  In the third, the function captures the values of both `(+ x x)` and `(* x x)` as the lexical variables `sum` and `product`, and uses `values` to return *multiple values* from one form instead of just one---the REPL prints each on its own line.  But calling `values` with no arguments gives you an expression with no return value at all, and SBCL prints nothing; SLIME, which you'll meet in Extra Credit Exercise 1.1.10, shows `; No value` instead.

As was introduced in Exercise 1.1.1, an S-Expression can either be an *atom* or a *cons*.  Conses are written as lists to the Lisp reader, and printed as lists by the Lisp printer---but the empty list is treated as an atom because it requires no consing.

A subset of atoms are called *self-evaluating objects*.  Since expressions are expected to return a value, these particular objects simply return themselves: strings, characters, numbers, and bit-vectors among them.  Quoting has a similar effect on any expression: `(quote x)` returns `x` itself, unevaluated.

### In the REPL

```lisp
"a string"

#\a

42

#x2A

#*1001

(eql 42 #x2A)
```

### What You Should See

```lisp
* "a string"
"a string"

* #\a
#\a

* 42
42

* #x2A
42

* #*1001
#*1001

* (eql 42 #x2A)
T
```

`#x2A` looks like it returns something different, but it doesn't---the decimal representation `42` and the hexadecimal representation `#x2A` are two ways of writing the same integer, and the printer always prints integers in decimal unless you tell it otherwise.  `(eql 42 #x2A)` proves it by returning `T`.  Use `eql` rather than `eq` to compare numbers: the ANSI Standard doesn't guarantee that two numbers of the same value are `eq`.

Lists are ordered collections of S-Expressions surrounded in a pair of parentheses, with the items separated by whitespace---the *amount* of whitespace does not matter to the Lisp reader, but there are fairly strict style conventions on how to format your code, which are detailed in Exercise 1.1.7.  Again, non-empty lists are read as cons-cells, and cons-cells are printed as lists.  But lists are also a proper data type in Lisp, so it's important to remember the distinction between *representation* and the actual *implementation*.

```lisp
;; this:
'(a b c)
;; is the same as this:
'(a
  b
  c)
;; and this:
(list 'a 'b 'c)
```

When a list is *evaluated*, it is treated as code unless it is quoted.  The positions of items in the list are both syntactically and semantically meaningful when the list is evaluated as code.  These positions are discussed in Exercise 1.1.6, *Prefix Notation*.

Lisp code is meant to be simple and elegant; if you find yourself staring into an impenetrable confusion of parenthesis-chaos, your code is too complex for you to manage.  Using techniques for decomposition and refactoring also presented in this book, you will learn how to write beautiful and elegant programs as well as the Common Lisp language itself.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-02-repl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-04-lists-cons-cells/">Next &raquo;</a><li>
</ul>
