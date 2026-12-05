<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Lookups: ALISTs and PLISTs</li>
</ol>

## Exercise 1.5.1

# Lookups: ALISTs and PLISTs

Suppose you want to keep a few facts about someone: their name, their city, and their favourite language.  You could put them in an ordinary list and remember that the name comes first, the city second, and so on---but as soon as the list grows, or someone else reads your code, remembering positions becomes a burden.  It is much easier to give each value a *key*, and look it up by key.

Common Lisp gives you two simple ways to do this with lists.  An *association list*, or *alist*, keeps each key and its value together in one cons-cell, with the key in the car and the value in the cdr, and strings those cells together in a list.  A *property list*, or *plist*, simply alternates keys and values in one list.  Here is the same record written both ways.

### In the REPL

```lisp
(defparameter *alist* '((name . "Lorenzo") (city . "Goddard City") (language . "Lisp")))

(defparameter *plist* '(:name "Lorenzo" :city "Goddard City" :language "Lisp"))

(assoc 'city *alist*)

(cdr (assoc 'city *alist*))

(getf *plist* :city)

(fourth *plist*)

(assoc 'country *alist*)

(getf *plist* :country)
```

### What You Should See

```lisp
* (defparameter *alist* '((name . "Lorenzo") (city . "Goddard City") (language . "Lisp")))
*ALIST*

* (defparameter *plist* '(:name "Lorenzo" :city "Goddard City" :language "Lisp"))
*PLIST*

* (assoc 'city *alist*)
(CITY . "Goddard City")

* (cdr (assoc 'city *alist*))
"Goddard City"

* (getf *plist* :city)
"Goddard City"

* (fourth *plist*)
"Goddard City"

* (assoc 'country *alist*)
NIL

* (getf *plist* :country)
NIL
```

In `*alist*`, each element is a dotted pair, like `(city . "Goddard City")`, which you met in Exercise 1.4.3.  `assoc` finds the pair whose car is the key you asked for, and the `cdr` of that pair is the value.  In `*plist*`, the keys are keywords and each one is followed by its value; `getf` finds the key and returns the value right after it.

`(fourth *plist*)` also returns `"Goddard City"`, but only because you happen to know that the city is the fourth element.  Add another key to the front of the list and that code silently returns the wrong thing; `getf` would keep working.

When a key isn't there at all, both `assoc` and `getf` return `NIL`.  Over the next few exercises, you'll see how to tell a missing key apart from a key whose value really is `nil`, and how to add, change, and remove entries in both kinds of list.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-00-lookups-trees/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-02-plists/">Next &raquo;</a><li>
</ul>
