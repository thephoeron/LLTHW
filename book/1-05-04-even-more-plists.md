<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Even More PLISTs</li>
</ol>

## Exercise 1.5.4

# Even More PLISTs

To remove a key and its value from a plist, use `remf`, which returns true if it found the key and false if it didn't.

Plists are also where the name "property list" comes from.  Every symbol in Common Lisp has a property list of its own, which you can read with `get` and change with `setf` and `get`.  This is one of the oldest features in Lisp, from long before Common Lisp had hash tables or objects.

### In the REPL

```lisp
(defparameter *lorenzo* (list :name "Lorenzo" :city "Goddard City" :language "Lisp"))

(remf *lorenzo* :city)

*lorenzo*

(remf *lorenzo* :country)

(setf (get 'lorenzo 'language) "Lisp")

(get 'lorenzo 'language)

(get 'lorenzo 'city)

(symbol-plist 'lorenzo)

(remprop 'lorenzo 'language)

(get 'lorenzo 'language)
```

### What You Should See

```lisp
* (defparameter *lorenzo* (list :name "Lorenzo" :city "Goddard City" :language "Lisp"))
*LORENZO*

* (remf *lorenzo* :city)
T

* *lorenzo*
(:NAME "Lorenzo" :LANGUAGE "Lisp")

* (remf *lorenzo* :country)
NIL

* (setf (get 'lorenzo 'language) "Lisp")
"Lisp"

* (get 'lorenzo 'language)
"Lisp"

* (get 'lorenzo 'city)
NIL

* (symbol-plist 'lorenzo)
(LANGUAGE "Lisp")

* (remprop 'lorenzo 'language)
(LANGUAGE "Lisp")

* (get 'lorenzo 'language)
NIL
```

`remf` finds `:city` and removes it along with its value, and returns `T`.  There's no `:country` to remove, so the second `remf` returns `NIL` and leaves the list alone.  Like `setf` with `getf`, `remf` changes the list stored in the place you give it.

The rest of the exercise attaches a property to the symbol `lorenzo` itself, rather than to a list in a variable.  `get` reads it back, and returns `NIL` for a property the symbol doesn't have.  `symbol-plist` shows you the symbol's whole property list---it's an ordinary plist, keyed by symbols.  `remprop` removes a property and returns true if the property was there.  The Standard only promises a true value; SBCL returns the part of the property list it removed.

Symbol property lists are rarely used in new code, because they are global: any part of a program can change them.  But you will still come across them in older Lisp code, and now you'll know what they are.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-03-more-plists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-05-alists/">Next &raquo;</a><li>
</ul>
