<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Multiple Accumulations</li>
</ol>

## Exercise 1.17.13

# Multiple Accumulations

An `iter` can build several results at once, as a `loop` can with `into` in Exercise 1.16.19.  Give each gathering clause `into` and a variable name, and it keeps its result in that variable instead of returning it.  Then, in a `finally` clause, you return whatever you like, made from any of them.

### In the REPL

```lisp
(iter (for name in '(oscar star rufo igli muri))
      (if (member name '(star rufo))
          (collect name into brothers)
          (collect name into others))
      (finally (return (values brothers others))))

(iter (for name in '(oscar star rufo))
      (sum (length (string name)) into letters)
      (counting t into names)
      (finally (return (/ letters names))))

(iter (for name in '(oscar star rufo))
      (collect name)
      (counting t))

(iter (for name in '(oscar star rufo))
      (collect name into names)
      (sum (length (string name)) into names))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star rufo igli muri))
        (if (member name '(star rufo))
            (collect name into brothers)
            (collect name into others))
        (finally (return (values brothers others))))
(STAR RUFO)
(OSCAR IGLI MURI)

* (iter (for name in '(oscar star rufo))
        (sum (length (string name)) into letters)
        (counting t into names)
        (finally (return (/ letters names))))
13/3

* (iter (for name in '(oscar star rufo))
        (collect name)
        (counting t))
;; Error (SIMPLE-ERROR): Iterate, in (COUNTING T): Attempt to do INCREMENT accumulation into a variable already being used for COLLECT accumulation.

* (iter (for name in '(oscar star rufo))
        (collect name into names)
        (sum (length (string name)) into names))
;; Error (SIMPLE-ERROR): Iterate, in (SUM (LENGTH (STRING NAME)) INTO NAMES): Attempt to do INCREMENT accumulation into a variable already being used for COLLECT accumulation.
```

The first form sorts the names into two lists at once, and returns both of them as multiple values, which you first saw in Exercise 1.1.3.  The second computes an average: it adds up the letters and counts the names in the same pass, and divides one by the other at the end.  Notice that the result is the ratio `13/3`, not a decimal number, because `/` on two integers gives an exact ratio when they don't divide evenly.

When there's more than one gathering clause without `into`, they all compete to be the value of the `iter`.  In the third form, `collect` and `counting` both want to put their result in the same hidden variable, and they can't agree on what it should hold, so Iterate signals an error when it expands the form.

The fourth form makes the same mistake on purpose, with `into`: it aims a `collect` and a `sum` at the same variable, `names`.  Iterate catches this too, and its error message names both kinds of accumulation.  That's a good thing.  Without the check, you'd get a result that was neither a list of names nor a total, and you'd have to work out why for yourself.

Clauses *can* share a variable when they're compatible, though, and Iterate's manual lists which ones are.  The clauses that build lists---`collect`, `adjoining`, `appending`, `nconcing`, `unioning` and `nunioning`---are compatible with each other, so two `collect ... into names` clauses in different branches of an `if` both add to the same list.  `sum`, `multiply` and `counting` are compatible with each other, too, because they all work on a number.  `maximize` and `minimize` are only compatible with themselves.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-12-reductions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-14-finders/">Next &raquo;</a><li>
</ul>
