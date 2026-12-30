<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Generalized Drivers</li>
</ol>

## Exercise 1.17.5

# Generalized Drivers

Not every iteration steps through numbers or a sequence.  For everything else, Iterate has three *generalized* drivers, which give a variable whatever value a Lisp expression returns.  `for ... initially ... then ...` gives the variable one value on the first iteration and steps it with another expression after that.  `for ... =` evaluates its expression again on every iteration.  And `for ... next` steps the variable to whatever its expression returns, and leaves it to you to say when to stop.

### In the REPL

```lisp
(iter (for x initially 1 then (* x 2))
      (repeat 5)
      (collect x))

(iter (for name in '(oscar star rufo))
      (for size = (length (string name)))
      (collect size))

(let ((guests (list 'oscar 'star 'rufo)))
  (iter (for name next (if guests (pop guests) (terminate)))
        (collect name)))

(iter (for x = 1 then (* x 2))
      (repeat 5)
      (collect x))
```

### What You Should See

```lisp
* (iter (for x initially 1 then (* x 2))
        (repeat 5)
        (collect x))
(1 2 4 8 16)

* (iter (for name in '(oscar star rufo))
        (for size = (length (string name)))
        (collect size))
(5 4 4)

* (let ((guests (list 'oscar 'star 'rufo)))
    (iter (for name next (if guests (pop guests) (terminate)))
          (collect name)))
(OSCAR STAR RUFO)

* (iter (for x = 1 then (* x 2))
        (repeat 5)
        (collect x))
;; Error (SIMPLE-ERROR): Iterate, in (FOR X = 1 THEN (* X 2)): Unknown keyword THEN
```

The first form doubles a number five times.  `initially` gives `x` its value for the first iteration, and the `then` expression, which can use the old value of `x`, gives it the next one each time after that.  The second form has a driver you've already used in Exercise 1.17.2: `for ... =` doesn't step anything by itself, it just evaluates its expression on every iteration and sets the variable to the result, so `size` always goes with the current `name`.  The `in` driver is the one that ends the iteration.

`for ... next` is the most general driver of all.  Each time around, it sets `name` to whatever its expression returns.  It has no idea when to stop, so the expression has to tell it, by calling `terminate`, which ends the `iter` as if a driver had run out of values.  Here the expression pops names off a list of guests, as you learned to with `pop` in Chapter 1.4, until the list is empty.  You'll use `next` and `terminate` again in Exercise 1.17.22, to write drivers of your own.

The last form is the counterexample, and it's one you'll write sooner or later if you've been using `loop`.  `loop`'s `for x = 1 then (* x 2)` from Exercise 1.16.18 looks like it should work in Iterate, too, but it doesn't: in Iterate, `for ... =` takes one expression and nothing more, and the word for the first value is `initially`, not `=`.  Iterate notices the stray `then` while it expands the form, and signals an error that tells you which clause it didn't understand.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-04-sequence-drivers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-06-driver-placement/">Next &raquo;</a><li>
</ul>
