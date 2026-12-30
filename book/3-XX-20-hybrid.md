<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.20 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Extra Credit Project 3.11.5. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Hybrid Search</li>
</ol>

## Extra Credit Exercise 3.11.20

# Hybrid Search


Vectors capture what a record is about; words capture what it says.  A search for "debts" by meaning finds entries about money, including ones that never use the word, while a search by keyword finds exactly the entries that use it, including ones that use it in passing.  *Hybrid search* runs both, and merges the rankings, so that a record that does well in either, and especially in both, comes first.

Merging rankings from different measures is awkward, since a cosine distance and a count of matching words aren't on the same scale.  *Reciprocal rank fusion* sidesteps the scales: each record scores one over its rank, plus a constant, usually 60, in each ranking, and the scores are added.  Only the order of each ranking matters, which makes it robust, and it's what several vector databases use.

Create `hybrid.lisp`:

```lisp
;;;; hybrid.lisp --- combining keyword and vector rankings with reciprocal rank fusion

(defun words (text)
  "Return the lower-case words of TEXT, as a list of strings."
  (remove "" (uiop:split-string (string-downcase (remove-if (lambda (c) (find c ".,;:")) text))) :test #'string=))

(defun keyword-ranking (entries query-words)
  "Return the names of ENTRIES whose descriptions contain any of QUERY-WORDS, most matches first."
  (mapcar #'car
          (stable-sort (remove 0 (mapcar (lambda (entry)
                                           (cons (entry-name entry)
                                                 (count-if (lambda (word) (member word query-words :test #'string=))
                                                           (words (entry-description entry)))))
                                         entries)
                               :key #'cdr)
                       #'> :key #'cdr)))

(defun vector-ranking (entries query-vector k)
  "Return the names of the K ENTRIES nearest QUERY-VECTOR by cosine distance, nearest first."
  (mapcar (lambda (pair) (entry-name (car pair)))
          (nearest query-vector entries k :key #'entry-vector :distance #'cosine-distance)))

(defun fuse (rankings &key (constant 60))
  "Return the names in RANKINGS, lists of names best first, ordered by reciprocal rank fusion, with their scores."
  (let ((scores (make-hash-table)))
    (dolist (ranking rankings)
      (loop for name in ranking
            for rank from 1
            do (incf (gethash name scores 0) (/ 1.0 (+ constant rank)))))
    (sort (loop for name being the hash-keys of scores using (hash-value score) collect (list name score))
          #'> :key #'second)))
```

### In the REPL

```lisp
(load "vectors.lisp")

(load "hybrid.lisp")

(words "Paying debts, and the freedom that comes of owing nothing.")

(defparameter *query-words* '("pays" "paying" "debts"))

(defparameter *query-vector* (make-topic-vector 0 0.8 0.2 0.2 0))

(keyword-ranking *entries* *query-words*)

(vector-ranking *entries* *query-vector* 4)

(fuse (list (keyword-ranking *entries* *query-words*) (vector-ranking *entries* *query-vector* 4)))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (load "hybrid.lisp")
T

* (words "Paying debts, and the freedom that comes of owing nothing.")
("paying" "debts" "and" "the" "freedom" "that" "comes" "of" "owing" "nothing")

* (defparameter *query-words* '("pays" "paying" "debts"))
*QUERY-WORDS*

* (defparameter *query-vector* (make-topic-vector 0 0.8 0.2 0.2 0))
*QUERY-VECTOR*

* (keyword-ranking *entries* *query-words*)
(:DEBTS :TAXES)

* (vector-ranking *entries* *query-vector* 4)
(:DEBTS :TAXES :BARGAINS :PIONEERS)

* (fuse (list (keyword-ranking *entries* *query-words*) (vector-ranking *entries* *query-vector* 4)))
((:DEBTS 0.032786883) (:TAXES 0.032258064) (:BARGAINS 0.015873017)
 (:PIONEERS 0.015625))
```

The keyword search found the two entries whose descriptions use one of the words, debts and taxes, and the vector search found the four entries most about money, which include both, and bargains, which uses none of the words.  The fused ranking puts the entries found by both searches first, debts and taxes, then the ones found by only one, ranked by where they came in it.

The constant of 60 keeps a first place from counting for too much more than a second: without it, one over 1 against one over 2 would make a single first place worth as much as two second places.  Real hybrid search uses better keyword ranking than counting, *BM25*, which weighs rare words more than common ones and long documents less, and PostgreSQL's full-text search can supply it; the fusion step stays the same.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-19-quantization/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-12-00-information-retrieval/">Next &raquo;</a><li>
</ul>
