<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">LOOP Termination and Conditional Clauses</li>
</ol>

## Exercise 1.17.20

# LOOP Termination and Conditional Clauses

So far, every `loop` has run until its `for` or `repeat` clauses ran out.  *Termination* clauses stop it on a test of your own: `while` keeps going while its test is true, and `until` stops as soon as its test is true.  `always`, `never` and `thereis` work like `every`, `notany` and `some` from Exercise 1.17.13.  And *conditional* clauses---`when`, `unless` and `if`, with an optional `else`---run the clause after them only when their test passes.

### In the REPL

```lisp
(loop for year in '(1945 1963 1964 1970 1985)
      while (< year 1970)
      collect year)

(loop for year in '(1945 1963 1964 1970 1985)
      until (> year 1964)
      collect year)

(loop for year in '(1945 1963 1964 1970)
      always (> year 1900))

(loop for year in '(1945 1963 1964 1970)
      thereis (and (> year 1964) year))

(loop for year in '(1945 1963 1964 1970 1985)
      when (evenp year)
        collect year)

(loop for year in '(1945 1963 1964 1970 1985)
      if (< year 1970)
        collect year into before
      else
        collect year into after
      finally (return (list before after)))

(loop for c across "Jane, 1945"
      when (digit-char-p c)
        collect it)

(loop for year in '(1945 1970)
      when (< year 1950)
        do (format t "Early: ~a~%" year)
      end
      do (format t "Year: ~a~%" year))
```

### What You Should See

```lisp
* (loop for year in '(1945 1963 1964 1970 1985)
        while (< year 1970)
        collect year)
(1945 1963 1964)

* (loop for year in '(1945 1963 1964 1970 1985)
        until (> year 1964)
        collect year)
(1945 1963 1964)

* (loop for year in '(1945 1963 1964 1970)
        always (> year 1900))
T

* (loop for year in '(1945 1963 1964 1970)
        thereis (and (> year 1964) year))
1970

* (loop for year in '(1945 1963 1964 1970 1985)
        when (evenp year)
          collect year)
(1964 1970)

* (loop for year in '(1945 1963 1964 1970 1985)
        if (< year 1970)
          collect year into before
        else
          collect year into after
        finally (return (list before after)))
((1945 1963 1964) (1970 1985))

* (loop for c across "Jane, 1945"
        when (digit-char-p c)
          collect it)
(1 9 4 5)

* (loop for year in '(1945 1970)
        when (< year 1950)
          do (format t "Early: ~a~%" year)
        end
        do (format t "Year: ~a~%" year))
Early: 1945
Year: 1945
Year: 1970
NIL
```

The first two forms collect the years before 1970, one by keeping going while the test passes, and one by stopping when its test passes.  Both stop at the first year that fails, even though there might be earlier years further down the list; that's the difference between ending a loop and filtering it.

`always` returns `T` if its test is true every time, and `NIL` as soon as it isn't.  `thereis` returns the first true value its form gives it, just like `some`.

The next form uses `when` to filter instead: it looks at every year, and collects only the even ones.  `if` and `else` choose between two clauses, so the form after it splits the years into two lists.  Indenting the clause under its test, as these examples do, makes it easy to see which clauses are conditional.

Inside a conditional clause, `it` refers to the value the test returned, so the next form collects the weights `digit-char-p` returned, not the characters.  `it` only works in a clause that comes right after the test.

Normally, a conditional covers only the clause right after it, plus any clauses joined to it with `and`.  `end` marks the end of the conditional explicitly.  In the last form, the second `do` clause comes after `end`, so it runs for every year, while the first only runs for years before 1950.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-19-loop-accumulation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-21-loop-variables/">Next &raquo;</a><li>
</ul>
