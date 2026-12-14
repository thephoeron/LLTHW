<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">LET*: Sequential Binding</li>
</ol>

## Exercise 1.10.2

# LET*: Sequential Binding

`let` evaluates all of its initial values before it binds any of its variables, so no initial value can see another variable of the same `let`, as you saw in Exercise 1.8.7.  `let*` binds its variables one at a time, in order, so each initial value can see all the variables before it.

### In the REPL

```lisp
(let* ((cats 2)
       (kittens (* cats 4))
       (total (+ cats kittens)))
  total)

(let ((cats 2))
  (let ((kittens (* cats 4)))
    (let ((total (+ cats kittens)))
      total)))
```

### What You Should See

```lisp
* (let* ((cats 2)
         (kittens (* cats 4))
         (total (+ cats kittens)))
    total)
10

* (let ((cats 2))
    (let ((kittens (* cats 4)))
      (let ((total (+ cats kittens)))
        total)))
10
```

Each initial value in the `let*` uses the variables above it: two flat cats have eight kittens, for a total of ten.  The nested `let` forms that follow do exactly the same thing, one binding per `let`, and that's precisely what `let*` means: its bindings behave like a series of nested `let` forms, each in the environment of the ones before it.

Use `let` when the bindings are independent of each other, and `let*` when they build on each other.  Choosing `let` also tells the person reading your code that the order of the bindings doesn't matter---which is worth knowing at a glance.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-01-lexical-environments/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-03-pure-functions/">Next &raquo;</a><li>
</ul>
