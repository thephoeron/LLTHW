<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">List Position</li>
</ol>

## Exercise 1.4.14

# List Position

To get at an element in the middle of a list, you can use `nth`, which takes an index---counting from zero---and the list.  `nthcdr` takes the same arguments but returns the rest of the list starting at that index, instead of a single element.

You can also go the other way.  `position` tells you the index of the first element that matches an item, and `member` tells you whether an item is in a list.

### In the REPL

```lisp
(defparameter *planets* (list 'mercury 'venus 'earth 'mars))

(nth 0 *planets*)

(nth 2 *planets*)

(nth 10 *planets*)

(nthcdr 2 *planets*)

(position 'earth *planets*)

(position 'pluto *planets*)

(member 'venus *planets*)

(member 'pluto *planets*)

(member "b" '("a" "b" "c"))

(member "b" '("a" "b" "c") :test #'equal)
```

### What You Should See

```lisp
* (defparameter *planets* (list 'mercury 'venus 'earth 'mars))
*PLANETS*

* (nth 0 *planets*)
MERCURY

* (nth 2 *planets*)
EARTH

* (nth 10 *planets*)
NIL

* (nthcdr 2 *planets*)
(EARTH MARS)

* (position 'earth *planets*)
2

* (position 'pluto *planets*)
NIL

* (member 'venus *planets*)
(VENUS EARTH MARS)

* (member 'pluto *planets*)
NIL

* (member "b" '("a" "b" "c"))
NIL

* (member "b" '("a" "b" "c") :test #'equal)
("b" "c")
```

`(nth 0 *planets*)` returns the first element, and `(nth 2 *planets*)` the third, because the index counts from zero.  Asking for an index past the end of the list returns `NIL`.  `nthcdr` returns the list from index 2 onwards, `(EARTH MARS)`.

`position` returns `2` for `earth`, and `NIL` for an item that isn't in the list.  `member` is a little different: instead of returning `T`, it returns the tail of the list that starts with the matching element.  Since every non-`nil` value counts as true, you can use it as a yes-or-no question, but you also get the rest of the list for free.

Now look at the last two forms.  `(member "b" '("a" "b" "c"))` returns `NIL`, even though `"b"` is clearly in the list!  By default, `member` and `position` compare items with `eql`, which treats two strings as the same only if they are the very same object---and two strings typed separately are not.  Passing `:test #'equal` tells `member` to compare the contents of the strings instead, and now it finds the match.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-13-first-rest-last/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-15-appending/">Next &raquo;</a><li>
</ul>
