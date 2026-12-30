<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP Style</li>
</ol>

## Exercise 1.16.23

# LOOP Style

You've now seen most of what `loop` can do, and you've seen that most of it can also be done with the `do` family and the mapping functions.  So which should you use?  There's no rule in the Standard, and Lispers disagree about it---some use `loop` for everything, and some avoid it entirely.  This exercise gives you a way to decide for yourself: write it both ways, and keep the one that's easier to read.

### In the REPL

```lisp
(mapcar #'1+ '(1945 1963 1964))

(loop for year in '(1945 1963 1964)
      collect (1+ year))

(loop for name in '(jane bartender pops-place zombie)
      for i from 0
      when (evenp i)
        collect name)

(let ((i -1))
  (mapcan (lambda (name)
            (incf i)
            (when (evenp i) (list name)))
          '(jane bartender pops-place zombie)))

(loop for year in '(1945 1963 1964 1970 1985) for i from 1 when (< year 1970) collect (list i year) into early else count t into later finally (return (values early later)))

(loop for year in '(1945 1963 1964 1970 1985)
      for i from 1
      when (< year 1970)
        collect (list i year) into early
      else
        count t into later
      finally (return (values early later)))
```

### What You Should See

```lisp
* (mapcar #'1+ '(1945 1963 1964))
(1946 1964 1965)

* (loop for year in '(1945 1963 1964)
        collect (1+ year))
(1946 1964 1965)

* (loop for name in '(jane bartender pops-place zombie)
        for i from 0
        when (evenp i)
          collect name)
(JANE POPS-PLACE)

* (let ((i -1))
    (mapcan (lambda (name)
              (incf i)
              (when (evenp i) (list name)))
            '(jane bartender pops-place zombie)))
(JANE POPS-PLACE)

* (loop for year in '(1945 1963 1964 1970 1985) for i from 1 when (< year 1970) collect (list i year) into early else count t into later finally (return (values early later)))
((1 1945) (2 1963) (3 1964))
2

* (loop for year in '(1945 1963 1964 1970 1985)
        for i from 1
        when (< year 1970)
          collect (list i year) into early
        else
          count t into later
        finally (return (values early later)))
((1 1945) (2 1963) (3 1964))
2
```

When you're calling one function on each element of a list, `mapcar` says it in a single form, and naming the function makes the intent clear at a glance.  The `loop` version is longer and says nothing more.  Prefer the mapping functions for simple jobs like this.

The next pair is the other way around.  Keeping only every second name needs a counter, and `loop` gives you one with a second `for` clause.  The `mapcan` version has to keep its own counter in a closure, as you learned in Chapter 1.10, and the reader has to work out how the counter and the filter fit together.  When a job needs several things at once---counting, testing, collecting into more than one result---`loop` usually reads better.

The last two forms are the same `loop`, written on one line and then laid out properly, and they return two values, which you first saw in Exercise 1.1.3.  Layout matters more for `loop` than for most Lisp forms, because the clauses aren't in parentheses of their own, so nothing else shows the reader where one ends and the next begins.  Put each clause on a line of its own, line up the keywords under each other, and indent the clauses that depend on a conditional under it.  Most editors that know Lisp will indent `loop` this way for you.

You may find that `loop`'s English-like keywords make it easy to read, or that they make it hard to tell what's Lisp and what isn't.  Many Lispers feel the second way, and in the next chapter you'll meet Iterate, a library that does what `loop` does with ordinary parenthesized clauses---and that you can extend with clauses of your own, which `loop` doesn't portably allow.

There's a cost to the mapping style, too.  When you chain mapping functions together---map a function over a list, filter the result, then add it up---each step builds a whole new list, only for the next step to read it once and throw it away.  A single `loop` builds none of them.  In Chapter 2.8 you'll meet Series, a library that lets you write the chain and get the loop.


<ul class="pager">
  <li class="previous"><a href="/book/1-16-22-loop-hash-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-24-tagbody-go-prog/">Next &raquo;</a><li>
</ul>
