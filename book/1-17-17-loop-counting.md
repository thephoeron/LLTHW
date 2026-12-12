<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">The LOOP Macro: Counting</li>
</ol>

## Exercise 1.17.17

# The LOOP Macro: Counting

`loop` comes in two forms.  The *simple* `loop` is just `loop` followed by ordinary Lisp forms: it evaluates them over and over, forever, until something leaves the loop---usually `return`, since `loop` has an implicit `block nil` like the `do` family.  The *extended* `loop` is the one you've seen in earlier chapters, with its own keywords, called *loop keywords*, that make up *clauses*: `for`, `do`, `collect`, and many more.  This exercise starts with the clauses that count.

### In the REPL

```lisp
(let ((i 0))
  (loop (incf i)
        (when (> i 2)
          (return i))))

(loop for i from 1 to 3
      do (print i))

(loop for i from 0 below 3
      do (print i))

(loop for i from 3 downto 1
      do (print i))

(loop for year from 1945 to 1993 by 16
      do (print year))

(loop as i downfrom 3 above 1
      do (print i))

(loop repeat 2
      do (print 'zombie))

(loop for i from 3 to 1
      do (print i))
```

### What You Should See

```lisp
* (let ((i 0))
    (loop (incf i)
          (when (> i 2)
            (return i))))
3

* (loop for i from 1 to 3
        do (print i))

1 
2 
3 
NIL

* (loop for i from 0 below 3
        do (print i))

0 
1 
2 
NIL

* (loop for i from 3 downto 1
        do (print i))

3 
2 
1 
NIL

* (loop for year from 1945 to 1993 by 16
        do (print year))

1945 
1961 
1977 
1993 
NIL

* (loop as i downfrom 3 above 1
        do (print i))

3 
2 
NIL

* (loop repeat 2
        do (print 'zombie))

ZOMBIE 
ZOMBIE 
NIL

* (loop for i from 3 to 1
        do (print i))
NIL
```

The simple `loop` increments `i` until it's greater than 2, and returns it.  It has no keywords at all: if the first thing in a `loop` is a list, it's a simple loop.

In the extended `loop`, a `for` clause steps a variable, and a `do` clause gives the Lisp forms to evaluate each time.  `from` gives the first value and `to` the last, *inclusive*; `below` stops one short of its limit, the same way `dotimes` does.  `downto` counts down, and `by` gives the step size, which is always a positive number---the direction comes from the other keyword.  `as` is just another way to write `for`, and `downfrom` with `above` counts down from 3 and stops before reaching 1.  `repeat` doesn't need a variable at all.

Look at the last form carefully.  `from 3 to 1` counts *up*, and 3 is already past 1, so the body is never run.  There's no error or warning; the loop just returns `NIL`.  To count down, you have to say so with `downto`, `downfrom` or `above`---a mistake almost everyone makes at least once.

Each of these loops returns `NIL`, because none of them asked for a value.  In the next few exercises, you'll learn the clauses that build one.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-16-apply-or-reduce/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-18-loop-sequences/">Next &raquo;</a><li>
</ul>
