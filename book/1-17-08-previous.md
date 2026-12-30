<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">No Parallel Stepping: Using PREVIOUS</li>
</ol>

## Exercise 1.17.8

# No Parallel Stepping: Using PREVIOUS

In Exercise 1.16.21 you saw that `loop` can step variables *in parallel*, with `and` between its `for` clauses, so that each new value is computed from the old values of all of them.  Iterate deliberately has no way to do that.  Its manual argues that if your code depends on the difference between sequential and parallel stepping, you're probably doing something obscure, and that the most common reason for wanting it, remembering a variable's value from the last iteration, doesn't need parallel stepping at all.  For that, Iterate has `for ... previous`.

### In the REPL

```lisp
(iter (for name in '(oscar star rufo))
      (for before previous name)
      (collect (list before name)))

(iter (for name in '(oscar star rufo))
      (for before previous name initially :nobody)
      (collect (list before name)))

(loop for x = 0 then y
      and y = 1 then (+ x y)
      repeat 6
      collect x)

(iter (repeat 6)
      (for x initially 0 then y)
      (for y initially 1 then (+ x y))
      (collect x))

(iter (repeat 6)
      (for (x y) initially '(0 1) then (list y (+ x y)))
      (collect x))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star rufo))
        (for before previous name)
        (collect (list before name)))
((NIL OSCAR) (OSCAR STAR) (STAR RUFO))

* (iter (for name in '(oscar star rufo))
        (for before previous name initially :nobody)
        (collect (list before name)))
((:NOBODY OSCAR) (OSCAR STAR) (STAR RUFO))

* (loop for x = 0 then y
        and y = 1 then (+ x y)
        repeat 6
        collect x)
(0 1 1 2 3 5)

* (iter (repeat 6)
        (for x initially 0 then y)
        (for y initially 1 then (+ x y))
        (collect x))
(0 1 2 4 8 16)

* (iter (repeat 6)
        (for (x y) initially '(0 1) then (list y (+ x y)))
        (collect x))
(0 1 1 2 3 5)
```

`for before previous name` gives `before` the value `name` had on the last iteration.  On the first iteration there was no last time, so `before` is `NIL`, unless you give it a value of your own with `initially`, as in the second form.

The next three forms are the Fibonacci sequence from Exercise 1.16.21.  The `loop` version steps `x` and `y` in parallel, so the new `y` is computed from the old `x`, and you get 0, 1, 1, 2, 3, 5.  The first `iter` version is the same code without the `and`, and Iterate steps the variables one after the other: by the time it computes the new `y`, `x` already has its new value, which is the old `y`.  So `y` doubles every time, and so does `x`.  That's exactly the `do*` result from Exercise 1.16.5.

The last form is one Iterate way to get the parallel result back.  It steps a single variable, a list of both numbers, and *destructures* it into `x` and `y`, which you'll learn more about in Exercise 1.17.10.  Because the whole list is computed from the old values at once, the effect is the same as parallel stepping.

If you're used to `loop`, one mistake is easy to make: writing `and` between two Iterate clauses.  Iterate doesn't know the word, so it treats `and` as an ordinary Lisp form between the clauses: a reference to a variable named `and`, which doesn't exist.  SBCL warns about an undefined variable `AND` when it compiles the form, and then runs it anyway, because the stray reference's value is never used and its compiler leaves it out; another implementation might signal an `UNBOUND-VARIABLE` error instead.  Either way, you don't get parallel stepping, only the warning.  If you see a warning about a variable named `AND` in an `iter`, now you know why.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-07-generators/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-09-binding-setting/">Next &raquo;</a><li>
</ul>
