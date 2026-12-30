<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Iterate and LOOP, Side by Side</li>
</ol>

## Exercise 1.17.2

# Iterate and LOOP, Side by Side

The quickest way to see what Iterate changes is to take a few `loop`s like the ones you wrote in Chapter 1.16 and write them again with `iter`.  Each pair below does the same job.

### In the REPL

```lisp
(loop for name in '(oscar star rufo)
      collect (string-capitalize name))

(iter (for name in '(oscar star rufo))
      (collect (string-capitalize name)))

(loop for name in '(oscar star rufo jocko)
      when (> (length (string name)) 4)
        collect name)

(iter (for name in '(oscar star rufo jocko))
      (when (> (length (string name)) 4)
        (collect name)))

(loop for name in '(oscar star rufo)
      when (position #\A (string name))
        collect it)

(iter (for name in '(oscar star rufo))
      (for place = (position #\A (string name)))
      (when place
        (collect place)))

(loop for name in '(oscar star rufo)
      when (eq name 'star)
        return name)

(iter (for name in '(oscar star rufo))
      (when (eq name 'star)
        (return name)))
```

### What You Should See

```lisp
* (loop for name in '(oscar star rufo)
        collect (string-capitalize name))
("Oscar" "Star" "Rufo")

* (iter (for name in '(oscar star rufo))
        (collect (string-capitalize name)))
("Oscar" "Star" "Rufo")

* (loop for name in '(oscar star rufo jocko)
        when (> (length (string name)) 4)
          collect name)
(OSCAR JOCKO)

* (iter (for name in '(oscar star rufo jocko))
        (when (> (length (string name)) 4)
          (collect name)))
(OSCAR JOCKO)

* (loop for name in '(oscar star rufo)
        when (position #\A (string name))
          collect it)
(3 2)

* (iter (for name in '(oscar star rufo))
        (for place = (position #\A (string name)))
        (when place
          (collect place)))
(3 2)

* (loop for name in '(oscar star rufo)
        when (eq name 'star)
          return name)
STAR

* (iter (for name in '(oscar star rufo))
        (when (eq name 'star)
          (return name)))
STAR
```

In the first pair, the clauses are the same words, `for ... in` and `collect`, but in `iter` each one is a list of its own.  You can see where every clause begins and ends, and so can your editor, which indents an `iter` like any other Lisp form.

The second pair shows the bigger change.  `loop` has its own conditional clause, `when`, with its own rules for what comes after it, which you learned in Exercise 1.16.20.  Iterate doesn't need one: the `when` in the `iter` form is the ordinary `when` macro from Chapter 1.13, with a `collect` clause inside it.  Iterate looks inside every form in its body, so a clause works at any depth, inside a `when`, a `let` or a `progn`.  Every form that isn't an Iterate clause keeps its usual meaning.

The third pair uses `loop`'s `it`, which stands for the value of the last `when` test.  Iterate has no `it`, so you give the value a name of your own with `for ... =`, which you'll learn more about in Exercise 1.17.5.  The last pair shows that Iterate doesn't need a `return` clause, either: the ordinary `return` from Exercise 1.16.6 works, because `iter` wraps its body in a `block` named `NIL`, just as `loop` does.

So far, every `iter` form has been a little longer than its `loop`, and that's typical for small jobs.  What you get for the extra parentheses is a form that's made of ordinary Lisp all the way down, which matters more as your loops get bigger, and when you start writing clauses of your own in Exercise 1.17.21.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-01-loading-iterate/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-03-numerical-drivers/">Next &raquo;</a><li>
</ul>
