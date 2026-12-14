<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-07-00-arrays-vectors/">Arrays and Vectors</a></li>
  <li class="active">Concatenating Sequences, Revisited</li>
</ol>

## Exercise 1.7.10

# Concatenating Sequences, Revisited

Exercise 1.3.9 showed you `concatenate` joining strings, and its last form hinted at more: the first argument is the type of sequence you want back, and the sequences you join can be of any kind.  Now that you know vectors, you can use it to its full extent.  When you would rather copy elements into a sequence you already have, use `replace`, which overwrites part of one sequence with the elements of another.

### In the REPL

```lisp
(defparameter *north* (vector "Winnipeg" "Vancouver"))

(defparameter *south* (vector "Vicksburg" "San Jose"))

(concatenate 'vector *north* *south*)

(concatenate 'list *north* '("Botany Bay"))

(concatenate 'vector "Ian" '(#\& #\J))

(concatenate 'string "Ian" '(#\& #\J))

(defparameter *itinerary* (make-array 5 :initial-element "?"))

(replace *itinerary* *north*)

(replace *itinerary* *south* :start1 2)

*itinerary*

(concatenate 'string "Friday" *north*)
```

### What You Should See

```lisp
* (defparameter *north* (vector "Winnipeg" "Vancouver"))
*NORTH*

* (defparameter *south* (vector "Vicksburg" "San Jose"))
*SOUTH*

* (concatenate 'vector *north* *south*)
#("Winnipeg" "Vancouver" "Vicksburg" "San Jose")

* (concatenate 'list *north* '("Botany Bay"))
("Winnipeg" "Vancouver" "Botany Bay")

* (concatenate 'vector "Ian" '(#\& #\J))
#(#\I #\a #\n #\& #\J)

* (concatenate 'string "Ian" '(#\& #\J))
"Ian&J"

* (defparameter *itinerary* (make-array 5 :initial-element "?"))
*ITINERARY*

* (replace *itinerary* *north*)
#("Winnipeg" "Vancouver" "?" "?" "?")

* (replace *itinerary* *south* :start1 2)
#("Winnipeg" "Vancouver" "Vicksburg" "San Jose" "?")

* *itinerary*
#("Winnipeg" "Vancouver" "Vicksburg" "San Jose" "?")

* (concatenate 'string "Friday" *north*)
;; Error (TYPE-ERROR): The value "Winnipeg" is not of type CHARACTER
```

`concatenate` joins `*north*` and `*south*` into a new vector, but it can just as easily join a vector and a list into a list---the result type decides, not the arguments.  Joining a string and a list of characters gives a vector of characters when you ask for `'vector`, and a string when you ask for `'string`.

`replace` copies the elements of its second argument into its first, starting at the index given by `:start1`, and returns the first sequence.  Unlike `concatenate`, it creates nothing new: `*itinerary*` itself has changed.  It stops when either sequence runs out, so it never makes the target longer.

The result type also has to suit the elements.  A string can only hold characters, so joining `"Friday"` with a vector of strings into a string fails, and SBCL signals an error.

<ul class="pager">
  <li class="previous"><a href="/book/1-07-09-splitting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-07-11-matrices/">Next &raquo;</a><li>
</ul>
