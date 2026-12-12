<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">Iteration and Mapping: Three Ways to Do the Same Thing</li>
</ol>

## Exercise 1.17.1

# Iteration and Mapping: Three Ways to Do the Same Thing

You've been repeating yourself in Lisp for a while now.  You wrote your first `dolist` in Exercise 1.1.8, counted with `dotimes` in Chapter 1.7, and called `mapcar` on lists of values in Chapters 1.10 and 1.11.  You learned `apply` in Exercise 1.9.6, which ended by pointing you to `reduce` for adding up long lists.  This chapter gathers them all together and fills in the rest.

To start, here is one small job done three ways: printing each year in a list along with its position in the list.  The first uses `dolist`, the second `mapc`, a mapping function you'll meet properly in Exercise 1.17.8, and the third the `loop` macro.

### In the REPL

```lisp
(defparameter *jumps* '(1945 1963 1964 1970 1985 1993))

(let ((i 0))
  (dolist (year *jumps*)
    (format t "~d: ~d~%" i year)
    (incf i)))

(let ((i 0))
  (mapc (lambda (year)
          (format t "~d: ~d~%" i year)
          (incf i))
        *jumps*))

(loop for year in *jumps*
      for i from 0
      do (format t "~d: ~d~%" i year))
```

### What You Should See

```lisp
* (defparameter *jumps* '(1945 1963 1964 1970 1985 1993))
*JUMPS*

* (let ((i 0))
    (dolist (year *jumps*)
      (format t "~d: ~d~%" i year)
      (incf i)))
0: 1945
1: 1963
2: 1964
3: 1970
4: 1985
5: 1993
NIL

* (let ((i 0))
    (mapc (lambda (year)
            (format t "~d: ~d~%" i year)
            (incf i))
          *jumps*))
0: 1945
1: 1963
2: 1964
3: 1970
4: 1985
5: 1993
(1945 1963 1964 1970 1985 1993)

* (loop for year in *jumps*
        for i from 0
        do (format t "~d: ~d~%" i year))
0: 1945
1: 1963
2: 1964
3: 1970
4: 1985
5: 1993
NIL
```

All three print the same six lines, but each one says it differently.  `dolist` is a macro that binds `year` to each element in turn and evaluates its body; you have to keep count of the position yourself, with `incf` from Exercise 1.8.13.  `mapc` is a function, so instead of a body it takes a function---here, a lambda expression, from Chapter 1.9---and calls it on each element.  `loop` keeps the count for you, in a second `for` clause.

Did you notice the return values?  `dolist` and `loop` both return `NIL`, because you didn't ask them for anything else.  `mapc` returns the list it was given.  None of these three forms was written for its value: they're all run for their *side effects*, the printing.  Later in the chapter you'll see the versions of each that build a result instead, and that's where the three families really begin to differ.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-00-map-loop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-02-dotimes/">Next &raquo;</a><li>
</ul>
