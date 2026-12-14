<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">MAPCAR</li>
</ol>

## Exercise 1.17.7

# MAPCAR

`mapcar` calls a function on each element of a list and returns a new list of the results.  You've used it since Chapter 1.10, but always with one list.  Give it more lists, and it calls the function with one element from each list at a time, so the function has to take as many arguments as there are lists.

### In the REPL

```lisp
(mapcar #'1+ '(1 2 3))

(mapcar (lambda (year) (- 1993 year)) '(1945 1963 1964 1970))

(mapcar #'+ '(1 2 3) '(10 20 30))

(mapcar #'list '(a b c) '(1 2))

(mapcar #'cons '(jane bartender) '(1945 1970))

(pairlis '(jane bartender) '(1945 1970))

(mapcar #'1+ '())

(mapcar #'1+ 5)
```

### What You Should See

```lisp
* (mapcar #'1+ '(1 2 3))
(2 3 4)

* (mapcar (lambda (year) (- 1993 year)) '(1945 1963 1964 1970))
(48 30 29 23)

* (mapcar #'+ '(1 2 3) '(10 20 30))
(11 22 33)

* (mapcar #'list '(a b c) '(1 2))
((A 1) (B 2))

* (mapcar #'cons '(jane bartender) '(1945 1970))
((JANE . 1945) (BARTENDER . 1970))

* (pairlis '(jane bartender) '(1945 1970))
((BARTENDER . 1970) (JANE . 1945))

* (mapcar #'1+ '())
NIL

* (mapcar #'1+ 5)
;; Error (TYPE-ERROR): The value 5 is not of type LIST
```

The first two forms map over one list, the first with a named function and the second with a lambda expression from Chapter 1.9.  The result is always a fresh list, one result for each element; the list you passed in isn't changed.

With two lists, `mapcar` calls `+` on the first elements of both, then on the second elements, and so on.  When the lists have different lengths, it stops at the end of the shortest, so the `c` in the fourth form is simply never used.

The fifth form pairs two lists into an alist by mapping `cons` over them---a one-line version of the `do` loop from Exercise 1.17.4.  `pairlis`, which you met in Exercise 1.5.5, does the same job, but look at the order of its result: the Standard lets `pairlis` put the new pairs in either order, and SBCL happens to reverse them.  When the order matters, `mapcar` is the one to use.

Mapping over an empty list calls the function zero times and returns `NIL`.  But mapping over something that isn't a list at all is an error, even though `5` is a perfectly good argument for `1+`.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-06-return/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-08-mapc/">Next &raquo;</a><li>
</ul>
