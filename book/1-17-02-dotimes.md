<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">DOTIMES</li>
</ol>

## Exercise 1.17.2

# DOTIMES

`dotimes` is the simplest of the iteration macros.  It binds a variable to the integers from 0 up to, but not including, a *count*, and evaluates its body once for each.  An optional *result form* after the count says what `dotimes` returns; without one, it returns `NIL`.

### In the REPL

```lisp
(dotimes (i 3)
  (format t "Jump ~d~%" i))

(let ((total 0))
  (dotimes (i 5 total)
    (incf total i)))

(dotimes (i 3 i))

(dotimes (i 0 :done)
  (format t "Never printed~%"))

(dotimes (i -2 :done)
  (format t "Never printed~%"))
```

### What You Should See

```lisp
* (dotimes (i 3)
    (format t "Jump ~d~%" i))
Jump 0
Jump 1
Jump 2
NIL

* (let ((total 0))
    (dotimes (i 5 total)
      (incf total i)))
10

* (dotimes (i 3 i))
3

* (dotimes (i 0 :done)
    (format t "Never printed~%"))
:DONE

* (dotimes (i -2 :done)
    (format t "Never printed~%"))
:DONE
```

The first form counts 0, 1 and 2---three times through the body, starting from zero, just like the indices of a vector from Chapter 1.7.  The second adds up the numbers 0 to 4, and uses `total` as its result form, so the loop returns the total instead of `NIL`.

The third form has no body at all, and returns `3`.  When the result form is evaluated, the count variable is no longer bound to the last index; the Standard says it holds the number of times the body was executed---which is the count you gave it.

The last two forms show the boundary.  When the count is zero or negative, the body isn't evaluated at all, but the result form still is, so both return `:DONE`.  The count has to be an integer, too: `dotimes` counts in whole steps, so there's no way to loop two and a half times.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-01-iteration-mapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-03-dolist/">Next &raquo;</a><li>
</ul>
