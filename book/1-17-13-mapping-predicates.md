<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">Mapping Predicates: EVERY, SOME, NOTANY and NOTEVERY</li>
</ol>

## Exercise 1.17.13

# Mapping Predicates: EVERY, SOME, NOTANY and NOTEVERY

Four functions map a predicate over one or more sequences to answer a yes-or-no question about the elements as a whole.  `every` asks whether the predicate is true for every element, and `some` whether it's true for at least one.  `notany` and `notevery` are their opposites: true when the predicate is true for no element, and when it's false for at least one.  All four stop as soon as they know the answer.

### In the REPL

```lisp
(every #'evenp '(2 4 6))

(every #'evenp '(2 3 4))

(some (lambda (year) (and (> year 1964) year)) '(1945 1963 1970 1985))

(some #'digit-char-p "Jane, 1945")

(notany #'minusp '(1945 1970))

(notevery #'symbolp '(jane bartender 1970))

(every #'< '(1 2 3) '(2 3 4))

(every #'evenp '())

(some #'evenp '())
```

### What You Should See

```lisp
* (every #'evenp '(2 4 6))
T

* (every #'evenp '(2 3 4))
NIL

* (some (lambda (year) (and (> year 1964) year)) '(1945 1963 1970 1985))
1970

* (some #'digit-char-p "Jane, 1945")
1

* (notany #'minusp '(1945 1970))
T

* (notevery #'symbolp '(jane bartender 1970))
T

* (every #'< '(1 2 3) '(2 3 4))
T

* (every #'evenp '())
T

* (some #'evenp '())
NIL
```

The first two forms test whether all the numbers are even.  `every` stops at the first element that fails, so in the second form it never looks at the `4`.

`some` returns more than just true or false: it returns the first true value the predicate gave it, so a predicate can find something and hand it back in one step.  The lambda expression returns the year itself when it's after 1964, and `some` returns `1970`.  `digit-char-p`, from Exercise 1.15.2, returns the *weight* of a digit character---the number it stands for---or `NIL` if it isn't a digit, so the next form finds the first digit in the string and returns `1`.  This is the generalized boolean from Exercise 1.15.1 at work.  The other three functions only promise a true value, which in practice is `T`.

`notany` is true here because no year is negative, and `notevery` because `1970` isn't a symbol.  With more than one sequence, the predicate gets one element from each, so the second-last form checks that each number in the first list is less than the one in the same position in the second.

The last two forms show the edge case.  When there are no elements, every one of them---all zero of them---passes the test, so `every` returns `T`; and since there is no element that passes, `some` returns `NIL`.  That's the same rule logicians use, and it makes `every` a safe way to check a list that might be empty.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-12-map-into/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-14-apply/">Next &raquo;</a><li>
</ul>
