<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">PLISTs</li>
</ol>

## Exercise 1.5.2

# PLISTs

Plists are the simpler of the two: keys and values, one after the other, with no nesting at all.  The keys are usually keywords, like `:name` and `:city`, since keywords always evaluate to themselves and are easy to read.  `getf` looks a key up in a plist and returns the value that follows it.

`getf` also takes an optional third argument: a default value, returned when the key isn't in the list.

### In the REPL

```lisp
(defparameter *lorenzo* (list :name "Lorenzo" :city "Goddard City"))

(getf *lorenzo* :name)

(getf *lorenzo* :country)

(getf *lorenzo* :country "Mars")

(defparameter *settings* (list :verbose nil :colour "teal"))

(getf *settings* :verbose)

(getf *settings* :verbose :missing)

(getf *settings* :debug :missing)

(getf (list :name "Lorenzo" :city) :city)
```

### What You Should See

```lisp
* (defparameter *lorenzo* (list :name "Lorenzo" :city "Goddard City"))
*LORENZO*

* (getf *lorenzo* :name)
"Lorenzo"

* (getf *lorenzo* :country)
NIL

* (getf *lorenzo* :country "Mars")
"Mars"

* (defparameter *settings* (list :verbose nil :colour "teal"))
*SETTINGS*

* (getf *settings* :verbose)
NIL

* (getf *settings* :verbose :missing)
NIL

* (getf *settings* :debug :missing)
:MISSING

* (getf (list :name "Lorenzo" :city) :city)
;; Error (SIMPLE-TYPE-ERROR): malformed property list: (:NAME "Lorenzo" :CITY).
```

`getf` finds `:name` and returns `"Lorenzo"`.  There is no `:country` in the list, so it returns `NIL`---or the default you supply, `"Mars"`.

The next three forms show why the default is more useful than it might look.  In `*settings*`, the value of `:verbose` really is `nil`, so `(getf *settings* :verbose)` returns `NIL`---but so would asking for a key that isn't there at all.  Passing a default that can't be a real value, like `:missing`, tells the two cases apart: `:verbose` is present with the value `NIL`, while `:debug` is absent.

The last form is a counterexample.  Every key in a plist needs a value after it, so the length of a plist is always even; `(:name "Lorenzo" :city)` is *malformed*, and SBCL's `getf` signals an error when it reaches the key with nothing after it.  The Standard leaves the consequences of a malformed plist undefined, so never rely on that error to catch your mistakes.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-01-lookups/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-03-more-plists/">Next &raquo;</a><li>
</ul>
