<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Delegation</li>
</ol>

## Exercise 2.10.16

# Delegation

A coroutine often wants to hand its work to another coroutine for a while: yield everything that the other one yields, and then go on.  With a function, you would just call it.  A compiled coroutine can't do that, since a `yield` in one coroutine stops that coroutine and no other, so you would have to resume the second in a loop, and yield its values again as your own.

`yield-from` is that loop.  It passes each value from the inner coroutine out, and each value that comes in from `resume` back down to it, and when the inner coroutine is done, its last value becomes the value of the `yield-from` form.  In the meantime, the outer coroutine might as well not be there.

As it's only another form translated into ones that Fermata already has, it takes a single method, and its name in `must-convert-p`.  In `coroutines.lisp`, replace the function:

```lisp
(defun must-convert-p (form)
  "Return true if FORM can't be left as it is."
  (contains-p '(yield yield-from return return-from) form))
```

And add to the end of the file:

```lisp
;;; Delegation

(defmethod convert-form ((operator (eql 'yield-from)) form k)
  "Convert a YIELD-FROM as a LOOP that resumes the inner coroutine until it's done."
  (let ((inner (gensym "INNER")) (sent (gensym "SENT")) (value (gensym "VALUE")))
    (convert `(let ((,inner ,(second form)) (,sent nil))
                (loop
                  (let ((,value (resume ,inner ,sent)))
                    (when (done-p ,inner) (return ,value))
                    (setq ,sent (yield ,value)))))
             k)))
```

### In the REPL

```lisp
(load "coroutines.lisp")

(defun ask (question)
  "Return a coroutine that yields QUESTION until it gets an answer, and finishes with it."
  (coroutine ()
    (let ((answer nil))
      (loop
        (setq answer (yield question))
        (when answer (return answer))))))

(let ((interview (coroutine ()
                   (let* ((name (yield-from (ask :name?)))
                          (trade (yield-from (ask :trade?))))
                     (list name trade)))))
  (list (resume interview) (resume interview nil) (resume interview :joel)
        (resume interview :farmer)))

(defun leaves (tree)
  "Return a coroutine that yields the leaves of TREE, from left to right."
  (coroutine ()
    (if (listp tree)
        (dolist (branch tree)
          (yield-from (leaves branch)))
        (yield tree))))

(collect-values (leaves '(alpha (bravo (charlie delta)) () (((echo))))))

(take 2 (leaves '((alpha bravo) (charlie (delta)))))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defun ask (question)
    "Return a coroutine that yields QUESTION until it gets an answer, and finishes with it."
    (coroutine ()
      (let ((answer nil))
        (loop
          (setq answer (yield question))
          (when answer (return answer))))))
ASK

* (let ((interview (coroutine ()
                     (let* ((name (yield-from (ask :name?)))
                            (trade (yield-from (ask :trade?))))
                       (list name trade)))))
    (list (resume interview) (resume interview nil) (resume interview :joel)
          (resume interview :farmer)))
(:NAME? :NAME? :TRADE? (:JOEL :FARMER))

* (defun leaves (tree)
    "Return a coroutine that yields the leaves of TREE, from left to right."
    (coroutine ()
      (if (listp tree)
          (dolist (branch tree)
            (yield-from (leaves branch)))
          (yield tree))))
LEAVES

* (collect-values (leaves '(alpha (bravo (charlie delta)) () (((echo))))))
(ALPHA BRAVO CHARLIE DELTA ECHO)

* (take 2 (leaves '((alpha bravo) (charlie (delta)))))
(ALPHA BRAVO)
```

The interview delegates twice.  The question about the name is asked again when you answer with `nil`, by a loop that belongs to `ask` and isn't visible anywhere in the interview, and when `ask` finishes with `:joel`, that's what `name` is bound to.  The next question comes back from the same `resume`.

`leaves` is recursive.  Each branch gets a coroutine of its own, made by the same function, and each of them delegates to the coroutines for its own branches, as deep as the tree goes.  Ordinary recursion over a tree, from Exercise 1.11.6, visits all of it before it returns.  This one is spread out over time, and stops at every leaf until somebody asks for the next, so `take` never gets as far as `charlie`.

A coroutine on a thread has no need for any of this.  Its `yield` works from inside any function, so an ordinary recursive function that calls `yield` at each leaf does the same job, in the same coroutine, with the recursion kept on the thread's own stack.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-15-survives/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-17-same-fringe/">Next &raquo;</a><li>
</ul>
