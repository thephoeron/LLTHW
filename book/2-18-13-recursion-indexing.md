<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-vector-lisps/">Vector Lisps</a></li>
  <li class="active">Recursion or Indexing</li>
</ol>

## Exercise 2.18.13

# Recursion or Indexing


`map` applies a function to every element of a list and returns the list of results; `filter` returns the elements for which a test is true.  In a Lisp of conses, both are written by recursion down the list, consing the results on the way back up.  In Vel that works, and copies quadratically, because each `cons` copies the results built so far.  The vector way knows how long the result of `map` must be, makes it, and fills it by index, which copies nothing; `filter` can't know its result's length in advance, but can count first, then fill.

Vel has no loops, so the index-based versions recurse on the index instead, with a helper that takes the index as an argument.  The program is a file of Vel source, loaded by a function that reads and evaluates each form in turn, as Common Lisp's `load` does.

Add to the end of `vel.lisp`:

```lisp
(defun vel-load (pathname)
  "Read and evaluate every Vel form in the file PATHNAME, in the global environment; return T."
  (with-open-file (input pathname)
    (loop with end = (list :end)
          for form = (vel-read input nil end)
          until (eq form end)
          do (vel-eval form *global*)))
  t)
```

Create `lists.vel`:

```lisp
(define (map-by-cons f list)
  (if (null list)
      '()
      (cons (f (car list)) (map-by-cons f (cdr list)))))

(define (map-by-index f list)
  (fill-mapped f list (make-list (length list)) 0))

(define (fill-mapped f list result i)
  (if (= i (length list))
      result
      (begin (set-nth i result (f (nth i list)))
             (fill-mapped f list result (+ i 1)))))

(define (filter-by-cons test list)
  (if (null list)
      '()
      (if (test (car list))
          (cons (car list) (filter-by-cons test (cdr list)))
          (filter-by-cons test (cdr list)))))

(define (count-if test list i n)
  (if (= i (length list))
      n
      (count-if test list (+ i 1) (if (test (nth i list)) (+ n 1) n))))

(define (filter-by-index test list)
  (fill-filtered test list (make-list (count-if test list 0 0)) 0 0))

(define (fill-filtered test list result i j)
  (if (= i (length list))
      result
      (if (test (nth i list))
          (begin (set-nth j result (nth i list))
                 (fill-filtered test list result (+ i 1) (+ j 1)))
          (fill-filtered test list result (+ i 1) j))))

(define (count-to n)
  (fill-count (make-list n) 0))

(define (fill-count list i)
  (if (= i (length list))
      list
      (begin (set-nth i list (+ i 1))
             (fill-count list (+ i 1)))))
```

### In the REPL

```lisp
(load "vel.lisp")

(reset-vel)

(vel-load "lists.vel")

(run-vel "(map-by-cons (lambda (x) (* x x)) '(1 2 3 4))")

(run-vel "(map-by-index (lambda (x) (* x x)) '(1 2 3 4))")

(run-vel "(filter-by-index (lambda (x) (= 0 (mod x 2))) '(1 2 3 4 5 6))")

(define-global 'numbers (vel-eval (vel-read-from-string "(count-to 500)") *global*))

(loop for (name call) in '((map-by-cons "(map-by-cons (lambda (x) (* x x)) numbers)")
                          (map-by-index "(map-by-index (lambda (x) (* x x)) numbers)")
                          (filter-by-cons "(filter-by-cons (lambda (x) (< x 400)) numbers)")
                          (filter-by-index "(filter-by-index (lambda (x) (< x 400)) numbers)"))
      collect (progn (setf *copied* 0)
                     (list name (run-vel (format nil "(length ~A)" call)) *copied*)))
```

### What You Should See

```lisp
* (load "vel.lisp")
T

* (reset-vel)
24

* (vel-load "lists.vel")
T

* (run-vel "(map-by-cons (lambda (x) (* x x)) '(1 2 3 4))")
"(1 4 9 16)"

* (run-vel "(map-by-index (lambda (x) (* x x)) '(1 2 3 4))")
"(1 4 9 16)"

* (run-vel "(filter-by-index (lambda (x) (= 0 (mod x 2))) '(1 2 3 4 5 6))")
"(2 4 6)"

* (define-global 'numbers (vel-eval (vel-read-from-string "(count-to 500)") *global*))
NUMBERS

* (loop for (name call) in '((map-by-cons "(map-by-cons (lambda (x) (* x x)) numbers)")
                            (map-by-index "(map-by-index (lambda (x) (* x x)) numbers)")
                            (filter-by-cons "(filter-by-cons (lambda (x) (< x 400)) numbers)")
                            (filter-by-index "(filter-by-index (lambda (x) (< x 400)) numbers)"))
        collect (progn (setf *copied* 0)
                       (list name (run-vel (format nil "(length ~A)" call)) *copied*)))
((MAP-BY-CONS "500" 124750) (MAP-BY-INDEX "500" 0) (FILTER-BY-CONS "399" 79401)
 (FILTER-BY-INDEX "399" 0))
```

Both versions of `map` give the same list, and the index-based `filter` keeps the even numbers.  On a list of 500 numbers, mapping by `cons` copied over a hundred thousand elements, the n²/2 of Exercise 2.18.5, and mapping by index copied none; filtering by `cons` copied as many as its result was long, squared and halved, and filtering by index, none.

The index-based versions are longer, and their helpers carry the index and the result along as arguments, the shape of a loop written as recursion.  That's typical of vector programming: the natural style is to know sizes in advance and fill by position, rather than to grow results an element at a time, and a vector Lisp rewards the first and punishes the second.  The loop that runs the comparison is Common Lisp; each line shows the function, the length of its result, and the elements it copied, and the filters keep the 399 numbers below 400.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-12-repl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-14-compiling/">Next &raquo;</a><li>
</ul>
