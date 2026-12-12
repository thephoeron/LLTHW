<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP over Lists, Vectors, and Strings</li>
</ol>

## Exercise 1.17.18

# LOOP over Lists, Vectors, and Strings

`for` clauses can do more than count.  `for ... in` steps through the elements of a list, like `mapcar`, and `for ... on` steps through its tails, like `maplist`.  `for ... across` steps through the elements of a vector or a string.  And `for ... = ... then ...` sets a variable to one form at the start, and to another every time after that, like a variable in `do`.

### In the REPL

```lisp
(loop for name in '(jane bartender pops-place)
      do (print name))

(loop for tail on '(a b c)
      do (print tail))

(loop for c across "Jane"
      do (print c))

(loop for x in '(a b c d e) by #'cddr
      do (print x))

(loop for year = 1945 then (+ year 25)
      repeat 3
      do (print year))

(loop for (name . year) in '((jane . 1945) (bartender . 1970))
      do (format t "~a: ~a~%" name year))

(loop for name in '(jane bartender pops-place)
      for i from 1
      do (format t "~d. ~a~%" i name))
```

### What You Should See

```lisp
* (loop for name in '(jane bartender pops-place)
        do (print name))

JANE 
BARTENDER 
POPS-PLACE 
NIL

* (loop for tail on '(a b c)
        do (print tail))

(A B C) 
(B C) 
(C) 
NIL

* (loop for c across "Jane"
        do (print c))

#\J 
#\a 
#\n 
#\e 
NIL

* (loop for x in '(a b c d e) by #'cddr
        do (print x))

A 
C 
E 
NIL

* (loop for year = 1945 then (+ year 25)
        repeat 3
        do (print year))

1945 
1970 
1995 
NIL

* (loop for (name . year) in '((jane . 1945) (bartender . 1970))
        do (format t "~a: ~a~%" name year))
JANE: 1945
BARTENDER: 1970
NIL

* (loop for name in '(jane bartender pops-place)
        for i from 1
        do (format t "~d. ~a~%" i name))
1. JANE
2. BARTENDER
3. POPS-PLACE
NIL
```

The first three forms walk through a list, the tails of a list, and the characters of a string.  `by` works with `in` and `on`, too, but here it takes a function that steps down the list instead of a number; with `#'cddr`, the loop skips every second element.

The `= ... then` form starts `year` at 1945, and adds 25 every time after that.  It has no end of its own, so a `repeat` clause stops it after three times.

A `for` clause can also *destructure* what it gets, by giving a pattern of variables instead of just one.  Each element of the alist is a pair, and the pattern `(name . year)` binds `name` to its `car` and `year` to its `cdr`.  It works the same way as `destructuring-bind`, which you saw in Exercise 1.9.15, except that a part of the pattern with no element to match is simply bound to `NIL`.

When a `loop` has several `for` clauses, they step together, and the loop ends as soon as any one of them runs out.  The `for i from 1` clause would count forever, but the list has only three names, so the loop stops after three.

Each kind of `for` clause expects its own kind of sequence.  `across` only works with vectors and strings: try `(loop for c across '(a b c) do (print c))`, and you'll get a type error, though SBCL's message is long, and full of the code that `loop` expanded into.  `in` and `on` only work with lists, in the same way.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-17-loop-counting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-19-loop-accumulation/">Next &raquo;</a><li>
</ul>
