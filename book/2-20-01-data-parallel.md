<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-20-00-data-parallel-lisps/">Data-Parallel Lisps</a></li>
  <li class="active">Data-Parallel Programming</li>
</ol>

## Exercise 2.20.1

# Data-Parallel Programming


There are two ways to make a computer do more than one thing at a time.  Chapter 2.9 used the first: several threads, each running its own code, which have to be kept from interfering with each other.  The second is to have one stream of instructions, and apply each instruction to many pieces of data at once: add these sixty-five thousand numbers to those sixty-five thousand numbers, in one step.  That's *data parallelism*, and it's the kind of parallelism behind vector instructions in every modern processor, behind graphics cards, and, in the 1980s, behind the Connection Machine, whose Lisp dialects this chapter is about.

Common Lisp already has the sequential version of the idea: `map` applies a function to every element of a sequence.  The difference is only in how it runs.  `map` takes one step per element; a data-parallel machine, with one processor per element, takes one step in all.  Programs that only use whole-collection operations, map and reduce and their relatives, can run either way, which is what makes the paradigm attractive: the program says what to do to every element, and the machine decides how many to do at once.

### In the REPL

```lisp
(defparameter *readings* (vector 3 1 4 1 5 9 2 6))

(map 'vector (lambda (x) (* x 10)) *readings*)

(map 'vector #'+ *readings* #(1 1 1 1 1 1 1 1))

(reduce #'+ *readings*)

(remove-if-not #'evenp *readings*)

(defun steps-to-sum (n)
  "Return how many rounds of pairwise additions it takes to sum N numbers, if every pair is added at once."
  (if (<= n 1) 0 (1+ (steps-to-sum (ceiling n 2)))))

(mapcar #'steps-to-sum '(8 1024 65536))
```

### What You Should See

```lisp
* (defparameter *readings* (vector 3 1 4 1 5 9 2 6))
*READINGS*

* (map 'vector (lambda (x) (* x 10)) *readings*)
#(30 10 40 10 50 90 20 60)

* (map 'vector #'+ *readings* #(1 1 1 1 1 1 1 1))
#(4 2 5 2 6 10 3 7)

* (reduce #'+ *readings*)
31

* (remove-if-not #'evenp *readings*)
#(4 2 6)

* (defun steps-to-sum (n)
    "Return how many rounds of pairwise additions it takes to sum N numbers, if every pair is added at once."
    (if (<= n 1) 0 (1+ (steps-to-sum (ceiling n 2)))))
STEPS-TO-SUM

* (mapcar #'steps-to-sum '(8 1024 65536))
(3 10 16)
```

Every operation here is on a whole vector: scale every reading, add two vectors element by element, sum them, keep the even ones.  None of them says in what order the elements are handled, and the first two don't depend on any order, because each element's result depends only on that element: that independence is what lets a data-parallel machine do them all at once.

Summing is different, because the result depends on every element, but it can still be done in parallel, by adding pairs at once: eight numbers become four sums, then two, then one, in three rounds instead of seven additions one after another.  Sixty-five thousand numbers take sixteen rounds.  That *logarithmic* pattern, halving the problem every step, is how data-parallel machines do everything that combines elements, and it recurs throughout the chapter.

<ul class="pager">
  <li class="previous"><a href="/book/2-20-00-data-parallel-lisps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-02-machine/">Next &raquo;</a><li>
</ul>
