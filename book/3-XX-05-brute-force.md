<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.5 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 3. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Nearest Neighbours by Brute Force</li>
</ol>

## Exercise 3.11.5

# Nearest Neighbours by Brute Force


The *k nearest neighbours* of a query are the k vectors closest to it.  The obvious way to find them is to measure the distance from the query to every vector, and keep the k smallest: *brute force*, or *exhaustive search*.  It's exact, it works with any distance, and it costs one distance calculation per vector, each one a pass over every dimension, so a million vectors of a thousand dimensions take a billion multiplications per query.

Keeping the k smallest doesn't need a full sort.  The search keeps a list of the best k so far, sorted, and inserts each new candidate only if it's better than the worst of them; for small k, that's much cheaper than sorting everything.  The function takes the items, a function to get each item's vector, and the distance to use, so it works on any collection, and returns the neighbours with their distances, nearest first.

Add to the end of `vectors.lisp`:

```lisp
(defun nearest (query items k &key (key #'identity) (distance #'euclidean-distance))
  "Return the K items of ITEMS whose vectors, given by KEY, are nearest to QUERY by DISTANCE, as a
list of conses of item and distance, nearest first."
  (let ((best '()))
    (dolist (item items best)
      (let ((d (funcall distance query (funcall key item))))
        (when (or (< (length best) k) (< d (cdr (car (last best)))))
          (setf best (merge 'list (list (cons item d)) best #'< :key #'cdr))
          (when (> (length best) k)
            (setf best (butlast best))))))))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defparameter *query* (make-topic-vector 0.1 0.2 0.7 0.5 0))

(mapcar (lambda (pair) (list (entry-name (car pair)) (cdr pair)))
        (nearest *query* *entries* 3 :key #'entry-vector))

(mapcar (lambda (pair) (list (entry-name (car pair)) (cdr pair)))
        (nearest *query* *entries* 3 :key #'entry-vector :distance #'cosine-distance))

(mapcar (lambda (pair) (entry-name (car pair)))
        (nearest (make-topic-vector 0.6 0 0 0 0.6) *entries* 4 :key #'entry-vector))

(nearest #(1 2) '(#(0 0) #(1 1) #(5 5) #(2 2)) 2)
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defparameter *query* (make-topic-vector 0.1 0.2 0.7 0.5 0))
*QUERY*

* (mapcar (lambda (pair) (list (entry-name (car pair)) (cdr pair)))
          (nearest *query* *entries* 3 :key #'entry-vector))
((:WARS 0.26457512) (:COURAGE 0.36055514) (:SPECIALISTS 0.42426407))

* (mapcar (lambda (pair) (list (entry-name (car pair)) (cdr pair)))
          (nearest *query* *entries* 3 :key #'entry-vector :distance #'cosine-distance))
((:WARS 0.0077150464) (:COURAGE 0.08058572) (:SPECIALISTS 0.08716208))

* (mapcar (lambda (pair) (entry-name (car pair)))
          (nearest (make-topic-vector 0.6 0 0 0 0.6) *entries* 4 :key #'entry-vector))
(:FEASTS :COOKING :CHILDREN :LOVERS)

* (nearest #(1 2) '(#(0 0) #(1 1) #(5 5) #(2 2)) 2)
((#(2 2) . 1.0) (#(1 1) . 1.0))
```

A query about war and history, with a little money, finds wars first, then courage and the specialists; by cosine distance, the order is the same, but the distances are very different, since cosine ignores how strongly an entry is about its topics and looks only at their proportions, and wars has almost exactly the query's proportions.  A query about love and food finds the feasts, then cooking, lovers and children.  The last search runs on plain vectors with no key, since `nearest` takes any items.

`merge` inserts the new candidate into the sorted list in one pass, and `butlast` drops the worst when the list grows past k.  For k of 3, the list is tiny, and each candidate costs a few comparisons beyond its distance calculation, which is where the time really goes: brute-force search is as fast as its distance function, and no faster.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-04-similarity/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-06-store/">Next &raquo;</a><li>
</ul>
