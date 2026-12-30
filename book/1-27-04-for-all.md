<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">For All, and There Exists</li>
</ol>

## Exercise 1.27.4

# For All, and There Exists

Many statements aren't about truth values, but about the members of a group: *every* member of the crew has a berth, or *some* ship in the fleet is armed.  Logic calls these two words the *quantifiers*, "for all" and "there exists", and Common Lisp has a function for each of them, along with their opposites.

### In the REPL

```lisp
(defparameter *ages* '(17 34 52 61))

(every #'plusp *ages*)

(some #'evenp *ages*)

(notany #'minusp *ages*)

(notevery #'evenp *ages*)

(some (lambda (age) (and (> age 40) age)) *ages*)

(defun adultp (age)
  (>= age 18))

(eq (notevery #'adultp *ages*)
    (some (complement #'adultp) *ages*))

(every #'adultp '())

(some #'adultp '())

(defun numbers (start end)
  "Return a list of the integers from START to END."
  (loop for n from start to end collect n))

(defun claim (n)
  (< (* n n) (* 1000 n)))

(every #'claim (numbers 1 100))

(every #'claim (numbers 1 999))

(every #'claim (numbers 1 1000))
```

### What You Should See

```lisp
* (defparameter *ages* '(17 34 52 61))
*AGES*

* (every #'plusp *ages*)
T

* (some #'evenp *ages*)
T

* (notany #'minusp *ages*)
T

* (notevery #'evenp *ages*)
T

* (some (lambda (age) (and (> age 40) age)) *ages*)
52

* (defun adultp (age)
    (>= age 18))
ADULTP

* (eq (notevery #'adultp *ages*)
      (some (complement #'adultp) *ages*))
T

* (every #'adultp '())
T

* (some #'adultp '())
NIL

* (defun numbers (start end)
    "Return a list of the integers from START to END."
    (loop for n from start to end collect n))
NUMBERS

* (defun claim (n)
    (< (* n n) (* 1000 n)))
CLAIM

* (every #'claim (numbers 1 100))
T

* (every #'claim (numbers 1 999))
T

* (every #'claim (numbers 1 1000))
NIL
```

`every` and `notany` stop as soon as they find an element that settles the question, and so do `some` and `notevery`.  `some` also returns the true value that the predicate gave it, and not just `T`, so by returning the age itself, you can find out which one it was.

The quantifiers are connected in the same way as `and` and `or` in De Morgan's laws.  To say that not every member of the crew is an adult is the same as saying that there is some member who isn't, which you can write with `complement`, a function that returns the opposite of a predicate.

The results for the empty list may come as a surprise.  "Every member of this crew is an adult" is true of a ship with no crew, because the only way for it to be false would be to find a member who isn't, and there are none.  This is called *vacuous truth*, and it's worth remembering whenever a list could turn out to be empty, since `every` will accept it without complaint.

In the last three examples, `claim` is true for each of the first 999 numbers, and then false for the next one.  A thousand successful tests aren't a proof when there are infinitely many numbers left to try---you can use `every` to prove something about the list you pass it, but nothing beyond that.  For a statement about all numbers, a single counterexample is enough to prove it false, but to prove it true, you need an argument that covers every case at once.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-03-exhaustion/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-05-primes/">Next &raquo;</a><li>
</ul>
