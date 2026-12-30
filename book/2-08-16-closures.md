<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Generators and Gatherers Are Closures</li>
</ol>

## Exercise 2.8.16

# Generators and Gatherers Are Closures


A generator is a function with private state: each call returns the next element and moves its position on.  A gatherer is the same, the other way round.  In Common Lisp, a function with private state is a closure, from Chapter 1.10, so you can write both without Series at all.  Series' own generators are built from closures too, though with more machinery.

Appendix B quotes an observation by Pavel Curtis about such closures: when one is made and used entirely inside one lexical scope, and never escapes it, a compiler can keep its variables on the stack instead of the heap, and can even compile its calls into the surrounding code.  Curtis called that optimization *let eversion*.  The Standard's nearest equivalent is the `dynamic-extent` declaration, which tells the compiler that a value won't outlive the scope that made it, so that it may be allocated on the stack; an implementation is free to ignore the declaration, and a value that escapes anyway is undefined behaviour.

### In the REPL

```lisp
(defun make-list-generator (list)
  "Return a closure that returns the next element of LIST on each call, or
DEFAULT when there are none left."
  (lambda (&optional default)
    (if list (pop list) default)))

(defun make-sum-gatherer ()
  "Return two closures: one that adds a number to a running total, and one
that returns the total."
  (let ((total 0))
    (values (lambda (number) (incf total number))
            (lambda () total))))

(let ((next (make-list-generator '("count" "listen" "remember"))))
  (list (funcall next) (funcall next) (funcall next) (funcall next :none)))

(multiple-value-bind (add result) (make-sum-gatherer)
  (dolist (amount '(120 35))
    (funcall add amount))
  (funcall result))

(defun count-lessons (lessons)
  "Return how many of LESSONS there are, with a generator that never leaves this function."
  (let ((next (make-list-generator lessons))
        (count 0))
    (declare (dynamic-extent next))
    (loop while (funcall next) do (incf count))
    count))

(count-lessons '("count" "listen" "remember" "lie" "survive"))
```

### What You Should See

```lisp
* (defun make-list-generator (list)
    "Return a closure that returns the next element of LIST on each call, or
DEFAULT when there are none left."
    (lambda (&optional default)
      (if list (pop list) default)))
MAKE-LIST-GENERATOR

* (defun make-sum-gatherer ()
    "Return two closures: one that adds a number to a running total, and one
that returns the total."
    (let ((total 0))
      (values (lambda (number) (incf total number))
              (lambda () total))))
MAKE-SUM-GATHERER

* (let ((next (make-list-generator '("count" "listen" "remember"))))
    (list (funcall next) (funcall next) (funcall next) (funcall next :none)))
("count" "listen" "remember" :NONE)

* (multiple-value-bind (add result) (make-sum-gatherer)
    (dolist (amount '(120 35))
      (funcall add amount))
    (funcall result))
155

* (defun count-lessons (lessons)
    "Return how many of LESSONS there are, with a generator that never leaves this function."
    (let ((next (make-list-generator lessons))
          (count 0))
      (declare (dynamic-extent next))
      (loop while (funcall next) do (incf count))
      count))
COUNT-LESSONS

* (count-lessons '("count" "listen" "remember" "lie" "survive"))
5
```

`make-list-generator` closes over its `list` argument and pops it on each call, so the closure's state is the rest of the list, and it returns the default once the list is empty.  `make-sum-gatherer` returns two closures over one `total`, one to add and one to read, which is all a gatherer is.

`count-lessons` makes a generator, uses it, and drops it, all inside one function, and says so with `dynamic-extent`.  In this case, the closure itself was made by another function, so the declaration doesn't help, because the closure was already on the heap when it was returned; a closure made with `lambda` right there, in the `let`, is what SBCL can put on the stack.  The answer is 5 either way.  This is the kind of situation Curtis meant: the generator is local, and if a compiler could see it, it could do what Series does to series expressions, and turn the generator into a variable and a few lines of loop.

The next exercise uses closures for a different purpose: to keep state without ever changing it.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-15-gatherers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-17-state-monad/">Next &raquo;</a><li>
</ul>
