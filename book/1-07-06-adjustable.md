<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">More Arrays: Adjustable Arrays</li>
</ol>

## Exercise 1.7.6

# More Arrays: Adjustable Arrays

A vector with a fill-pointer can only grow as far as its storage allows.  To let it grow beyond that, make it *adjustable* as well, by passing `:adjustable t` to `make-array`.  Then `vector-push-extend` works like `vector-push`, except that when the vector is full, it makes more room instead of giving up.  To change an array's size yourself, use `adjust-array`.

### In the REPL

```lisp
(defparameter *raiders* (make-array 2 :fill-pointer 0 :adjustable t))

(vector-push-extend "Rachel" *raiders*)

(vector-push-extend "Friday" *raiders*)

(vector-push-extend "Hannah Jensen" *raiders*)

*raiders*

(array-total-size *raiders*)

(adjustable-array-p *raiders*)

(defparameter *roster* (make-array 2 :initial-contents '("Ian" "Janet") :adjustable t))

(adjust-array *roster* 4 :initial-element "vacant")

*roster*

(adjust-array *roster* 1)

(vector-push-extend "Boss" (vector "Ian" "Janet"))
```

### What You Should See

```lisp
* (defparameter *raiders* (make-array 2 :fill-pointer 0 :adjustable t))
*RAIDERS*

* (vector-push-extend "Rachel" *raiders*)
0

* (vector-push-extend "Friday" *raiders*)
1

* (vector-push-extend "Hannah Jensen" *raiders*)
2

* *raiders*
#("Rachel" "Friday" "Hannah Jensen")

* (array-total-size *raiders*)
4

* (adjustable-array-p *raiders*)
T

* (defparameter *roster* (make-array 2 :initial-contents '("Ian" "Janet") :adjustable t))
*ROSTER*

* (adjust-array *roster* 4 :initial-element "vacant")
#("Ian" "Janet" "vacant" "vacant")

* *roster*
#("Ian" "Janet" "vacant" "vacant")

* (adjust-array *roster* 1)
#("Ian")

* (vector-push-extend "Boss" (vector "Ian" "Janet"))
;; Error (ERROR): #("Ian" "Janet") is not an array with a fill pointer.
```

`*raiders*` starts with room for two, but the third `vector-push-extend` grows it, and `array-total-size` shows that it now has room for four.  How much room it adds is up to the implementation, so your total size may differ; you can pass a third argument to ask for at least that many more places.

`adjust-array` grows `*roster*` to four elements, filling the new places with the `:initial-element`, and then shrinks it to one; elements that are still in bounds keep their values.  Because `*roster*` is adjustable, `adjust-array` changes it in place, and every reference to `*roster*` sees the new size.  For an array that isn't adjustable, `adjust-array` may return a new array instead and leave the original unchanged, so always use its return value.

`vector-push-extend` needs a fill-pointer to know where to push, so it fails on a vector without one; the Standard says it signals an `error`.

There's one portability trap here.  The Standard lets an implementation make an array adjustable even when you didn't ask for it, and SBCL makes every vector with a fill-pointer adjustable, so `vector-push-extend` would grow the vector of Exercise 1.7.5 too.  The Standard says `vector-push-extend` signals an error when it has to extend a vector that isn't adjustable, so other implementations may refuse.  Ask for `:adjustable t` whenever you mean to grow a vector.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-05-fill-pointers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-07-simple-vectors/">Next &raquo;</a><li>
</ul>
