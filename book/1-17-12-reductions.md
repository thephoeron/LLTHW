<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Reductions</li>
</ol>

## Exercise 1.17.12

# Reductions

A *reduction* combines all the values it sees into one value, as the function `reduce` did in Exercise 1.16.15.  Iterate has clauses for the common ones: `sum`, `multiply`, `counting`, `maximize` and `minimize`.  For anything else, there's `reducing`, which takes a function of your own.

### In the REPL

```lisp
(iter (for n in '(3 1 4 1 5))
      (sum n))

(iter (for n in '(3 1 4 1 5))
      (multiply n))

(iter (for name in '(oscar star rufo jocko))
      (counting (> (length (string name)) 4)))

(iter (for n in '(3 1 4 1 5))
      (maximize n))

(iter (for n in '(3 1 4 1 5))
      (minimize n))

(iter (for n in '(3 1 4 1 5))
      (reducing n by #'max))

(reduce #'max '(3 1 4 1 5))

(iter (for name in '("Oscar" "Star" "Rufo"))
      (reducing name by (lambda (so-far next)
                          (concatenate 'string so-far " and " next))))

(iter (for n in '())
      (sum n))

(iter (for n in '())
      (maximize n))

(iter (for n in '())
      (reducing n by #'+ initial-value 0))
```

### What You Should See

```lisp
* (iter (for n in '(3 1 4 1 5))
        (sum n))
14

* (iter (for n in '(3 1 4 1 5))
        (multiply n))
60

* (iter (for name in '(oscar star rufo jocko))
        (counting (> (length (string name)) 4)))
2

* (iter (for n in '(3 1 4 1 5))
        (maximize n))
5

* (iter (for n in '(3 1 4 1 5))
        (minimize n))
1

* (iter (for n in '(3 1 4 1 5))
        (reducing n by #'max))
5

* (reduce #'max '(3 1 4 1 5))
5

* (iter (for name in '("Oscar" "Star" "Rufo"))
        (reducing name by (lambda (so-far next)
                            (concatenate 'string so-far " and " next))))
"Oscar and Star and Rufo"

* (iter (for n in '())
        (sum n))
0

* (iter (for n in '())
        (maximize n))
NIL

* (iter (for n in '())
        (reducing n by #'+ initial-value 0))
0
```

`sum` starts from 0 and adds each value; `multiply` starts from 1 and multiplies.  `counting` counts the iterations on which its expression is true, so it tells you how many of the names have more than four letters.  `maximize` and `minimize` keep the largest and smallest value they've seen.

`reducing ... by` does what `reduce` does, with any function of two arguments.  The function is called with the result so far and the next value, in that order, as the lambda's parameter names say.  Without an `initial-value`, the first value becomes the starting result, so `#'max` is first called with 3 and 1, and the string reduction starts from `"Oscar"`.  That's the same rule `reduce` follows when you don't give it `:initial-value`.

The last three forms are the boundary cases: what happens when there's nothing to reduce.  `sum` returns 0, because that's where it starts.  But `maximize` has no sensible starting value, so when it never sees a value, it returns `NIL`---a value that isn't a number at all.  If the code that uses the result expects a number, it will fail when the list is empty.  `reducing` is worse: Iterate's manual says that if a `reducing` clause is never executed, its result is undefined, so the `NIL` you'd get from it in SBCL is nothing you can rely on.  Give it an `initial-value`, as in the last form, whenever an empty sequence is possible; the manual adds that Iterate can generate better code when you do.  `reduce` is at least predictable here, as you saw in Exercise 1.16.15: called with an empty sequence and no initial value, it calls its function with no arguments, which gives 0 for `+` and an error for `max`.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-11-accumulations/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-13-multiple-accumulations/">Next &raquo;</a><li>
</ul>
