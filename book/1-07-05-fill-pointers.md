<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">More Arrays: Fill-Pointers</li>
</ol>

## Exercise 1.7.5

# More Arrays: Fill-Pointers

Sometimes you know how many elements a vector might need to hold, but not how many it holds right now: a queue of incoming dispatches, say.  A *fill-pointer* handles this.  Give `make-array` the `:fill-pointer` argument and the vector keeps a count of its active elements; `length` and the printer only see the elements below the fill-pointer, even though the rest of the storage is there.  `vector-push` stores an element at the fill-pointer and moves it up by one, and `vector-pop` moves it down by one and returns the element there.

### In the REPL

```lisp
(defparameter *dispatches* (make-array 3 :fill-pointer 0))

*dispatches*

(length *dispatches*)

(array-total-size *dispatches*)

(vector-push "Ell-Five" *dispatches*)

(vector-push "Winnipeg" *dispatches*)

(vector-push "Vancouver" *dispatches*)

*dispatches*

(vector-push "Botany Bay" *dispatches*)

(vector-pop *dispatches*)

(fill-pointer *dispatches*)

(setf (fill-pointer *dispatches*) 1)

*dispatches*

(fill-pointer (vector 1 2 3))
```

### What You Should See

```lisp
* (defparameter *dispatches* (make-array 3 :fill-pointer 0))
*DISPATCHES*

* *dispatches*
#()

* (length *dispatches*)
0

* (array-total-size *dispatches*)
3

* (vector-push "Ell-Five" *dispatches*)
0

* (vector-push "Winnipeg" *dispatches*)
1

* (vector-push "Vancouver" *dispatches*)
2

* *dispatches*
#("Ell-Five" "Winnipeg" "Vancouver")

* (vector-push "Botany Bay" *dispatches*)
NIL

* (vector-pop *dispatches*)
"Vancouver"

* (fill-pointer *dispatches*)
2

* (setf (fill-pointer *dispatches*) 1)
1

* *dispatches*
#("Ell-Five")

* (fill-pointer (vector 1 2 3))
;; Error (TYPE-ERROR): #(1 2 3) is not an array with a fill pointer.
```

`*dispatches*` has room for three elements but starts with a fill-pointer of 0, so it prints as an empty vector and has a length of 0, while `array-total-size` still counts all three places.  Each `vector-push` returns the index where it stored its element.  When the vector is full, `vector-push` returns `nil` and changes nothing, so `"Botany Bay"` is simply not added.  That's your cue to check the result, or to use the adjustable vectors of the next exercise.

`vector-pop` gave back `"Vancouver"`, the last active element.  You can also set the fill-pointer directly with `setf`: setting it to 1 leaves only `"Ell-Five"` active.

Only a vector made with a fill-pointer has one.  The Standard says `fill-pointer` should signal a `type-error` for any other vector, and SBCL does.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-04-dimensions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-06-adjustable/">Next &raquo;</a><li>
</ul>
