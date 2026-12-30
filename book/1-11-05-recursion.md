<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-11-00-functions/">Functions and Macros</a></li>
  <li class="active">Recursive Functions</li>
</ol>

## Exercise 1.11.5

# Recursive Functions

A *recursive* function calls itself.  You've already met several, in Chapter 1.5, and the last exercise had one more.  Every recursive function needs two things: a *base case*, which it can answer directly, and a *recursive case*, which reduces the problem to a smaller version of itself and calls the function on that.  Each call must get closer to the base case, or the recursion never ends.  This exercise also introduces `trace`, a standard macro that reports each call to a function and the value it returns.

### In the REPL

```lisp
(defun factorial (n)
  (if (zerop n)
      1
      (* n (factorial (1- n)))))

(factorial 5)

(factorial 20)

(defun count-elements (list)
  (if (null list)
      0
      (1+ (count-elements (rest list)))))

(count-elements '(jacob deety hilda gay-deceiver))

(trace count-elements)

(count-elements '(zeb deety))

(untrace count-elements)
```

### What You Should See

```lisp
* (defun factorial (n)
    (if (zerop n)
        1
        (* n (factorial (1- n)))))
FACTORIAL

* (factorial 5)
120

* (factorial 20)
2432902008176640000

* (defun count-elements (list)
    (if (null list)
        0
        (1+ (count-elements (rest list)))))
COUNT-ELEMENTS

* (count-elements '(jacob deety hilda gay-deceiver))
4

* (trace count-elements)
(COUNT-ELEMENTS)

* (count-elements '(zeb deety))
  0: (COUNT-ELEMENTS (ZEB DEETY))
    1: (COUNT-ELEMENTS (DEETY))
      2: (COUNT-ELEMENTS NIL)
      2: COUNT-ELEMENTS returned 0
    1: COUNT-ELEMENTS returned 1
  0: COUNT-ELEMENTS returned 2
2

* (untrace count-elements)
T
```

`factorial` follows the mathematical definition: 0! is 1, which is the base case, and n! is n × (n − 1)!, which is the recursive case.  Each call works on a number one smaller, so the calls are bound to reach 0.  Since Common Lisp's integers grow as large as they need to, as you learned in Chapter 1.6, `(factorial 20)` is exact.

`count-elements` does the same thing for lists.  The empty list has no elements, and any other list has one more element than its `rest`.  Lists are built from conses, one element at a time, so recursion on the `rest` of a list fits them naturally.

`trace` shows the recursion happening.  Each call is printed, indented by its depth and numbered, on the way in; each return is printed on the way out.  The three calls nest inside each other, and the values come back in the opposite order: 0, then 1, then 2.  The Standard leaves the format of trace output to each implementation, so yours may look different, and it only promises that `trace` works on functions with global names.  `untrace` turns it off again.

<ul class="pager">
  <li class="previous"><a href="/book/1-11-04-labels/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-11-06-tree-recursion/">Next &raquo;</a><li>
</ul>
