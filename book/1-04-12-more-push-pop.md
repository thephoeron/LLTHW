<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More Push and Pop</li>
</ol>

## Exercise 1.4.12

# More Push and Pop

Together, `push` and `pop` turn any list into a *stack*: the last element you push is the first one you pop.  This makes them handy for keeping track of work to do, or for remembering where you've been.

The place you push onto doesn't have to be a variable.  Any form that `setf` can store a value into will do, such as the `car` of a cons-cell or one of the `c...r` functions from Exercise 1.4.9.  You'll learn much more about places and `setf` in a later chapter.

### In the REPL

```lisp
(defparameter *todo* nil)

(push "write the exercise" *todo*)

(push "check the output" *todo*)

(pop *todo*)

*todo*

(defparameter *pairs* (list (list 1 2) (list 3 4)))

(push 0 (car *pairs*))

(pop (cadr *pairs*))

*pairs*
```

### What You Should See

```lisp
* (defparameter *todo* nil)
*TODO*

* (push "write the exercise" *todo*)
("write the exercise")

* (push "check the output" *todo*)
("check the output" "write the exercise")

* (pop *todo*)
"check the output"

* *todo*
("write the exercise")

* (defparameter *pairs* (list (list 1 2) (list 3 4)))
*PAIRS*

* (push 0 (car *pairs*))
(0 1 2)

* (pop (cadr *pairs*))
3

* *pairs*
((0 1 2) (4))
```

The first part of the exercise uses `*todo*` as a simple stack of tasks.  The last task you pushed is the first one popped, and the other task is still waiting in the list.

In the second part, `(push 0 (car *pairs*))` pushes onto the list stored in the car of `*pairs*`---its first element---and `(pop (cadr *pairs*))` pops from its second element.  Checking `*pairs*` afterwards shows that both changes were stored back where they came from.

What you *can't* push onto is something that isn't a place.  `(push 1 (list 2 3))` makes no sense, because there is nowhere to store the result; your Lisp will complain, and SBCL even warns you about it before it tries to run the code.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-11-pop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-13-first-rest-last/">Next &raquo;</a><li>
</ul>
