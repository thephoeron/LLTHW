<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Accumulations</li>
</ol>

## Exercise 1.17.11

# Accumulations

Iterate calls the clauses that build up a result *gathering clauses*, and the ones that build a list or another sequence are its *accumulations*.  You've been using `collect` since Exercise 1.17.1.  It has a few options you haven't seen yet, and it has relatives that join lists together or leave out duplicates, like `loop`'s `append` and `nconc` from Exercise 1.16.19.

### In the REPL

```lisp
(iter (for name in '(oscar star rufo))
      (collect name at beginning))

(iter (for c in-string "nevia")
      (collect (char-upcase c) result-type string))

(iter (for name in '(oscar star oscar rufo star))
      (adjoining name))

(iter (for name in '("Oscar" "Oscar"))
      (adjoining name))

(iter (for name in '("Oscar" "Oscar"))
      (adjoining name test #'equal))

(iter (for group in '((oscar star) (star rufo) (rufo igli)))
      (appending group))

(iter (for group in '((oscar star) (star rufo) (rufo igli)))
      (unioning group))

(iter (for name in '(oscar star))
      (nconcing (list name :companion)))

(iter (for name in '(oscar star rufo))
      (accumulate name by #'cons initial-value '(jocko)))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star rufo))
        (collect name at beginning))
(RUFO STAR OSCAR)

* (iter (for c in-string "nevia")
        (collect (char-upcase c) result-type string))
"NEVIA"

* (iter (for name in '(oscar star oscar rufo star))
        (adjoining name))
(OSCAR STAR RUFO)

* (iter (for name in '("Oscar" "Oscar"))
        (adjoining name))
("Oscar" "Oscar")

* (iter (for name in '("Oscar" "Oscar"))
        (adjoining name test #'equal))
("Oscar")

* (iter (for group in '((oscar star) (star rufo) (rufo igli)))
        (appending group))
(OSCAR STAR STAR RUFO RUFO IGLI)

* (iter (for group in '((oscar star) (star rufo) (rufo igli)))
        (unioning group))
(OSCAR STAR RUFO IGLI)

* (iter (for name in '(oscar star))
        (nconcing (list name :companion)))
(OSCAR :COMPANION STAR :COMPANION)

* (iter (for name in '(oscar star rufo))
        (accumulate name by #'cons initial-value '(jocko)))
(RUFO STAR OSCAR JOCKO)
```

`collect` adds each value to the end of the list, unless you say `at beginning`, which adds it to the front, like `push` from Chapter 1.4, so the result comes out reversed.  `result-type` asks for a different kind of sequence than a list: here, a string of upper-case characters.

`adjoining` collects a value only if it isn't in the list already, so each name appears once.  It compares values with `eql`, which you learned in Exercise 1.13.4, and that's why the fourth form keeps both strings: two strings with the same characters aren't `eql` unless they're the same object.  Give `adjoining` a `test`, as in the fifth form, to compare them with `equal` instead.

`appending` joins the lists together, the way the function `append` does, and `unioning` joins them but leaves out the elements that are already there, like the function `union`.  The Standard doesn't promise what order `union` returns its elements in, and Iterate's manual doesn't promise an order for `unioning` either; here they happen to come out in the order they were first seen, but don't write code that depends on it.  `nconcing` joins lists destructively, as `nconc` and `mapcan` do, so the same rule from Exercise 1.16.10 applies: only use it on lists that are freshly made, as `(list name :companion)` is on every iteration.

When none of these does what you need, `accumulate` lets you supply the function.  It's called with each new value and the result so far, and returns the new result; `initial-value` gives the result to start from.  Here `#'cons` puts each name on the front of the list that started as `(jocko)`.

All of these clauses can also take `into` and the name of a variable, to keep the result in a variable of your own instead of returning it.  You'll see why you'd want that in Exercise 1.17.13.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-10-destructuring/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-12-reductions/">Next &raquo;</a><li>
</ul>
