<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">More PLISTs</li>
</ol>

## Exercise 1.5.3

# More PLISTs

To change the value of a key in a plist, or to add a new key, use `setf` with `getf` as the place, just as you used `push` on places in Exercise 1.4.12.  If the key is already in the list, its value is replaced; if it isn't, the key and value are added.

`getf` compares keys with `eq`, which treats two objects as the same only if they are the very same object.  That works well for keywords and other symbols, but not for everything.

### In the REPL

```lisp
(defparameter *william* (list :name "William" :city "Leda"))

(setf (getf *william* :language) "Common Lisp")

*william*

(setf (getf *william* :city) "Leda, Ganymede")

*william*

(getf (list 'name "William") 'name)

(getf (list "name" "William") "name")
```

### What You Should See

```lisp
* (defparameter *william* (list :name "William" :city "Leda"))
*WILLIAM*

* (setf (getf *william* :language) "Common Lisp")
"Common Lisp"

* *william*
(:LANGUAGE "Common Lisp" :NAME "William" :CITY "Leda")

* (setf (getf *william* :city) "Leda, Ganymede")
"Leda, Ganymede"

* *william*
(:LANGUAGE "Common Lisp" :NAME "William" :CITY "Leda, Ganymede")

* (getf (list 'name "William") 'name)
"William"

* (getf (list "name" "William") "name")
NIL
```

`(setf (getf *william* :language) "Common Lisp")` adds a new key, and when you look at `*william*` again, you can see that SBCL put the new key and value on the *front* of the list; the Standard doesn't say where they go.  Setting `:city` changes its value in place, without moving it.  The order of keys in a plist doesn't matter to `getf`, so you shouldn't rely on it either.

Plain symbols work as keys too, as `(getf (list 'name "William") 'name)` shows.  But strings don't: two strings typed separately are different objects, so `eq` says they don't match and `getf` returns `NIL`.  Unlike `member` in Exercise 1.4.14, `getf` doesn't take a `:test` argument, so when your keys are strings, use an alist instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-02-plists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-04-even-more-plists/">Next &raquo;</a><li>
</ul>
