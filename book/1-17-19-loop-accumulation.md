<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP Accumulation</li>
</ol>

## Exercise 1.17.19

# LOOP Accumulation

The `loop` clauses that make a result are called *accumulation* clauses.  `collect` gathers values into a list; `append` and `nconc` join lists together, like `mapcan` does; `sum` adds numbers up; `count` counts the times a value is true; and `maximize` and `minimize` keep the largest or smallest number.  The loop returns what they made when it ends.

### In the REPL

```lisp
(loop for i from 1 to 5
      collect (* i i))

(loop for names in '((jane) (bartender pops-place))
      append names)

(loop for year in '(1945 1963 1964 1970)
      sum (- 1970 year))

(loop for year in '(1945 1963 1964 1970)
      count (evenp year))

(loop for year in '(1945 1993 1970)
      maximize year)

(loop for year in '(1945 1963 1964 1970)
      collect year into years
      sum 1 into n
      finally (return (list n years)))

(loop for year in '(1945 1963 1964 1970)
      collect year
      sum year)
```

### What You Should See

```lisp
* (loop for i from 1 to 5
        collect (* i i))
(1 4 9 16 25)

* (loop for names in '((jane) (bartender pops-place))
        append names)
(JANE BARTENDER POPS-PLACE)

* (loop for year in '(1945 1963 1964 1970)
        sum (- 1970 year))
38

* (loop for year in '(1945 1963 1964 1970)
        count (evenp year))
2

* (loop for year in '(1945 1993 1970)
        maximize year)
1993

* (loop for year in '(1945 1963 1964 1970)
        collect year into years
        sum 1 into n
        finally (return (list n years)))
(4 (1945 1963 1964 1970))

* (loop for year in '(1945 1963 1964 1970)
        collect year
        sum year)
;; Error (PROGRAM-ERROR): incompatible kinds of LOOP value accumulation specified for collecting as the value of the LOOP: LIST and SB-LOOP::SUM
```

Each of the first five forms has one accumulation clause, and returns what it accumulated: a list of squares, two lists joined into one, the total number of years from each year to 1970, how many of the years are even, and the latest year.

`append` copies the lists it joins, and `nconc` destroys them, just like the functions with the same names.  The warning in Exercise 1.17.10 applies here, too: only use `nconc` on fresh lists.

With `into`, an accumulation clause collects into a variable of its own, instead of the loop's return value.  That lets one loop build several results.  The variables are local to the loop, and to return them, you need a `finally` clause, which runs after the last pass; `(return (list n years))` returns both.  You'll learn more about `finally` in Exercise 1.17.21.

The last form is the counterexample.  Without `into`, every accumulation clause works on the same, unnamed result.  Clauses that accumulate the same kind of value can share it---`collect`, `append` and `nconc` all build lists, and `sum` and `count` both add numbers---but a list and a sum can't be the same thing.  The Standard only allows clauses like these together when each one accumulates into a variable of its own, without saying what happens otherwise; SBCL signals an error when it expands the macro.

One more edge case: if a `maximize` or `minimize` clause never runs---because the list is empty, say---the Standard leaves the result unspecified.  Don't count on getting `NIL`.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-18-loop-sequences/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-20-loop-termination/">Next &raquo;</a><li>
</ul>
