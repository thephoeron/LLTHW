<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Variable Binding and Setting</li>
</ol>

## Exercise 1.17.9

# Variable Binding and Setting

Not every variable in an iteration is stepped.  `with` binds a variable once, before the iteration starts, as `loop`'s `with` does.  Iterate binds its `with` variables one after the other, the way `let*` does in Chapter 1.8, so each one can use the ones before it.  And Iterate has three small tools for a job you'll meet again and again: doing something different the first time around.

### In the REPL

```lisp
(iter (with greeting = "Water brother")
      (with size = (length greeting))
      (for name in '("Mike" "Jill"))
      (collect (list size (concatenate 'string greeting ", " name))))

(with-output-to-string (out)
  (iter (for name in '("Mike" "Jill" "Ben"))
        (unless (first-iteration-p)
          (write-string ", " out))
        (write-string name out)))

(iter (for name in '(mike jill ben))
      (if-first-time
        (collect (list :first name))
        (collect name)))

(iter (for name in '(duke mike jill ben))
      (when (member name '(mike jill ben))
        (collect (list name (first-iteration-p) (first-time-p)))))
```

### What You Should See

```lisp
* (iter (with greeting = "Water brother")
        (with size = (length greeting))
        (for name in '("Mike" "Jill"))
        (collect (list size (concatenate 'string greeting ", " name))))
((13 "Water brother, Mike") (13 "Water brother, Jill"))

* (with-output-to-string (out)
    (iter (for name in '("Mike" "Jill" "Ben"))
          (unless (first-iteration-p)
            (write-string ", " out))
          (write-string name out)))
"Mike, Jill, Ben"

* (iter (for name in '(mike jill ben))
        (if-first-time
          (collect (list :first name))
          (collect name)))
((:FIRST MIKE) JILL BEN)

* (iter (for name in '(duke mike jill ben))
        (when (member name '(mike jill ben))
          (collect (list name (first-iteration-p) (first-time-p)))))
((MIKE NIL T) (JILL NIL NIL) (BEN NIL NIL))
```

In the first form, `size` is bound after `greeting`, so its initial value can use `greeting`'s.  Both are bound once, before the first iteration, and keep their values unless your code changes them with `setf`.  If you need a variable that gets a fresh value on every iteration, use `for ... =` from Exercise 1.17.5 instead.

The second form shows the most common reason to treat the first iteration differently: putting separators *between* items, but not before the first one.  `first-iteration-p` is true on the first iteration and false on every one after it.  `with-output-to-string`, from Chapter 1.2, collects everything written to `out` into a string.

`if-first-time` is a shorthand for the same kind of choice.  It takes two forms: the first is evaluated the first time the `if-first-time` is reached, and the second every time after that.

The last form shows a subtle difference between two predicates that look the same.  `first-iteration-p` asks whether this is the first iteration of the whole `iter`.  `first-time-p` asks whether this is the first time *this particular* `first-time-p` form has been evaluated.  Inside the `when`, they disagree: the first iteration was for `DUKE`, who isn't one of Mike's water brothers, so by the time `MIKE` comes along, `first-iteration-p` is already false, but the `first-time-p` inside the `when` is being evaluated for the first time, so it's true.  `if-first-time` works the same way as `first-time-p`: it counts the times it's reached, not the iterations.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-08-previous/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-10-destructuring/">Next &raquo;</a><li>
</ul>
