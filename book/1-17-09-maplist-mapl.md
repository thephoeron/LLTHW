<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">MAPLIST and MAPL</li>
</ol>

## Exercise 1.17.9

# MAPLIST and MAPL

`mapcar` and `mapc` call their function on each *element* of a list.  `maplist` and `mapl` call it on each *tail* of the list instead: first the whole list, then its `rest`, then the `rest` of that, and so on---the same chain of `cdr`s you followed by hand in Chapter 1.4.  `maplist` collects the results in a new list, like `mapcar`; `mapl` is for side effects only, and returns its first list, like `mapc`.

### In the REPL

```lisp
(maplist #'identity '(1 2 3))

(maplist #'length '(a b c d))

(maplist (lambda (tail) (apply #'+ tail)) '(1 2 3 4))

(maplist (lambda (tail)
           (when (rest tail)
             (- (second tail) (first tail))))
         '(1945 1963 1964 1970))

(mapl #'print '(a b c))

(maplist #'list '(1 2 3) '(a b))
```

### What You Should See

```lisp
* (maplist #'identity '(1 2 3))
((1 2 3) (2 3) (3))

* (maplist #'length '(a b c d))
(4 3 2 1)

* (maplist (lambda (tail) (apply #'+ tail)) '(1 2 3 4))
(10 9 7 4)

* (maplist (lambda (tail)
             (when (rest tail)
               (- (second tail) (first tail))))
           '(1945 1963 1964 1970))
(18 1 6 NIL)

* (mapl #'print '(a b c))

(A B C) 
(B C) 
(C) 
(A B C)

* (maplist #'list '(1 2 3) '(a b))
(((1 2 3) (A B)) ((2 3) (B)))
```

The first form shows what the function receives: `identity` returns its argument unchanged, so you can see the three tails of `(1 2 3)`.  The second counts their lengths.  The third adds up each tail with `apply`, from Exercise 1.9.6, giving the running totals from the right.

The fourth form uses each tail to look at an element and the one after it, which `mapcar` can't do, since it only ever sees one element at a time.  Here, it works out the number of years between one jump and the next.  The last tail has only one element, so there's no gap to compute, and the function returns `NIL`---which leaves a `NIL` at the end of the result.  You'll see how to get rid of it in the next exercise.

`mapl` prints each tail, and returns the original list.  And `maplist` can take several lists, just like `mapcar`, passing one tail of each, and stopping when the shortest list runs out.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-08-mapc/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-10-mapcan-mapcon/">Next &raquo;</a><li>
</ul>
