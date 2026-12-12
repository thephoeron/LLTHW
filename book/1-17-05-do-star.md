<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-map-loop/">Mapping and Looping</a></li>
  <li class="active">DO*</li>
</ol>

## Exercise 1.17.5

# DO\*

`do*` is to `do` what `let*` is to `let`: it binds its variables one after the other, and steps them one after the other, so each init and step form can use the variables above it, with their new values.

### In the REPL

```lisp
(do ((i 0 (1+ i))
     (a 0 b)
     (b 1 (+ a b)))
    ((= i 10) a))

(do* ((i 0 (1+ i))
      (a 0 b)
      (b 1 (+ a b)))
     ((= i 10) a))

(do* ((years '(1945 1963 1964) (rest years))
      (year (first years) (first years)))
     ((null years))
  (print year))
```

### What You Should See

```lisp
* (do ((i 0 (1+ i))
       (a 0 b)
       (b 1 (+ a b)))
      ((= i 10) a))
55

* (do* ((i 0 (1+ i))
        (a 0 b)
        (b 1 (+ a b)))
       ((= i 10) a))
512

* (do* ((years '(1945 1963 1964) (rest years))
        (year (first years) (first years)))
       ((null years))
    (print year))

1945 
1963 
1964 
NIL
```

The first two forms have the same variables, init forms and step forms; the only difference is the star.  With `do`, `a` steps to the old value of `b`, and `b` steps to the sum of the old `a` and `b`, so `a` runs through the Fibonacci numbers: 0, 1, 1, 2, 3, 5, and so on, reaching 55 after ten steps.

With `do*`, `a` is stepped first, so by the time `(+ a b)` is evaluated, `a` already holds the new value, which is the same as `b`.  Each step just doubles `b`, and ten steps later `a` is 512, not 55.  Neither answer is wrong; they're answers to two different questions.  When a step form uses another variable, decide whether it should see that variable's old value or its new one, and choose `do` or `do*` accordingly.

The third form needs `do*`.  The init form for `year` uses `years`, which only exists because it was bound on the line above.  If you change it to `do`, the init form for `year` is evaluated before `years` is bound, so it refers to a global variable named `years` instead---and since there isn't one, you'll get a warning about an undefined variable and then an unbound-variable error.  Try it.


<ul class="pager">
  <li class="previous"><a href="/book/1-17-04-do/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-06-return/">Next &raquo;</a><li>
</ul>
