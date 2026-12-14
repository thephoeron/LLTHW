<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">MAPCAN and MAPCON</li>
</ol>

## Exercise 1.17.10

# MAPCAN and MAPCON

`mapcan` is like `mapcar`, except that the function must return a list, and instead of collecting those lists into a list of lists, `mapcan` joins them together with `nconc`.  `mapcon` does the same for `maplist`.  That makes them good at filtering: return a list of one element to keep something, or `NIL`---an empty list---to leave it out.

### In the REPL

```lisp
(mapcan (lambda (year)
          (if (< year 1970) (list year) nil))
        '(1945 1963 1964 1970 1985))

(mapcan #'list '(a b c) '(1 2 3))

(mapcon (lambda (tail)
          (when (rest tail)
            (list (- (second tail) (first tail)))))
        '(1945 1963 1964 1970))

(defun tag (year)
  (list year :jump))

(mapcan #'tag '(1945 1970))

(defun bad-tag (year)
  (declare (ignore year))
  '(:jump))

(let ((*print-circle* t))
  (print (mapcan #'bad-tag '(1945 1970)))
  t)
```

### What You Should See

```lisp
* (mapcan (lambda (year)
            (if (< year 1970) (list year) nil))
          '(1945 1963 1964 1970 1985))
(1945 1963 1964)

* (mapcan #'list '(a b c) '(1 2 3))
(A 1 B 2 C 3)

* (mapcon (lambda (tail)
            (when (rest tail)
              (list (- (second tail) (first tail)))))
          '(1945 1963 1964 1970))
(18 1 6)

* (defun tag (year)
    (list year :jump))
TAG

* (mapcan #'tag '(1945 1970))
(1945 :JUMP 1970 :JUMP)

* (defun bad-tag (year)
    (declare (ignore year))
    '(:jump))
BAD-TAG

* (let ((*print-circle* t))
    (print (mapcan #'bad-tag '(1945 1970)))
    t)

#1=(:JUMP . #1#) 
T
```

The first form keeps only the years before 1970.  The function returns `(1945)`, `(1963)` and `(1964)` for those, and `NIL` for the rest, and joining them together leaves just the three years.  The second form interleaves two lists, and the third is the year-gap example from the last exercise, now without the `NIL` at the end.  `tag` returns a two-element list each time, and `mapcan` splices them all into one list.

But `nconc` is a *destructive* function: it joins the lists by changing the last `cdr` of each one to point to the next.  That's safe when the function makes a fresh list every time it's called, as `tag` does with `list`.  `bad-tag` returns the same quoted list every time instead.  The first call's `(:jump)` is joined to the second call's `(:jump)`---which is the very same cons-cell---so the result points back to itself: a circular list, like the ones in Exercise 1.4.17.  With `*print-circle*` bound to `T`, the printer shows the loop with labels; without it, printing the result would never finish.  Worse, the Standard says the consequences of changing a quoted constant are undefined, so on some implementations this could signal an error, or even change your function's code.

The rule is simple: the function you pass to `mapcan` or `mapcon` must return fresh lists, made with `list`, `cons`, `copy-list` and the like, never quoted lists or lists that are shared with other data.  When you can't be sure, use `mapcar` and join the results with `append` instead, which copies.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-09-maplist-mapl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-11-map/">Next &raquo;</a><li>
</ul>
