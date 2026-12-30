<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Syntax Overview in 5 Minutes</li>
</ol>

## Exercise 1.1.1

# Syntax Overview in 5 Minutes

What makes the Lisp family of languages so simple, expressive, and concise, is the syntax.  First of all, everything in Lisp is an *object*---and Lisp code and data are both written as *S-Expressions*.

While other programming languages generally have unique syntactic forms for *statements*, which change a value in memory and return nothing, and for *expressions*, which return a value, Lisp uses the S-Expression for all code and data, a property known as *homoiconicity*.  As a result, every expression you evaluate in Lisp returns a value.

S-Expressions come from John McCarthy's 1960 paper on LISP, *Recursive Functions of Symbolic Expressions and Their Computation by Machine*, where they are defined to be either an *atomic symbol* or a dotted pair of two S-Expressions.  McCarthy borrowed the `lambda` notation for functions from Alonzo Church's Lambda Calculus---but not the S-Expression.  In Common Lisp, an S-Expression is either an *atom* or a *cons*; lists of one or more elements are made of cons-cells, and atoms are thus any object which is not a cons.  Cons-cells will be discussed more in [Exercise 1.1.4](/book/1-01-04-lists-cons-cells/).

Below are some examples of atoms.  Type *exactly* what you see, even if you think it's wrong, pressing <kbd>Enter</kbd> at the end of each line.  This tells the Lisp REPL to evaluate the expression you've entered.

### In the REPL

```lisp
94

'mobile-infantry

#\a

"This is a string"

nil

'()

()

t
```

### What You Should See

```lisp
* 94
94

* 'mobile-infantry
MOBILE-INFANTRY

* #\a
#\a

* "This is a string"
"This is a string"

* nil
NIL

* '()
NIL

* ()
NIL

* t
T
```

As you can see, an atom can be a lot of things in Lisp---numbers, symbols, characters, strings, and even the empty list.  As you may have noticed, `nil`, `'()`, and `()` all return the same thing: `NIL`.  That is because `nil` is defined as the empty list, which itself is treated atomically as it doesn't require any consing.  But there's other trickery going on behind the scenes here too---strings, for example, while treated as atoms, are actually *sequences* of characters; lists are also a sub-type of sequences.

To really understand what's going on here, you have to remember that there's a type hierarchy---every type in Lisp is a subtype of `t`---and again, *everything* is an object.  The symbol `nil` is a special case, because it's the only member of the system class `null`.  Only `nil` and its alternate representation, the empty list, represent logical falsity.  Every other object is truthy.  You don't *have* to return `t` to say that a function returns true, because any value other than `nil` is logically truthy, but it is useful when you need to return true and don't have any specific value to return.

A few of the examples above have a single quote prepended to them; this is called *quoting*, and tells Lisp not to evaluate the quoted form.  You can think of this as switching an expression from code to data.  The prepended single quote is just a short form for a full `quote` expression.  Let's look at some more examples of quoting expressions.

### In the REPL

```lisp
'()

'(this is a list of symbols)

(quote (this is another list of symbols))

'another-quoted-symbol
```

### What You Should See

```lisp
* '()
NIL

* '(this is a list of symbols)
(THIS IS A LIST OF SYMBOLS)

* (quote (this is another list of symbols))
(THIS IS ANOTHER LIST OF SYMBOLS)

* 'another-quoted-symbol
ANOTHER-QUOTED-SYMBOL
```

Notice that the Lisp printer shows symbols in upper case, however you typed them; by default, the Lisp reader converts the names of symbols to upper case as it reads them.

Lists in Lisp are enclosed in a pair of parentheses.  If you've ever looked at Lisp source code before, and wondered, "What's up with all these parentheses?", you now have your answer.  Each nested object inside a list is a full S-Expression too, so in a given block of code, you can easily get a lot of parentheses at the end closing off all the nested objects represented as lists.

By default, as in "not quoted", lists are treated as code by Lisp when evaluated.  We call these lists *forms*.  Let's try it out.

### In the REPL

```lisp
(+ 10 20 (* 30 2))

(princ "Hello, from Lisp!")

(loop for item in '(this list will get printed in titlecase)
      do (format t "~@(~A~) " item))
```

Don't worry too much about what you're typing at the moment---just make sure you type it exactly as you see it, and that it evaluates correctly.

### What You Should See

```lisp
* (+ 10 20 (* 30 2))
90

* (princ "Hello, from Lisp!")
Hello, from Lisp!
"Hello, from Lisp!"

* (loop for item in '(this list will get printed in titlecase)
        do (format t "~@(~A~) " item))
This List Will Get Printed In Titlecase
NIL
```

Take a look at what you've typed and ponder it for a moment.  You should notice a few things right away:

* A form starts off with a function, macro, or special operator, typically represented by a symbol.
* The rest of the form is made up of arguments passed to that function, macro, or special operator.
* You can have other forms as arguments, and the innermost seem to get evaluated first; their *results* are then used as arguments to the form the next level up the hierarchy.

Notice, too, that `princ` and `loop` both *printed* something before returning a value.  `princ` prints its argument and then returns it, which is why you see `Hello, from Lisp!` twice---once as output, and once, in quotation marks, as the return value.  The `loop` form prints each word and returns `NIL`.

This syntax is called "Polish prefix notation"---the operator comes first.  In the first example, `(+ 10 20 (* 30 2))`, it's pretty clear what's happening: you pass an arbitrary set of numbers to the addition function, and you get back the sum.  In this case, you also passed the *return result* of `(* 30 2)`, which is 30 multiplied by 2.  So instead of having to write something like `10 + 20 + 30 * 2` as you would in the algebraic notation of other programming languages, you just have to type the addition symbol once, and order of operation is clear.  For a simple example like this, it may not seem like a big deal yet, but for real-world applications, it greatly simplifies your code.

Typically the expression in the operator position of a form is a symbol that represents a named function; but it can also be a lambda expression representing an anonymous function, or a symbol naming a macro or special operator.  Special forms have their own rules, and there's no means provided to define new special forms.  Macros, among other things, allow you to create custom syntax, allowing you to arbitrarily extend and change the Lisp language.  Typically, however, you will write functions, classes, and methods in your day-to-day code, which simply extend the semantics of the language.

There are also *reader macros*, which let you define convenient forms for expressing, among other things, new data types.  You've seen some reader macros already---like the short form of `quote`, represented by the single quotation mark prepending an expression to prevent it from being evaluated.

### Extra Credit: From M-Expressions to S-Expressions

S-Expressions weren't meant to be the syntax of Lisp programs at all.  In his 1960 paper, McCarthy wrote functions in a second notation, *M-Expressions* (meta-expressions), which looked more like the mathematical notation of FORTRAN and ALGOL: function names in lower case, arguments in square brackets separated by semicolons, and a bracketed form for conditional expressions.  S-Expressions were only the *data*---an S-Expression written inside an M-Expression simply stood for itself.

Here is one of McCarthy's own examples from that paper, a function `ff` whose value is the first atomic symbol of an S-Expression, with the parentheses ignored:

```
ff[x] = [atom[x] → x; T → ff[car[x]]]
```

The same paper gives a mechanical translation from M-Expressions into S-Expressions, so that Lisp functions can be handed to other Lisp functions as data.  Translated, and written as you would write it in Common Lisp today, `ff` becomes the `defun` below.

#### In the REPL

```lisp
(defun ff (x)
  (cond ((atom x) x)
        (t (ff (car x)))))

(ff '((matt . wong) . randolph))

(ff 'randolph)

(defparameter *drill* '(ff '((matt . wong) . randolph)))

(car *drill*)

(eval *drill*)
```

#### What You Should See

```lisp
* (defun ff (x)
    (cond ((atom x) x)
          (t (ff (car x)))))
FF

* (ff '((matt . wong) . randolph))
MATT

* (ff 'randolph)
RANDOLPH

* (defparameter *drill* '(ff '((matt . wong) . randolph)))
*DRILL*

* (car *drill*)
FF

* (eval *drill*)
MATT
```

Look closely at `*drill*`.  It's a quoted list---data---whose `car` is the symbol `FF`, and yet `eval` runs that very same list as code.  That is the property McCarthy needed: to define his universal function `eval`, which can interpret any Lisp function, the functions themselves had to be written as S-Expressions.  S.R. Russell, a programmer on McCarthy's team, noticed that `eval` could serve as an interpreter for Lisp, and hand-coded it for the IBM 704.  Once there was an interpreter that ran S-Expressions, programmers wrote their programs in S-Expressions directly; the plan to define M-Expressions precisely, McCarthy later wrote in his *History of Lisp*, was "neither finalized nor explicitly abandoned."

S-Expressions didn't win by being more powerful---every M-Expression translates into an S-Expression, so both notations describe exactly the same functions.  They won because they are uniform: a program written as S-Expressions is ordinary Lisp data, which other Lisp programs can build, take apart, and evaluate.  Every macro you write later in this book depends on that.

From this amazingly simple syntax, you can express any program you can imagine, using any programming paradigm you choose.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-00-lisp-bootcamp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-02-repl/">Next &raquo;</a><li>
</ul>
