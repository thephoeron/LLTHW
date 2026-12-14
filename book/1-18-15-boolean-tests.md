<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Aggregated Boolean Tests</li>
</ol>

## Exercise 1.18.15

# Aggregated Boolean Tests

`always`, `never` and `thereis` ask a question about every value an iteration sees, the way the mapping predicates `every`, `notany` and `some` did in Exercise 1.17.13, and `loop`'s clauses of the same names did in Exercise 1.17.20.  `always` is true if its expression is true every time; `never` is true if it's false every time; and `thereis` returns the first true value its expression produces.  Each of them stops the iteration as soon as the answer is known.

### In the REPL

```lisp
(iter (for name in '(mike jill ben))
      (always (symbolp name)))

(every #'symbolp '(mike jill ben))

(iter (for name in '(mike jill ben))
      (always (length (string name))))

(loop for name in '(mike jill ben)
      always (length (string name)))

(iter (for name in '(mike jill ben))
      (never (eq name 'duke)))

(iter (for name in '(mike jill ben))
      (thereis (position #\L (string name))))

(some (lambda (name) (position #\L (string name))) '(mike jill ben))

(iter (for name in '())
      (always nil))

(iter (for name in '(mike jill))
      (collect name)
      (thereis (eq name 'jill)))
```

### What You Should See

```lisp
* (iter (for name in '(mike jill ben))
        (always (symbolp name)))
T

* (every #'symbolp '(mike jill ben))
T

* (iter (for name in '(mike jill ben))
        (always (length (string name))))
3

* (loop for name in '(mike jill ben)
        always (length (string name)))
T

* (iter (for name in '(mike jill ben))
        (never (eq name 'duke)))
T

* (iter (for name in '(mike jill ben))
        (thereis (position #\L (string name))))
2

* (some (lambda (name) (position #\L (string name))) '(mike jill ben))
2

* (iter (for name in '())
        (always nil))
T

* (iter (for name in '(mike jill))
        (collect name)
        (thereis (eq name 'jill)))
;; Error (SIMPLE-ERROR): Iterate, in (THEREIS (EQ NAME 'JILL)): Attempt to do IF-EXISTS accumulation into a variable already being used for COLLECT accumulation.
```

The first pair asks whether every name is a symbol, with Iterate and with `every`; they agree.  The next pair shows a difference from `loop`.  When Iterate's `always` succeeds, it returns the *last value* of its expression, here the length of `"BEN"`, while `loop`'s `always` returns `T` no matter what.  That makes Iterate's version a little more useful, since any value other than `NIL` is true, as you learned in Exercise 1.15.1.  `never` is true here because Duke isn't in the list.  `thereis` returns the first true value, not just `T`: `JILL` is the first name with an `L` in it, and `position` finds it at index 2, so that's the answer, just as `some` returns the value it found, not `T`.

The empty list is the boundary case.  `always` is true when there's nothing to test, even though its test is `nil`, because none of the values it saw made it false.  That's the same answer `every` gives for an empty sequence, and it's the usual convention in logic, too.

The last form is the trap.  To Iterate, `always`, `never` and `thereis` aren't just tests; they're gathering clauses, like `collect` and `sum`, and each one wants to be the value of the `iter`.  So, by the rule from Exercise 1.18.13, you can't put one in the same `iter` as a `collect` without `into`, and Iterate signals an error.  For the same reason, `thereis` can't share an `iter` with `always` or `never`: their answers start from opposite defaults.  If you need a test and a list, keep the list in a variable with `into`, and decide what to return in `finally`---but notice that when `always` or `thereis` stops the iteration early, Iterate's manual says the `finally` code isn't run at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-14-finders/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-16-control-flow/">Next &raquo;</a><li>
</ul>
