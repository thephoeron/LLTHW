<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Numerical Drivers</li>
</ol>

## Exercise 1.17.3

# Numerical Drivers

A clause that gives a variable a new value on each iteration, and ends the iteration when it runs out of values, is called a *driver*.  Most drivers start with `for`.  The numerical drivers count, with the same words as `loop`'s counting clauses from Exercise 1.16.17: `from`, `to`, `below`, `downfrom`, `downto` and `by`.  Iterate also has `repeat`, which runs the body a fixed number of times without a variable at all.

### In the REPL

```lisp
(iter (for i from 1 to 5)
      (collect i))

(iter (for i below 5)
      (collect i))

(iter (for i from 0 below 10 by 4)
      (collect i))

(iter (for i from 10 downto 0 by 3)
      (collect i))

(iter (for i from 5 to 1)
      (collect i))

(iter (repeat 3)
      (collect 'nevia))

(iter (for i from 1)
      (for name in '(oscar star rufo))
      (collect (list i name)))
```

### What You Should See

```lisp
* (iter (for i from 1 to 5)
        (collect i))
(1 2 3 4 5)

* (iter (for i below 5)
        (collect i))
(0 1 2 3 4)

* (iter (for i from 0 below 10 by 4)
        (collect i))
(0 4 8)

* (iter (for i from 10 downto 0 by 3)
        (collect i))
(10 7 4 1)

* (iter (for i from 5 to 1)
        (collect i))
NIL

* (iter (repeat 3)
        (collect 'nevia))
(NEVIA NEVIA NEVIA)

* (iter (for i from 1)
        (for name in '(oscar star rufo))
        (collect (list i name)))
((1 OSCAR) (2 STAR) (3 RUFO))
```

`from` gives the first value, which is 0 if you leave it out, and `to` gives the last one; `below` stops one short of its limit, like `dotimes` in Exercise 1.16.2, and `above` does the same when you count down.  `upfrom` is another way to write `from`.  `by` sets the step, and Iterate's manual says it should always be a positive number, even when you count down: the direction comes from `downto`, `above` or `downfrom`, not from the sign of the step.

The fifth form is the counterexample.  Counting `from 5 to 1` doesn't count down; it counts up from 5, finds that 5 is already past the limit, and stops before the first iteration, so nothing is collected.  To count down, you have to say so with `downto`, as in the fourth form, or `downfrom`.

The last form has a counting driver with no upper limit at all.  That's fine as long as something else ends the iteration, and here the second driver does: when the list of names runs out, the whole `iter` stops, and the count stops with it.  Every driver in an `iter` can end it, so the iteration runs only as long as the shortest one.  It's a handy way to number the items of a list as you go.

`repeat` is the simplest driver of all.  Use it when you need to do something a number of times, and don't need to know which time it is.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-02-iterate-vs-loop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-04-sequence-drivers/">Next &raquo;</a><li>
</ul>
