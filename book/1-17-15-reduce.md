<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">REDUCE</li>
</ol>

## Exercise 1.17.15

# REDUCE

`reduce` combines the elements of a sequence using a function of two arguments.  It calls the function on the first two elements, then on that result and the third element, and so on, until there's only one value left.  It works on any sequence, and takes several keyword arguments to control what it does.

### In the REPL

```lisp
(reduce #'+ '(1 2 3 4))

(reduce #'max '(1945 1963 1993 1970))

(reduce #'list '(1 2 3 4))

(reduce #'list '(1 2 3 4) :from-end t)

(reduce #'list '(1 2 3 4) :initial-value 0)

(reduce #'+ '((jane . 1945) (bartender . 1970)) :key #'cdr)

(reduce #'+ #(1 2 3 4 5) :start 1 :end 3)

(reduce #'list '(5))

(reduce #'+ '())

(reduce #'max '())
```

### What You Should See

```lisp
* (reduce #'+ '(1 2 3 4))
10

* (reduce #'max '(1945 1963 1993 1970))
1993

* (reduce #'list '(1 2 3 4))
(((1 2) 3) 4)

* (reduce #'list '(1 2 3 4) :from-end t)
(1 (2 (3 4)))

* (reduce #'list '(1 2 3 4) :initial-value 0)
((((0 1) 2) 3) 4)

* (reduce #'+ '((jane . 1945) (bartender . 1970)) :key #'cdr)
3915

* (reduce #'+ #(1 2 3 4 5) :start 1 :end 3)
5

* (reduce #'list '(5))
5

* (reduce #'+ '())
0

* (reduce #'max '())
;; Error (PROGRAM-ERROR): invalid number of arguments: 0
```

The first two forms add up a list and find its largest element.  Reducing with `list` shows you the order of the calls: `(list 1 2)` first, then `(list (1 2) 3)`, then `(list ((1 2) 3) 4)`.  `reduce` *associates to the left*.  With `:from-end t`, it starts from the other end and associates to the right instead.  For `+` and `max` it makes no difference, but for a function like `list`, `-` or `expt`, it does.

`:initial-value` gives `reduce` a value to start with, as if it were placed in front of the sequence.  `:key` gives it a function to call on each element first, so the next form adds up the `cdr`s of an alist without having to collect them in a list of their own.  `:start` and `:end` restrict it to part of the sequence, using the same zero-based positions as `subseq` from Chapter 1.3; here, it adds the elements at positions 1 and 2.

The last three forms are the edge cases, and the Standard covers each one.  With one element and no initial value, `reduce` returns the element without calling the function at all.  With no elements and no initial value, it calls the function with *no* arguments, and returns whatever that returns: `(+)` is `0`, so adding up an empty list is fine.  But `max` can't be called without arguments, so the last form is an error.  If the sequence you're reducing might be empty, give `reduce` an `:initial-value`.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-14-apply/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-16-apply-or-reduce/">Next &raquo;</a><li>
</ul>
