<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">MAP-INTO</li>
</ol>

## Exercise 1.17.12

# MAP-INTO

`map-into` is `map` for a sequence you already have.  Instead of making a new sequence for the results, it stores them in its first argument, replacing the elements that were there, and returns it.  In Exercise 1.7.13, you used it to fill an octet vector with character codes.  This exercise looks at what happens when the sequences have different lengths.

### In the REPL

```lisp
(defparameter *ages* (list nil nil nil))

(map-into *ages* (lambda (year) (- 1970 year)) '(1945 1963 1964))

*ages*

(map-into (make-array 5 :initial-element 0) #'1+ '(10 20))

(map-into (list 1 2) #'+ '(10 20 30) '(1 2 3))

(map-into (make-list 3) (lambda () 'zombie))

(let ((v (make-array 5 :fill-pointer 0 :initial-element 0)))
  (map-into v #'identity '(a b c))
  (list v (fill-pointer v)))
```

### What You Should See

```lisp
* (defparameter *ages* (list nil nil nil))
*AGES*

* (map-into *ages* (lambda (year) (- 1970 year)) '(1945 1963 1964))
(25 7 6)

* *ages*
(25 7 6)

* (map-into (make-array 5 :initial-element 0) #'1+ '(10 20))
#(11 21 0 0 0)

* (map-into (list 1 2) #'+ '(10 20 30) '(1 2 3))
(11 22)

* (map-into (make-list 3) (lambda () 'zombie))
(ZOMBIE ZOMBIE ZOMBIE)

* (let ((v (make-array 5 :fill-pointer 0 :initial-element 0)))
    (map-into v #'identity '(a b c))
    (list v (fill-pointer v)))
(#(A B C) 3)
```

`*ages*` starts as a list of three `NIL`s, and `map-into` replaces them with the number of years from each year in the second list to 1970.  Since it changes the list itself, `*ages*` holds the new values afterwards.  Note that `*ages*` was made with `list`, not quoted: as you learned in the last exercise, you shouldn't change a quoted constant.

`map-into` stops at the end of the shortest sequence, and the sequence it's filling counts, too.  In the fourth form, there are only two numbers to map over, so only the first two elements of the vector are replaced, and the other three keep their zeros.  In the fifth, the destination list has only two elements, so only two results are stored, even though both source lists have three.

The function can take no arguments at all, if you give `map-into` no sequences to map over; then it's called once for each element of the destination.  That's a handy way to fill a sequence with fresh objects.

The last form uses a vector with a fill pointer, from Exercise 1.7.5.  `map-into` ignores the fill pointer when it decides how many elements to fill, so it fills three of the five, and then it sets the fill pointer to 3, the number of results it stored.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-11-map/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-13-mapping-predicates/">Next &raquo;</a><li>
</ul>
