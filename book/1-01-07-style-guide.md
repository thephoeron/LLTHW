<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-01-00-lisp-bootcamp/">Common Lisp Bootcamp</a></li>
  <li class="active">Common Lisp Style Guide</li>
</ol>

## Exercise 1.1.7

# Common Lisp Style Guide

Style is fundamental to programming---particularly in Lisp, where the unlimited power and flexibility of paradigm can easily go to your head.  A little carelessness can make for sloppy, illegible code; but if you make a point to consider your code as an art-form as well as a tool to get a job done, you, and anyone else who has to read your code later, will thank you for it.

But don't make the mistake of thinking these rules are prescriptive; and not everyone in the Lisp community agrees with them.  Consider them more like practical suggestions which will get you thinking about style, and then you and your team can decide together which style rules you want to follow for your coding aesthetic.

At this stage of learning Lisp, you may not fully appreciate all the style rules given here, or understand everything being discussed.  And that's okay.  Take a deep breath, and familiarize yourself with these points to the best of your ability, and then treat this chapter like a reference; it will mean more and more after each chapter of this book you work through, and will be something you can keep referring to with each Lisp project.

## Symbols and Naming

Clear and meaningful symbol-names in your Lisp programs are one of the most important aspects of code readability.

While there are no hard-fast rules for naming symbols in the Common Lisp standard, beyond a list of which characters are allowed, certain conventions have arisen in the Lisp community which you should know, and usually follow religiously.  There are times when you can, and may have to, break convention, but those are special cases which require experience and finesse.

Symbol names should be descriptive, short, typed in all lowercase, with words separated by a single hyphen.

### In the REPL

```lisp
(defun my-addition-function (&rest rest)
  (apply #'+ rest))

(deftype my-integer-type ()
  '(and integer
        (satisfies plusp)))

(defvar *my-hash-table* (make-hash-table :test 'equal))

(defvar *my-alist* '(("one" . 1)
                     ("two" . 2)
                     ("three" . 3)))

(intern "MY-NEW-INTERNED-SYMBOL")

(intern "my-funky-interned-symbol")
```

### What You Should See

```lisp
* (defun my-addition-function (&rest rest)
    (apply #'+ rest))
MY-ADDITION-FUNCTION

* (deftype my-integer-type ()
    '(and integer
          (satisfies plusp)))
MY-INTEGER-TYPE

* (defvar *my-hash-table* (make-hash-table :test 'equal))
*MY-HASH-TABLE*

* (defvar *my-alist* '(("one" . 1)
                       ("two" . 2)
                       ("three" . 3)))
*MY-ALIST*

* (intern "MY-NEW-INTERNED-SYMBOL")
MY-NEW-INTERNED-SYMBOL
NIL

* (intern "my-funky-interned-symbol")
|my-funky-interned-symbol|
NIL
```

Look at the last two forms.  When you create a symbol from a string with `intern`, write its name in all capitals, because that is how the Lisp reader stores the names of the symbols you type.  If you don't, you get a symbol whose name really is lower case, and the printer has to wrap it in a pair of vertical bars, or *hbars*, so that it reads back as the same, case-sensitive symbol.  `intern` also returns a second value; `NIL` here means the symbol didn't exist before.

Note that a pair of hbars is *syntactic*, not stylistic.  It allows you, among other things, to define case-sensitive symbols; you will mostly see it in code that talks to other languages, such as foreign-function interfaces.

Global variables, *i.e.*, variables declared as top-level forms with `defvar` or `defparameter`, are named using "earmuffs" because they are dynamic and special, such as the following built into Common Lisp.  That is also why the hash table and the alist above are named `*my-hash-table*` and `*my-alist*`.

### In the REPL

```lisp
*package*

*print-base*
```

### What You Should See

```lisp
* *package*
#<PACKAGE "COMMON-LISP-USER">

* *print-base*
10
```

In the case of earmuffs, these *are* stylistic.  They are not parsed as syntactic tokens by the Lisp reader, they are simply read as part of the symbol name.

Another stylistic convention for symbol names uses a pair of plus-signs to wrap symbol-names of *constants*:

```lisp
(defconstant +my-new-constant+ 1.0)
```

Package internal symbols are sometimes named with a prepended percent-sign, and not exported with the package API.  These are similar in purpose to private functions, methods, and variables in other programming languages---only they can always be accessed by using the full symbol name:

### In the REPL

```lisp
(defpackage #:my-style-package
  (:use :cl)
  (:export #:mad-adder))

(in-package :my-style-package)

(defun %madder (x)
  (declare (integer x))
  (apply #'+ (loop for i from 1 upto x
                   collect (* x i))))

(defun mad-adder (x)
  "Call %MADDER with integer argument X."
  (%madder x))

(in-package :cl-user)

(my-style-package:mad-adder 10)

(my-style-package::%madder 10)
```

### What You Should See

```lisp
* (defpackage #:my-style-package
    (:use :cl)
    (:export #:mad-adder))
#<PACKAGE "MY-STYLE-PACKAGE">

* (in-package :my-style-package)
#<PACKAGE "MY-STYLE-PACKAGE">

* (defun %madder (x)
    (declare (integer x))
    (apply #'+ (loop for i from 1 upto x
                     collect (* x i))))
%MADDER

* (defun mad-adder (x)
    "Call %MADDER with integer argument X."
    (%madder x))
MAD-ADDER

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (my-style-package:mad-adder 10)
550

* (my-style-package::%madder 10)
550
```

The package exports only `mad-adder`, its public interface, which does its work by calling the package-internal function `%madder`.  Code in other packages *can* still reach `%madder` by its full name with two colons, as the last form shows, but the percent-sign warns that they shouldn't depend on it.

Predicate functions, *i.e.*, boolean tests, typically end with a suffixed "p".  If it is a multi-word symbol already separated by dashes, you append the suffix as "-p" (dash-p); while if it is a single word or mnemonic symbol name, the "p" can be appended without a dash.

### In the REPL

```lisp
(bit-vector-p #*01010001)

(integerp 10)

(integerp 10.0)
```

### What You Should See

```lisp
* (bit-vector-p #*01010001)
T

* (integerp 10)
T

* (integerp 10.0)
NIL
```

Macros that define something, the way that `defun` defines a function, are called *definers*, and their names follow a convention too, although you won't find it written down in the standard.  When the thing being defined has a name of one word, put `def` in front of it, without a hyphen, as in `defclass`, `defstruct` and `deftype`.  When its name is already hyphenated, put `define-` in front of it instead, as in `define-method-combination`.  `defsetf` and `define-setf-expander` show you both at once.  The only one of the standard's own definers to break the pattern is `define-condition`.  So if you ever write a definer for the commands of a game, call it `defcommand`, and not `define-command`.

## Parentheses, Indentation, and Whitespace

Parentheses should all close on the same line, when ending multiple forms; while balancing parentheses on separate lines from your code, to demarcate a code block, is common practice in other languages, it is not the case in Common Lisp.  If you are having trouble matching the parentheses in your head, use a source-code editor which highlights matching opening or closing parens.  And since in Lisp, all non-atomic forms are lists, and wrapped in a pair of parentheses, it is also worthwhile to use tools to find unmatched parens.

```lisp
;; bad style
(defun a-badly-formatted-function (x y z)
  (progn
    (setq x (+ x x))
    (setq y (* y y))
    (mod
      (+ z z)
      (+ x y)
      )
    )
  )

;; the right way
(defun a-pretty-function (x y z)
  "Return twice Z modulo the sum of twice X and Y squared."
  (declare (integer x y z))
  (let ((x2 (+ x x))
        (y2 (* y y)))
    (mod (+ z z) (+ x2 y2))))
```

If you have trouble getting Lisp style right, you can always run your code through the Pretty Printer to see how Lisp thinks it should be formatted.

If you use Emacs with SLIME---and many Lispers will tell you that you must---proper indentation is handled quite well; other editors vary in how well they indent Lisp code, so it's important to know how to indent your code by hand.

Indentation in Lisp uses the space character, not Tabs.  *Bodies* of expressions are indented by two spaces from their parent form, while arguments and list members can be lined up into columns when they take up too many characters to fit on an ideal line of code.

`if` is a special operator with no body: it takes exactly a test form, a *then* form, and an optional *else* form.  A short `if` fits on one line, but you'll normally need to split the form for clarity, and then its three subforms line up in a column.  `when`, on the other hand, does have a body, so its body is indented two spaces instead of being lined up with the test form.

### In the REPL

```lisp
(if t t nil)

(if t
    (format t "Then: True~%")
    (format t "Else: False~%"))

(when t
  (format t "This is true, too!~%"))
```

### What You Should See

```lisp
* (if t t nil)
T

* (if t
      (format t "Then: True~%")
      (format t "Else: False~%"))
Then: True
NIL

* (when t
    (format t "This is true, too!~%"))
This is true, too!
NIL
```

You only need a single space character or line-break between forms in a list.  Likewise, you only need one extra line between top-level forms.  Extraneous whitespace makes your code more difficult for others to read.

You should also avoid the temptation to use the Tab character inside a form or list to force a table-like structure onto your code.  This isn't FORTRAN, it's Lisp---and Lisp should *flow*.

```lisp
;; a badly formatted class definition
(defclass trooper ()
  ((name  :type string  :initarg :name  :initform "Juan Rico"             :accessor name)
   (rank  :type string  :initarg :rank  :initform "Recruit"               :accessor rank)
   (unit  :type string  :initarg :unit  :initform "Rasczak's Roughnecks"  :accessor unit)))

;; the right way
(defclass trooper ()
  ((name :type string :initarg :name :initform "Juan Rico" :accessor name
         :documentation "The trooper's name.")
   (rank :type string :initarg :rank :initform "Recruit" :accessor rank
         :documentation "The trooper's current rank.")
   (unit :type string :initarg :unit :initform "Rasczak's Roughnecks" :accessor unit
         :documentation "The unit the trooper serves in."))
  (:documentation "A soldier of the Mobile Infantry."))
```

## Comments and Documentation

You should always comment and document your code; that being said, Lisp, when written correctly, can be effectively self-documenting and self-explanatory (see "Decomposition, Refactoring, and Abstraction" below for more information).  Your code should be clean and readable enough that comments and documentation are technically unnecessary, but then write clean, short, and to-the-point comments and documentation strings to expand on what the code itself already says.

Conventions for comments in Lisp are pretty loose, but if you read enough Lisp source-code, you'll find the following general pattern:

```lisp
;;;; four preceding semi-colons for file headers, copyright and license information

;;; three preceding semi-colons for descriptive text

;; two preceding semi-colons for commentary on the immediately following text

; one preceding semi-colon for in-line comments, inside code blocks
```

You should always include meaningful docstrings in your object definition forms---even in your global variables.  In class definition forms, you can add docstrings to each slot of the class, the class itself, and each of the generic functions and methods.  Lack of documentation, or documentation that has fallen out of sync with the codebase, is considered a bug just as much as code that does not work as expected.

## Decomposition, Refactoring, and Abstraction

Your Lisp code should be so clear and focused that, whenever possible, even a non-programmer can read and understand it.  This is more difficult than you might expect, as it requires careful thought and planning to achieve successfully.

The general idea is to divide your code up into the smallest reusable pieces; if, for example, you were to write a new summation function, and it contained logic for sorting a list of numbers, instead of writing the logic for sorting a list in-line, inside the summation function, you could write a separate list-sorting function, and call it inside the summation function.  This offers three immediate benefits: you get a new, generally useful function almost for free; the logic of your summation function is more tightly focused on the task it was designed for; and the code becomes easier to read and maintain.  You can then improve the implementation of either function without worrying about the other.

Oftentimes, as you work on software, you'll find repetitive code-patterns that become cumbersome to write, and may all need to be changed separately during maintenance, refactoring, or major upgrades.  Common Lisp, through interactive development environments such as Emacs with SLIME, is highly interactive, so it supports incremental, functional development.  Whenever you come across redundant patterns, it is in your interest to abstract away those code patterns into a macro, which is expanded into the code you need before that code runs.  This technique also allows you to do some pretty awesome stuff, like intelligently creating interfaces derived from a dynamic data-set; but you should get into the habit of this style of programming, because it will make your code cleaner and easier to manage over time.

## Functions, Macros, and Methods

Sometimes it can be difficult to decide when, in your software, to use a function, macro, or method and CLOS class for a specific problem.  Again, since Lisp offers so many options for choice of paradigm, you can program in any number of styles, and even mix-and-match paradigms in the same source-code file without trouble; but this rampant mix-and-matching can create unnecessary frustration for maintenance, debugging, and upgrading; so it's useful to pick a dominant paradigm and stick to it.

That being said, if you want to take full advantage of Common Lisp's multi-paradigm toolset, you can do so sanely.  It is simply a matter of deciding up-front how you're going to organize your code and express your logic.

One multi-paradigm approach to programming that we have found useful is straightforward, logically consistent, and in keeping with the design goals of the Common Lisp language:

* Separate application tasks into computation, transformation, and statefulness.
* Decompose all application logic into pure, clearly-defined functions.
* Use macros for monadic-style I/O in pure functional programs; object-oriented programs are designed with I/O in mind.
* When writing functions, program functionally.  Avoid writing functions that cause side-effects or are destructive, in-place operations; but if you have to, name them appropriately so that it is obvious.
* Use macros when abstracting.  The point of macros is compile-time code-transformation.  Your macros will be more generally useful when you decompose logic from them into pure functions, and use them for their intended purpose.
* When you need to track state, and thus cause side-effects, you should use CLOS classes and methods---they were designed with that purpose in mind.

Be especially strict with yourself about one kind of macro, and that's the custom definer.  Only write one when your program has a new kind of *first-class object* to define: something that Common Lisp doesn't already know about, that has a name of its own, and that the rest of your program can look up, use and replace as a thing in itself.  It doesn't matter how the object is implemented.  The data types that you'll define in Chapters 2.6 and 2.21 really are CLOS classes, with a metaclass of their own, while a command in the text adventure of Chapter 1.15 is only a function in a hash table, and is a first-class object purely as a concept.  Either way, your program has gained a new noun, and a definer is the right way to introduce it.

When there's no new kind of object, you don't need a new definer.  One that only bundles up the options you always give to `defclass`, or that wraps some boilerplate around a `defun`, will save you some typing, but everybody else has to find out what it does before they can read your code, and their tools may not even recognize it as a definition.  Use the definer that the standard already gives you, and put whatever was being repeated into a function.

`deftype` has a narrower purpose than its name suggests, and you should only use it to name a combination of types that already exist, such as the integers from 1 to 6, or a string or a symbol.  Exercise 2.6.4 covers it in full.  When you want a new kind of object, define a class or a structure.

## Kinds of Macros

Common Lisp has several kinds of macro, and each of them has its own way of going wrong, so they have a few rules of their own.  You won't meet most of them until Chapter 2.7, which shows you the reasons behind these rules; until then, all you need to know is that they're here.

* **Ordinary macros**, defined with `defmacro`, shouldn't depend on side effects while they're being expanded, because the standard doesn't say when a macro is expanded, or how many times (Exercise 2.7.2).  They also shouldn't depend on what a backquoted form looks like inside, before it's evaluated, because every implementation can read backquote in its own way (Exercise 2.7.20).
* **Local macros**, defined with `macrolet`, can be used as freely as you like.  They're defined right next to the code that uses them, and nobody else ever has to know about them (Exercise 2.7.6).
* **Symbol macros** look exactly like variables, so they should behave like them.  Use them as another name for a place, and never to disguise something slow, or something with side effects (Exercise 2.7.7).
* **Compiler macros** are for optimization, and nothing else.  No implementation has to use them, and none is allowed to where the function is declared `notinline`, so the code that one returns has to mean exactly the same thing as the call that it replaces (Exercise 2.7.9).
* **Reader macros** change the syntax of Lisp itself, so have a good reason for each one, and write it down.  Never change the standard readtable, which has undefined consequences; make a copy of it, and change that instead.  Then choose a character to follow `#`, if you can, in preference to taking over a whole character for yourself (Exercises 2.7.11 and 2.7.12).

## Cross-Platform Development

Lisp is, by nature, a cross-platform development language; but each implementation of Common Lisp contains implementation-dependent extensions, and platform-specific functionality that is unavoidable.  Generally speaking, you should make every effort to write cross-platform, cross-implementation software, so that it "just works" everywhere.  When a problem requires implementation or platform specific code to solve, take the extra five minutes to find out how to make it work on other platforms.  If you need to, refer to the source code of other popular cross-platform libraries, to see how they approach the problem.

As an example, you can and should write software that takes advantage of 64-bit architectures; but even today, you cannot always count on it being there for your users.  Your software should scale gracefully to 32-bit architectures.  And when certain features require it, document them as such and provide an alternative.

The same is true for web applications.  You can't predict which browser your users will prefer; and users resent getting a page that tells them to upgrade or change their browser.  You have no choice but to support every browser and platform---so, think about Lisp software the same way, and you will be doing yourself and your users a favour from the beginning.

Be certain to test your code on every platform you have access to, and in multiple implementations of Lisp for each platform.  It may seem like a lot of extra work for nothing at first, but it will save you a lot of time down the road.

## Libraries

As well as learning the Common Lisp language, it is important to familiarize yourself and keep up to date with the wide variety of Lisp libraries available on-line, particularly those distributed through Quicklisp, and through ocicl and Ultralisp, which Exercise 1.12.17 introduces.  There are two important reasons for this:

* Instead of reinventing the wheel, you can use a feature-complete, dedicated library to implement your functionality.
* When you know what libraries are freely available, you can dedicate more of your time to writing and testing new code.

Also, whenever it is both possible and reasonable, the code you write should be packaged into logical units, and distributed as open-source libraries that are loadable through Quicklisp.  Depending on the type of company you work for, however, this may be more difficult than you might expect; most software development shops like to control all IP produced by their employees, even code produced in their off-hours---if you have a contract, be sure to check with your manager first before you release any software you write into the wild; and in the future, keep an eye out for such clauses and be certain to fight for your right to contribute to open-source software.

Knowing what code to push up from a software project into a general purpose library can be tricky, but there are a few rules you can keep in mind:

* If you find yourself copy and pasting code between projects.
* If you abstract a common problem into a cleaner syntax.
* If your code solves a known problem or lack in the Lisp community, that is too general for a specific commercial software project.

<ul class="pager">
  <li class="previous"><a href="/book/1-01-06-prefix-notation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-01-08-configuration/">Next &raquo;</a><li>
</ul>
