<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Writing Datalog as S-Expressions</li>
</ol>

## Exercise 1.29.6

# Writing Datalog as S-Expressions

Before you write any code for a language, write down its *grammar*: the rules that say which programs are well formed.  A grammar is the specification your implementation has to meet, and writing it first makes you decide things you'd otherwise discover by accident.

Datalog's grammar is short.  An *atom* is a list whose first element names a *predicate*, like `water-brother`, followed by its arguments, the *terms*.  A term is either a *constant*, like `mike`, or a *variable*.  Logicians usually write variables with capital letters, but the Lisp reader turns everything into upper case, so we need another way to tell them apart: a variable is a symbol whose name begins with a question mark, like `?x` or `?who`.  A fact is an atom with no variables in it, and a rule is a list of atoms, the head followed by the body.

Your Datalog will grow over the next few exercises, so it gets a file and a package of its own, as you learned in Exercise 1.12.6.  Create `datalog.lisp` in your `dsl` folder, with the grammar written down at the top as comments.

### In the File

```lisp
;;;; datalog.lisp -- a small Datalog, built in Chapter 1.29

;;; The grammar:
;;;
;;;   program  ::= { fact | rule }
;;;   fact     ::= atom, with no variables in it
;;;   rule     ::= ( atom literal ... )   ; a head and a body
;;;   literal  ::= atom
;;;   atom     ::= ( predicate term ... )
;;;   term     ::= constant | variable
;;;   constant ::= a symbol whose name doesn't begin with ?
;;;   variable ::= a symbol whose name begins with ? and has more after it

(defpackage :datalog
  (:use :cl))

(in-package :datalog)

(defun variable-p (x)
  (and (symbolp x)
       (let ((name (symbol-name x)))
         (and (> (length name) 1)
              (char= (char name 0) #\?)))))
```

### In the REPL

```lisp
(load "datalog.lisp")

(in-package :datalog)

(variable-p '?who)

(variable-p 'mike)

(variable-p '?)

(variable-p "?who")

(variable-p 42)
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (in-package :datalog)
#<PACKAGE "DATALOG">

* (variable-p '?who)
T

* (variable-p 'mike)
NIL

* (variable-p '?)
NIL

* (variable-p "?who")
NIL

* (variable-p 42)
NIL
```

The grammar uses a common notation: `::=` reads "is", `|` reads "or", and `{ ... }` means "any number of".  It's a comment, not code, but it's the most important part of the file.  Every function you write from now on either checks that its input follows the grammar or assumes it already does, and when you're unsure what the language should allow, the grammar is where you decide.  You'll notice one line in it, `literal ::= atom`, that looks pointless for now.  It's there because the body of a rule is the one place a language like this tends to grow.

`variable-p` asks two questions: is it a symbol, and does its name start with `?`.  `symbol-name` gives you the name as a string, as you saw in Exercise 1.12.5, and `char=` compares one character of it.  The string `"?who"` isn't a variable, because it isn't a symbol; neither is `42`.  The length test means the symbol `?` on its own isn't a variable either---a variable needs a name after its question mark---and it also keeps `char` from being asked for the first character of a symbol whose name is empty.

Every symbol you type in this file and at the REPL, after `(in-package :datalog)`, is interned in the `datalog` package.  That's fine for now, while you're building the language.  In Exercise 1.29.11 you'll write Datalog programs in a package of their own, as a user of your language would.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-05-datalog/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-07-facts/">Next &raquo;</a><li>
</ul>
