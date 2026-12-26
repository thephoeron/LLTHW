<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Loading Iterate and Setting Up Your Package</li>
</ol>

## Exercise 1.17.1

# Loading Iterate and Setting Up Your Package

Iterate is a library, so you load it with Quicklisp, as you learned in Exercise 1.12.17.  Its macro and all of its clause words live in a package named `ITERATE`.  The easiest way to use them is to define a package of your own that uses both `:cl` and `:iterate`, the way you defined packages in Exercise 1.12.6, and work in that.  You'll use a package called `water-brothers` for the rest of this chapter.

### In the REPL

```lisp
(ql:quickload "iterate" :silent t)

(defpackage :water-brothers
  (:use :cl :iterate))

(in-package :water-brothers)

(iter (for name in '(mike jill ben))
      (collect name))

(iterate (for i from 1 to 3)
         (sum i))

(cl:in-package :cl-user)

(iter:iter (iter:for name in '(jubal anne))
           (iter:collect name))

(iter:iter (iter:for i iter::from 1 iter::to 3)
           (iter:sum i))

(in-package :water-brothers)

(display-iterate-clauses '(for in))
```

### What You Should See

```lisp
* (ql:quickload "iterate" :silent t)
("iterate")

* (defpackage :water-brothers
    (:use :cl :iterate))
#<PACKAGE "WATER-BROTHERS">

* (in-package :water-brothers)
#<PACKAGE "WATER-BROTHERS">

* (iter (for name in '(mike jill ben))
        (collect name))
(MIKE JILL BEN)

* (iterate (for i from 1 to 3)
           (sum i))
6

* (cl:in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (iter:iter (iter:for name in '(jubal anne))
             (iter:collect name))
(JUBAL ANNE)

* (iter:iter (iter:for i iter::from 1 iter::to 3)
             (iter:sum i))
6

* (in-package :water-brothers)
#<PACKAGE "WATER-BROTHERS">

* (display-iterate-clauses '(for in))
FOR IN &OPTIONAL BY       Elements of a list
T
```

Once your package uses `:iterate`, you can write `iter` and its clause words, `for`, `collect`, `sum` and the rest, without a package prefix.  `iter` and `iterate` are two names for the same macro; `iter` is shorter, so it's the one this chapter uses.  Using Iterate doesn't cause any name conflicts with the `COMMON-LISP` package, because none of its clause words have the same name as a standard symbol.

Back in `cl-user`, which doesn't use Iterate, you can still call it with package prefixes.  But notice which words need them.  Iterate recognizes a clause by its *first* word, and it checks that word by identity: it has to be Iterate's own symbol, `iter:for` and not `cl-user::for`.  The other words in a clause, like `in`, `from` and `to`, are only compared by name, so it doesn't matter which package they come from.  In the second `cl-user` form, `iter::from` and `iter::to` are needless, but harmless; the first form, with plain `in`, works just as well.

`display-iterate-clauses` is Iterate's on-line help.  Give it a list of a clause's first words, and it prints every clause that starts with those words, with the clause's optional words and a short description.  Call it with no arguments to see every clause there is---the list is long, so try it when you have a moment.

Every exercise from here to the end of the chapter assumes you've loaded Iterate and are in the `water-brothers` package.  If you start a new Lisp, run the first three forms in this exercise again before you go on.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-00-iterate/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-02-iterate-vs-loop/">Next &raquo;</a><li>
</ul>
