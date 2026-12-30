<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Asking a Package What It Holds</li>
</ol>

## Exercise 1.24.9

# Asking a Package What It Holds

In Exercise 1.24.5, `describe` showed you what a package exports.  Now put the last two exercises together, and write a program that finds out for itself, and sorts the names by what they name.

### In the File

In your `diary` folder, create `explore.lisp`.  You'll write the last two functions that it exports in Exercises 1.24.14 and 1.24.16:

```lisp
(defpackage :explore
  (:use :cl)
  (:export #:kinds #:survey #:undocumented #:manual)
  (:documentation "Find out what other packages hold."))

(in-package :explore)

(defun kinds (symbol)
  "Return a list of the kinds of thing that SYMBOL names."
  (remove nil
          (list (cond ((special-operator-p symbol) :special-operator)
                      ((macro-function symbol) :macro)
                      ((fboundp symbol) :function))
                (cond ((constantp symbol) :constant)
                      ((boundp symbol) :variable))
                (when (find-class symbol nil) :class))))

(defun survey (package)
  "Return a list of the external symbols of PACKAGE, and their KINDS."
  (let ((found '()))
    (do-external-symbols (symbol package)
      (push (cons symbol (kinds symbol)) found))
    (sort found #'string< :key #'first)))
```

### In the REPL

```lisp
(load "diary.lisp")

(load "explore.lisp")

(explore:survey :diary)

(explore:kinds 'list)

(let ((count 0))
  (do-external-symbols (symbol :cl count)
    (incf count)))

(find-all-symbols "WRITE-ENTRY")

(package-used-by-list :diary)

(if (member (find-package :diary) (list-all-packages)) :loaded :missing)
```

### What You Should See

```lisp
* (load "diary.lisp")
T

* (load "explore.lisp")
T

* (explore:survey :diary)
((DIARY:*ENTRIES* :VARIABLE) (DIARY:+LONGEST-ENTRY+ :CONSTANT)
 (DIARY:ENTRY-TOO-LONG :CLASS) (DIARY:ENTRY-TOO-LONG-SIZE :FUNCTION)
 (DIARY:INK) (DIARY:READ-DIARY :FUNCTION)
 (DIARY:WITH-INVISIBLE-INK
   :MACRO)
 (DIARY:WRITE-ENTRY :FUNCTION))

* (explore:kinds 'list)
(:FUNCTION :CLASS)

* (let ((count 0))
    (do-external-symbols (symbol :cl count)
      (incf count)))
978

* (find-all-symbols "WRITE-ENTRY")
(DIARY:WRITE-ENTRY)

* (package-used-by-list :diary)
NIL

* (if (member (find-package :diary) (list-all-packages)) :loaded :missing)
:LOADED
```

`do-external-symbols` goes through a package's exports, with a variable bound to each symbol in turn.  They arrive in no particular order, so `survey` sorts them.  There's also `do-symbols`, for every symbol that you can reach from inside the package, and `do-all-symbols`, for every symbol in every package.

`survey` didn't have to be told anything about `diary`.  It will work as well on the next library that you load, and on `explore` itself.  Try it on `:cl`, which exports the 978 symbols of the Standard, or on Alexandria, if you've loaded it.

Look at `list`.  It names a function and a class, both at once, which is why `kinds` has to return a list.  And look at `ink`, which is a type, and yet `kinds` found nothing at all.  Types that you make with `deftype` aren't classes, and the Standard has no function that asks if a symbol names one.  Introspection goes a long way in Lisp, but it does have a few blind spots, and it's good to know where they are.

The other forms look at packages from outside.  `find-all-symbols` finds every symbol with a certain name, in any package.  `package-used-by-list` tells you which packages would notice if you changed this one, and `list-all-packages` is everything that's been loaded.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-08-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-10-lisp-itself/">Next &raquo;</a><li>
</ul>
