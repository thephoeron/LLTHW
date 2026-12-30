<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Named Blocks and Nested Iterations</li>
</ol>

## Exercise 1.17.18

# Named Blocks and Nested Iterations

An `iter` can have a name, written as a symbol right after `iter`, before any clauses.  The name works the way `loop`'s `named` did in Exercise 1.16.21: the `iter` becomes a `block` with that name, so `return-from` can leave it from anywhere inside, even from inside another `iter`.  A name also lets an inner `iter` send clauses to an outer one, with Iterate's `in` clause.

### In the REPL

```lisp
(iter outer
      (for a in '(1 2 3))
      (iter (for b in '(x y))
            (when (and (= a 2) (eq b 'y))
              (return-from outer (list a b)))))

(iter (for a in '(oscar star))
      (collect (iter (for b in '(oscar star rufo))
                     (unless (eq a b)
                       (collect (list a b))))))

(iter outer
      (for a in '(oscar star))
      (iter (for b in '(oscar star rufo))
            (unless (eq a b)
              (in outer (collect (list a b))))))

(iter outer
      (for name in '(oscar star))
      (iter (for c in-string (string name))
            (in outer (collect c))))
```

### What You Should See

```lisp
* (iter outer
        (for a in '(1 2 3))
        (iter (for b in '(x y))
              (when (and (= a 2) (eq b 'y))
                (return-from outer (list a b)))))
(2 Y)

* (iter (for a in '(oscar star))
        (collect (iter (for b in '(oscar star rufo))
                       (unless (eq a b)
                         (collect (list a b))))))
(((OSCAR STAR) (OSCAR RUFO)) ((STAR OSCAR) (STAR RUFO)))

* (iter outer
        (for a in '(oscar star))
        (iter (for b in '(oscar star rufo))
              (unless (eq a b)
                (in outer (collect (list a b))))))
((OSCAR STAR) (OSCAR RUFO) (STAR OSCAR) (STAR RUFO))

* (iter outer
        (for name in '(oscar star))
        (iter (for c in-string (string name))
              (in outer (collect c))))
(#\O #\S #\C #\A #\R #\S #\T #\A #\R)
```

The first form is the same search you wrote with nested `loop`s in Exercise 1.16.21.  The inner `iter` has no name, so its name is `NIL`, but the outer one is named `outer`, and `return-from outer` leaves both of them at once.

The next two forms pair every companion with every other one.  In the second form, each `collect` belongs to the nearest `iter`, so the inner `iter` builds a list for each name, and the outer one collects those lists.  You get a list of lists, which may be what you want, but usually isn't.

The third form uses `in`.  `(in outer ...)` takes the clauses inside it and gives them to the `iter` named `outer`, as if you'd written them there, even though they're inside the inner `iter`, where they can see `b`.  So every pair goes into one flat list.  Without `in`, you'd have to build that list yourself, with a variable, `push` and `nreverse`, or use `mapcan` as you did in Exercise 1.16.10.  The last form uses the same trick to collect every character of every name in one list.

Any clause can go inside `in`, not just `collect`: you can `sum`, `counting` or `finding` into an outer `iter` the same way.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-17-code-placement/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-19-code-movement/">Next &raquo;</a><li>
</ul>
