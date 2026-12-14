<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Finders</li>
</ol>

## Exercise 1.18.14

# Finders

A *finder* is a gathering clause that returns one of the values it sees, chosen by a test.  `finding ... such-that` returns the first value that passes its test, and stops looking as soon as it finds one.  `finding ... maximizing` and `finding ... minimizing` look at every value and return the one with the highest or lowest score---the item itself, not the score, which is the difference between them and `maximize` and `minimize` from Exercise 1.18.12.

### In the REPL

```lisp
(iter (for name in '(mike jill ben jubal))
      (finding name such-that (char= (char (string name) 0) #\B)))

(find-if (lambda (name) (char= (char (string name) 0) #\B))
         '(mike jill ben jubal))

(iter (for name in '(mike jill))
      (finding name such-that (eq name 'duke)))

(iter (for name in '(mike jill))
      (finding name such-that (eq name 'duke) on-failure :nobody))

(iter (for name in '(mike jill ben jubal))
      (finding name maximizing (length (string name))))

(iter (for name in '(mike jill ben jubal))
      (maximize (length (string name))))

(iter (for name in '(mike jill ben jubal))
      (finding name minimizing (length (string name))))

(loop with best = nil
      for name in '(mike jill ben jubal)
      when (or (null best)
               (> (length (string name)) (length (string best))))
        do (setf best name)
      finally (return best))
```

### What You Should See

```lisp
* (iter (for name in '(mike jill ben jubal))
        (finding name such-that (char= (char (string name) 0) #\B)))
BEN

* (find-if (lambda (name) (char= (char (string name) 0) #\B))
           '(mike jill ben jubal))
BEN

* (iter (for name in '(mike jill))
        (finding name such-that (eq name 'duke)))
NIL

* (iter (for name in '(mike jill))
        (finding name such-that (eq name 'duke) on-failure :nobody))
:NOBODY

* (iter (for name in '(mike jill ben jubal))
        (finding name maximizing (length (string name))))
JUBAL

* (iter (for name in '(mike jill ben jubal))
        (maximize (length (string name))))
5

* (iter (for name in '(mike jill ben jubal))
        (finding name minimizing (length (string name))))
BEN

* (loop with best = nil
        for name in '(mike jill ben jubal)
        when (or (null best)
                 (> (length (string name)) (length (string best))))
          do (setf best name)
        finally (return best))
JUBAL
```

The first two forms do the same job, once with Iterate and once with `find-if`, the sequence function you'd use if you weren't iterating anyway.  When the search is the whole job, `find-if` is shorter; `finding` earns its place when the search is one of several things an `iter` is doing at once.

When nothing passes the test, `finding ... such-that` returns `NIL`, which you can't tell apart from finding a `NIL` in the list.  `on-failure` gives it something else to return.  Iterate's manual warns that `on-failure` is a misnomer: its value is always evaluated, whether the search fails or not, like the default argument to `gethash` that you'll meet in Chapter 2.5.  So don't put anything with side effects in it, like a call to `error`; if you want an error when nothing is found, use `leave`, from Exercise 1.18.16, with a `finally` that signals it.

`finding ... maximizing` returns `JUBAL`, the longest name, where `maximize` only tells you how long it is.  When two values tie, as `MIKE` and `JILL` would for the shortest name if `BEN` weren't there, the finder keeps the first one it saw.  The `loop` version at the end does the same job by hand, and shows you what the finder saves you from writing.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-13-multiple-accumulations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-15-boolean-tests/">Next &raquo;</a><li>
</ul>
