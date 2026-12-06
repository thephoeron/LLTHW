<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Extra Credit: Continuation-Passing Style</li>
</ol>

## Extra Credit Exercise 1.10.13

# Continuation-Passing Style

In *continuation-passing style*, a function never returns its result directly.  Instead, it takes an extra argument, a function called its *continuation*, and calls the continuation with the result: the continuation stands for "what to do next".  Scheme makes the current continuation available as a first-class object, through `call-with-current-continuation`; Common Lisp doesn't, but with closures you can write in continuation-passing style by hand, and doing so is the clearest way to see that a closure can stand for the whole rest of a computation.

### In the REPL

```lisp
(defun total-cargo (crates)
  (if (null crates)
      0
      (+ (first crates) (total-cargo (rest crates)))))

(total-cargo '(10 20 30))

(defun total-cargo/k (crates k)
  (if (null crates)
      (funcall k 0)
      (total-cargo/k (rest crates)
                     (lambda (sum)
                       (funcall k (+ (first crates) sum))))))

(total-cargo/k '(10 20 30) #'identity)

(total-cargo/k '(10 20 30) (lambda (sum) (format nil "~D tons" sum)))

(defun find-flat-cat (cargo found missing)
  (if (null cargo)
      (funcall missing)
      (if (eq (first cargo) :flat-cat)
          (funcall found cargo)
          (find-flat-cat (rest cargo) found missing))))

(find-flat-cat '(:bicycles :flat-cat :ice)
               (lambda (rest) (length rest))
               (lambda () :none))

(find-flat-cat '(:bicycles :ice)
               (lambda (rest) (length rest))
               (lambda () :none))
```

### What You Should See

```lisp
* (defun total-cargo (crates)
    (if (null crates)
        0
        (+ (first crates) (total-cargo (rest crates)))))
TOTAL-CARGO

* (total-cargo '(10 20 30))
60

* (defun total-cargo/k (crates k)
    (if (null crates)
        (funcall k 0)
        (total-cargo/k (rest crates)
                       (lambda (sum)
                         (funcall k (+ (first crates) sum))))))
TOTAL-CARGO/K

* (total-cargo/k '(10 20 30) #'identity)
60

* (total-cargo/k '(10 20 30) (lambda (sum) (format nil "~D tons" sum)))
"60 tons"

* (defun find-flat-cat (cargo found missing)
    (if (null cargo)
        (funcall missing)
        (if (eq (first cargo) :flat-cat)
            (funcall found cargo)
            (find-flat-cat (rest cargo) found missing))))
FIND-FLAT-CAT

* (find-flat-cat '(:bicycles :flat-cat :ice)
                 (lambda (rest) (length rest))
                 (lambda () :none))
2

* (find-flat-cat '(:bicycles :ice)
                 (lambda (rest) (length rest))
                 (lambda () :none))
:NONE
```

`total-cargo` adds up its crates the usual way: each call waits for the recursive call to return, then adds its own crate.  `total-cargo/k` passes the work forward instead.  Each call makes a new continuation, a closure over its own crate and the continuation it was given, which will add the crate to a sum and pass the total on.  When the crates run out, the last continuation is called with 0, and the chain of closures unwinds into the answer.  Pass `#'identity`, which just returns its argument, and you get the number; pass a different continuation, and the same function formats the answer for you, without changing a line.

`find-flat-cat` takes two continuations, one for success and one for failure, and calls exactly one of them.  That's how continuation-passing style handles choices: no special return values to check, just the right continuation for each outcome.  One caution, though.  Every recursive call in `total-cargo/k` is a *tail call*, the last thing its caller does, but the Standard doesn't require implementations to optimize tail calls away, so a very long list can still exhaust the stack.  Chapter 1.11 covers tail calls.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-12-partial-application/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-14-y-combinator/">Next &raquo;</a><li>
</ul>
