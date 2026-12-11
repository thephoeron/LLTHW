<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-15-00-conditionals/">Conditionals</a></li>
  <li class="active">WHEN and UNLESS</li>
</ol>

## Exercise 1.15.12

# WHEN and UNLESS

`when` and `unless` are mirror images, and they're the conditionals you'll use when there's only one branch.  `when` evaluates its body when the test is true; `unless` evaluates its body when the test is false.  Either way, the body can hold as many forms as you like---an *implicit progn*---and the result is the value of the last one, or `nil` if the body doesn't run.

### In the REPL

```lisp
(when (> 3 2)
  (print "first")
  (print "second")
  :done)

(when (> 2 3)
  (print "never printed")
  :done)

(unless (> 2 3)
  (print "printed")
  :done)

(unless (> 3 2)
  :done)

(macroexpand-1 '(when test (first-thing) (second-thing)))

(macroexpand-1 '(unless test (first-thing) (second-thing)))
```

### What You Should See

```lisp
* (when (> 3 2)
    (print "first")
    (print "second")
    :done)

"first" 
"second" 
:DONE

* (when (> 2 3)
    (print "never printed")
    :done)
NIL

* (unless (> 2 3)
    (print "printed")
    :done)

"printed" 
:DONE

* (unless (> 3 2)
    :done)
NIL

* (macroexpand-1 '(when test (first-thing) (second-thing)))
(IF TEST
    (PROGN (FIRST-THING) (SECOND-THING)))
T

* (macroexpand-1 '(unless test (first-thing) (second-thing)))
(IF TEST
    NIL
    (PROGN (FIRST-THING) (SECOND-THING)))
T
```

Both bodies hold several forms, with no `progn` in sight.  When the body doesn't run, `when` and `unless` return `nil`.

Both are macros, and `macroexpand-1`, which you used in Exercise 1.11.14, shows you what they expand into: an `if` with a `progn` in the right branch.  The exact expansion is up to your implementation, so yours may look a little different, but it will mean the same thing.  `when` and `unless` save you typing, and more importantly they tell the reader that there's no *else* branch to look for.

So which should you use?  Use `if` when you want one of two values.  Use `when` or `unless` when you want something done only sometimes, usually for its side effects.  And prefer `unless test` to `when (not test)`, which says the same thing in more words.

<ul class="pager">
  <li class="previous"><a href="/book/1-15-11-if/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-15-13-cond/">Next &raquo;</a><li>
</ul>
