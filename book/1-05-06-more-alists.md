<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">More ALISTs</li>
</ol>

## Exercise 1.5.6

# More ALISTs

`assoc` compares keys with `eql` by default, so, like `member` in Exercise 1.4.14, it won't find a string key unless you pass `:test #'equal`.  `rassoc` works the other way round, searching for a pair by its *value* instead of its key.

Because `assoc` returns the *first* matching pair, an alist has a useful property: pushing a new pair for an existing key onto the front of the list *shadows* the old one, without removing it.

### In the REPL

```lisp
(defparameter *phone-book* (list (cons "Hank" "555-0199") (cons "Peggy" "555-0100")))

(assoc "Peggy" *phone-book*)

(assoc "Peggy" *phone-book* :test #'equal)

(rassoc "555-0199" *phone-book* :test #'equal)

(defparameter *config* (list (cons :colour "teal") (cons :size 12)))

(push (cons :colour "orange") *config*)

(cdr (assoc :colour *config*))

(cdr (assoc :colour (cdr *config*)))
```

### What You Should See

```lisp
* (defparameter *phone-book* (list (cons "Hank" "555-0199") (cons "Peggy" "555-0100")))
*PHONE-BOOK*

* (assoc "Peggy" *phone-book*)
NIL

* (assoc "Peggy" *phone-book* :test #'equal)
("Peggy" . "555-0100")

* (rassoc "555-0199" *phone-book* :test #'equal)
("Hank" . "555-0199")

* (defparameter *config* (list (cons :colour "teal") (cons :size 12)))
*CONFIG*

* (push (cons :colour "orange") *config*)
((:COLOUR . "orange") (:COLOUR . "teal") (:SIZE . 12))

* (cdr (assoc :colour *config*))
"orange"

* (cdr (assoc :colour (cdr *config*)))
"teal"
```

`assoc` doesn't find `"Peggy"` with its default test, because two strings typed separately are different objects.  With `:test #'equal`, it compares their contents and finds the pair.  `rassoc` with the same test finds the pair whose value is `"555-0199"`.

Now look at `*config*`.  After pushing a new pair for `:colour`, the alist contains *two* entries for the same key.  `assoc` returns the first one it finds, so the value is now `"orange"`---but the old `"teal"` entry is still there, as the last form shows by searching past the first pair.  This makes it easy to change a setting temporarily and go back to the old value later, simply by taking the new pair off again; it's one reason alists are popular for keeping track of settings and environments.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-05-alists/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-07-even-more-alists/">Next &raquo;</a><li>
</ul>
