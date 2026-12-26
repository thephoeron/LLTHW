<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-16-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP Variables, Prologues, and Epilogues</li>
</ol>

## Exercise 1.16.21

# LOOP Variables, Prologues, and Epilogues

A few more clauses round out `loop`.  `with` binds a local variable once, before the loop starts.  `initially` gives Lisp forms to run before the first pass, the *prologue*, and `finally` gives forms to run after the last, the *epilogue*.  `named` gives the loop's `block` a name, so you can leave it with `return-from`.  And the `return` clause leaves the loop straight away, with a value.

### In the REPL

```lisp
(loop with total = 0
      for year in '(1945 1963 1964)
      do (incf total (- 1970 year))
      finally (return total))

(loop for year in '(1945 1970)
      initially (format t "Jumps:~%")
      do (format t "  ~a~%" year)
      finally (format t "Done.~%"))

(loop for year in '(1945 1963 1964 1970 1985)
      when (> year 1964)
        return year
      finally (print 'not-found))

(loop named outer
      for a in '(1 2 3)
      do (loop for b in '(x y)
               when (and (= a 2) (eq b 'y))
                 do (return-from outer (list a b))))

(loop for x = 0 then y
      for y = 1 then (+ x y)
      repeat 6
      collect x)

(loop for x = 0 then y
      and y = 1 then (+ x y)
      repeat 6
      collect x)
```

### What You Should See

```lisp
* (loop with total = 0
        for year in '(1945 1963 1964)
        do (incf total (- 1970 year))
        finally (return total))
38

* (loop for year in '(1945 1970)
        initially (format t "Jumps:~%")
        do (format t "  ~a~%" year)
        finally (format t "Done.~%"))
Jumps:
  1945
  1970
Done.
NIL

* (loop for year in '(1945 1963 1964 1970 1985)
        when (> year 1964)
          return year
        finally (print 'not-found))
1970

* (loop named outer
        for a in '(1 2 3)
        do (loop for b in '(x y)
                 when (and (= a 2) (eq b 'y))
                   do (return-from outer (list a b))))
(2 Y)

* (loop for x = 0 then y
        for y = 1 then (+ x y)
        repeat 6
        collect x)
(0 1 2 4 8 16)

* (loop for x = 0 then y
        and y = 1 then (+ x y)
        repeat 6
        collect x)
(0 1 1 2 3 5)
```

The first form adds up the years to 1970 in a variable of its own, then returns the total from its `finally` clause.  It gives the same answer as `sum` would; `with` is for when you need a variable that no other clause makes for you.

The second form prints a heading before the loop and a closing line after it.  `finally` doesn't return anything by itself, so the loop still returns `NIL`.

In the third form, the `return` clause finds 1970, and the loop returns it.  It leaves the loop at once, like `return` in the `do` family, so the `finally` clause is skipped, and `NOT-FOUND` is never printed.  `finally` only runs when the loop ends normally, when a `for`, `repeat`, `while` or `until` clause ends it.

The fourth form is the `loop` version of the nested search from Exercise 1.16.6: `named` lets the inner loop leave both loops at once.

The last two forms are the two Fibonacci loops from Exercise 1.16.5, in `loop`.  One `for` after another works like `do*`: `y` is stepped after `x`, so it sees `x`'s new value, and you get the doubling sequence.  With `and` between them, the variables are stepped in parallel, like `do`, and you get the Fibonacci numbers.


<ul class="pager">
  <li class="previous"><a href="/book/1-16-20-loop-termination/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-16-22-loop-hash-tables/">Next &raquo;</a><li>
</ul>
