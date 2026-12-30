<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Iterate Style</li>
</ol>

## Exercise 1.17.23

# Iterate Style

You now have three ways to write most iterations: the mapping functions, `loop`, and Iterate.  As with `loop` in Exercise 1.16.23, there's no rule that says which to use, and Lispers who know all three still disagree.  So do what you did there: take a few jobs, write them each way, and see which one you'd rather read.

### In the REPL

```lisp
(mapcar #'string-capitalize '(oscar star rufo))

(iter (for name in '(oscar star rufo))
      (collect (string-capitalize name)))

(loop for name in '(oscar star rufo jocko muri)
      for i from 0
      when (evenp i)
        collect name)

(iter (for name in '(oscar star rufo jocko muri))
      (for i from 0)
      (when (evenp i)
        (collect name)))

(loop for name in '(oscar star rufo jocko muri)
      for i from 1
      when (member name '(star rufo))
        collect (list i name) into brothers
      else
        count t into others
      finally (return (values brothers others)))

(iter (for name in '(oscar star rufo jocko muri))
      (for i from 1)
      (if (member name '(star rufo))
          (collect (list i name) into brothers)
          (counting t into others))
      (finally (return (values brothers others))))
```

### What You Should See

```lisp
* (mapcar #'string-capitalize '(oscar star rufo))
("Oscar" "Star" "Rufo")

* (iter (for name in '(oscar star rufo))
        (collect (string-capitalize name)))
("Oscar" "Star" "Rufo")

* (loop for name in '(oscar star rufo jocko muri)
        for i from 0
        when (evenp i)
          collect name)
(OSCAR RUFO MURI)

* (iter (for name in '(oscar star rufo jocko muri))
        (for i from 0)
        (when (evenp i)
          (collect name)))
(OSCAR RUFO MURI)

* (loop for name in '(oscar star rufo jocko muri)
        for i from 1
        when (member name '(star rufo))
          collect (list i name) into brothers
        else
          count t into others
        finally (return (values brothers others)))
((2 STAR) (3 RUFO))
3

* (iter (for name in '(oscar star rufo jocko muri))
        (for i from 1)
        (if (member name '(star rufo))
            (collect (list i name) into brothers)
            (counting t into others))
        (finally (return (values brothers others))))
((2 STAR) (3 RUFO))
3
```

For the first job, calling one function on every element, `mapcar` still wins.  The `iter` is twice as long and says nothing more, exactly as the `loop` was in Exercise 1.16.23.

For the second job, keeping every second name, the `loop` and the `iter` are about the same length, and they read much the same.  If you already know `loop`, there's little reason to switch for a job this small.

The third job is where the differences start to show.  The `loop` needs its own conditional words, `when` and `else`, laid out carefully so you can see which clause belongs to which branch.  The `iter` uses the ordinary `if` you've known since Chapter 1.13, with one clause in each branch, and your editor indents it the way it indents every other `if`.  The bigger an iteration gets, the more that matters: every part of an `iter` is a Lisp form you already know how to read, and you can move a piece of it into a macro of your own, as you did in Exercise 1.17.21, without changing how it reads.

A few habits make a long `iter` easier to read.  Put the drivers first, where a reader looks for them, unless you need one after a test, as in Exercise 1.17.6, and then say why in a comment.  Put each clause on its own line.  Give accumulation variables names that say what they hold, like `brothers` and `others`.  And when you find yourself writing the same few clauses in several places, that's your cue to write a clause of your own.

In the end, the choice is the one in this chapter's epigraph: a better way, or the way everyone already knows.  `loop` is built into every Common Lisp and every Lisper can read it; Iterate is more Lisp-like and you can extend it, but it's one more library to load.  Many Lispers use both, and choose for each job.  In Chapter 2.8 you'll meet Series, which takes a different approach to the same problem.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-22-own-drivers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-24-iter-expansion/">Next &raquo;</a><li>
</ul>
