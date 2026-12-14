<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">Leaving a Loop Early with BLOCK NIL and RETURN</li>
</ol>

## Exercise 1.17.6

# Leaving a Loop Early with BLOCK NIL and RETURN

Sometimes you find what you were looking for before the loop is done.  Every macro in the `do` family---and `loop`, too---wraps its body in an implicit `block` named `NIL`.  You learned about `block` and `return-from` in Chapter 1.11; `return` is just a shorthand for `return-from nil`, so `(return value)` leaves the innermost of these loops immediately, and the loop returns `value`.

### In the REPL

```lisp
(dolist (year '(1945 1963 1964 1970 1985))
  (when (> year 1964)
    (return year)))

(dotimes (i 10)
  (when (= (* i i) 49)
    (return i)))

(dolist (a '(1 2))
  (dolist (b '(x y z))
    (when (eq b 'y)
      (return))
    (print (list a b))))

(block search
  (dolist (a '(1 2))
    (dolist (b '(x y z))
      (when (and (= a 2) (eq b 'y))
        (return-from search (list a b))))))

(return 5)
```

### What You Should See

```lisp
* (dolist (year '(1945 1963 1964 1970 1985))
    (when (> year 1964)
      (return year)))
1970

* (dotimes (i 10)
    (when (= (* i i) 49)
      (return i)))
7

* (dolist (a '(1 2))
    (dolist (b '(x y z))
      (when (eq b 'y)
        (return))
      (print (list a b))))

(1 X) 
(2 X) 
NIL

* (block search
    (dolist (a '(1 2))
      (dolist (b '(x y z))
        (when (and (= a 2) (eq b 'y))
          (return-from search (list a b))))))
(2 Y)

* (return 5)
;; Error (PROGRAM-ERROR): return for unknown block: NIL
```

The first form stops at the first year after 1964 and returns it, without looking at the rest of the list.  The second stops at 7, the first number whose square is 49.  If no element matches, the loop simply runs to the end and returns its usual result, `NIL`---so a `NIL` from a search like this means "not found".

The third form has one loop inside another, and `return` only leaves the inner one, because the inner `block nil` is the nearest.  The outer `dolist` carries on with the next value of `a`, and finishes normally.  To leave both loops at once, wrap them in a `block` with a name of your own, as the fourth form does, and leave it with `return-from`.

The last form is the counterexample.  At the top level, there is no `block` named `NIL` to return from, so `return` is an error.  SBCL catches it while compiling the form, and prints a report from the compiler before the error, which isn't shown here; other implementations may report it differently.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-05-do-star/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-07-mapcar/">Next &raquo;</a><li>
</ul>
