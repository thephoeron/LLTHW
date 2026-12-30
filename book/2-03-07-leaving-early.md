<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Leaving Early</li>
</ol>

## Exercise 2.3.7

# Leaving Early


A loop that searches has two ways to finish: it finds what it's looking for, or it runs out of things to look at.  Leaving as soon as the answer is known is the one jump that structured programming keeps everywhere, because it doesn't spoil the structure: the loop still has one way in, and every way out goes to the same place, the end of the loop's block, with a value.

Common Lisp gives you early exits at three levels: `return` from a loop, `return-from` a function, and the `loop` clauses that stop by themselves, `thereis`, `always` and `never`.

### In the REPL

```lisp
(defparameter *cargo* '((:water 400) (:air 120) (:seeds 3) (:fuel 55))
  "The ship's cargo, as lists of an item and a quantity.")

(dolist (item *cargo*)
  (when (< (second item) 10)
    (return (first item))))

(defun quantity-of (name)
  "Return the quantity of NAME in *CARGO*, or NIL if there's none."
  (dolist (item *cargo*)
    (when (eq (first item) name)
      (return-from quantity-of (second item)))))

(list (quantity-of :air) (quantity-of :gold))

(loop for (name amount) in *cargo*
      thereis (and (< amount 10) name))

(loop for (nil amount) in *cargo*
      always (plusp amount))

(loop for (nil amount) in *cargo*
      never (> amount 1000))

(find-if (lambda (item) (< (second item) 10)) *cargo*)
```

### What You Should See

```lisp
* (defparameter *cargo* '((:water 400) (:air 120) (:seeds 3) (:fuel 55))
    "The ship's cargo, as lists of an item and a quantity.")
*CARGO*

* (dolist (item *cargo*)
    (when (< (second item) 10)
      (return (first item))))
:SEEDS

* (defun quantity-of (name)
    "Return the quantity of NAME in *CARGO*, or NIL if there's none."
    (dolist (item *cargo*)
      (when (eq (first item) name)
        (return-from quantity-of (second item)))))
QUANTITY-OF

* (list (quantity-of :air) (quantity-of :gold))
(120 NIL)

* (loop for (name amount) in *cargo*
        thereis (and (< amount 10) name))
:SEEDS

* (loop for (nil amount) in *cargo*
        always (plusp amount))
T

* (loop for (nil amount) in *cargo*
        never (> amount 1000))
T

* (find-if (lambda (item) (< (second item) 10)) *cargo*)
(:SEEDS 3)
```

The `dolist` stops at the seeds, the first item with fewer than 10, and returns its name; the fuel is never looked at.  `quantity-of` leaves the whole function from inside the loop, and when the loop runs out, `dolist` returns `NIL`, so a missing item gives `NIL` with no extra code.

The three `loop` clauses are searches with the exit built in.  `thereis` stops at the first true value and returns it, `always` stops at the first false test and returns `NIL`, and `never` stops at the first true test and returns `NIL`; when they get to the end, `thereis` returns `NIL`, and the other two return `T`.  `find-if`, from Part One, is the same search again, as a function.

Each of these is easier to read than the same loop with a flag variable that says "found it" and a test at the top that checks the flag, which is what a language without early exits makes you write.  You'll see that cost in Exercise 2.3.19.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-06-hidden-blocks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-08-named-loops/">Next &raquo;</a><li>
</ul>
