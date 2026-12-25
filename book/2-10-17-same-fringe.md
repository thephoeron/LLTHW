<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Two Trees in Step</li>
</ol>

## Exercise 2.10.17

# Two Trees in Step

Two trees have the *same fringe* if they have the same leaves in the same order, whatever their shapes.  It sounds like a simple question, and with ordinary recursion, it isn't a simple one to answer well.  You can make a list of the leaves of each tree and compare the lists, but then you visit all of both trees, even when their first leaves are already different.  To compare them one leaf at a time, you would have to be in the middle of two recursive functions at once.

That's exactly what a pair of coroutines lets you do.

### In the REPL

```lisp
(load "coroutines.lisp")

(defvar *visited* 0
  "How many leaves have been visited.")

(defun leaves (tree)
  "Return a coroutine that yields the leaves of TREE, from left to right."
  (coroutine ()
    (cond ((listp tree)
           (dolist (branch tree)
             (yield-from (leaves branch))))
          (t (incf *visited*)
             (yield tree)))))

(defun same-fringe-p (one two)
  "Return true if the trees ONE and TWO have the same leaves in the same order."
  (let ((one (leaves one)) (two (leaves two)))
    (loop
      (let ((a (resume one)) (b (resume two)))
        (cond ((and (done-p one) (done-p two)) (return t))
              ((or (done-p one) (done-p two)) (return nil))
              ((not (eql a b)) (return nil)))))))

(same-fringe-p '(1 (2 (3 4)) 5) '((1 2) (3 (4 5))))

(same-fringe-p '(1 (2 3)) '(1 2 3 4))

(defun flatten (tree)
  "Return a list of the leaves of TREE."
  (cond ((listp tree) (mapcan #'flatten tree))
        (t (incf *visited*) (list tree))))

(defun visits (compare one two)
  "Return the value of calling COMPARE on ONE and TWO, and how many leaves it visited."
  (let ((*visited* 0))
    (list (funcall compare one two) *visited*)))

(defparameter *one* (list (loop for i from 1 to 1000 collect i) 1001))

(defparameter *two* (list 1 2 (list -3 (loop for i from 4 to 1001 collect i))))

(list (visits #'same-fringe-p *one* *two*)
      (visits (lambda (one two) (equal (flatten one) (flatten two))) *one* *two*))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defvar *visited* 0
    "How many leaves have been visited.")
*VISITED*

* (defun leaves (tree)
    "Return a coroutine that yields the leaves of TREE, from left to right."
    (coroutine ()
      (cond ((listp tree)
             (dolist (branch tree)
               (yield-from (leaves branch))))
            (t (incf *visited*)
               (yield tree)))))
LEAVES

* (defun same-fringe-p (one two)
    "Return true if the trees ONE and TWO have the same leaves in the same order."
    (let ((one (leaves one)) (two (leaves two)))
      (loop
        (let ((a (resume one)) (b (resume two)))
          (cond ((and (done-p one) (done-p two)) (return t))
                ((or (done-p one) (done-p two)) (return nil))
                ((not (eql a b)) (return nil)))))))
SAME-FRINGE-P

* (same-fringe-p '(1 (2 (3 4)) 5) '((1 2) (3 (4 5))))
T

* (same-fringe-p '(1 (2 3)) '(1 2 3 4))
NIL

* (defun flatten (tree)
    "Return a list of the leaves of TREE."
    (cond ((listp tree) (mapcan #'flatten tree))
          (t (incf *visited*) (list tree))))
FLATTEN

* (defun visits (compare one two)
    "Return the value of calling COMPARE on ONE and TWO, and how many leaves it visited."
    (let ((*visited* 0))
      (list (funcall compare one two) *visited*)))
VISITS

* (defparameter *one* (list (loop for i from 1 to 1000 collect i) 1001))
*ONE*

* (defparameter *two* (list 1 2 (list -3 (loop for i from 4 to 1001 collect i))))
*TWO*

* (list (visits #'same-fringe-p *one* *two*)
        (visits (lambda (one two) (equal (flatten one) (flatten two))) *one* *two*))
((NIL 6) (NIL 2002))
```

`same-fringe-p` is an ordinary function that resumes two coroutines in turn.  Each has its own place in its own tree, however deep, and neither knows about the other.  The two trees in the first test are nothing like each other in shape, and the function never finds out.  In the second, the first tree runs out one leaf early, so one of the coroutines is done when the other isn't.

`*one*` and `*two*` each have 1,001 leaves, and differ at the third.  The coroutines visit six leaves between them, three from each tree, and stop.  Flattening the trees first visits all 2,002, and makes two lists that are thrown away as soon as the answer is known.

This problem has been used to argue for coroutines since the 1970s, because it asks for the one thing that they do and functions can't: hold on to two unfinished computations, and go back and forth between them.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-16-delegation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-18-waiting-parser/">Next &raquo;</a><li>
</ul>
