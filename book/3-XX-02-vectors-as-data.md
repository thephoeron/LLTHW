<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.2 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 2. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Vectors as Data</li>
</ol>

## Exercise 3.11.2

# Vectors as Data


The chapter's data is a dozen entries from Lazarus Long's notebooks, each named by a keyword for its subject, and described here in this book's own words, not quoted.  Each gets a vector of five numbers, from 0 to 1: how much the entry is about love, money, war, history and food.  The numbers are one reader's judgement, which is the honest description of every hand-made feature vector.

Each vector is a simple vector of single-floats, the kind of vector Chapter 2.19 showed reaches any element in one step.  Every vector in a collection must have the same number of dimensions, the same features in the same order, or distances between them mean nothing, so the file defines the topics once, and checks every vector against them as the entries are made.

Make a folder called `notebooks`, and start your Lisp there.

Create `vectors.lisp`:

```lisp
;;;; vectors.lisp --- vectors, distances and nearest-neighbour search, for Lazarus Long's notebooks

(defparameter *topics* '(love money war history food)
  "The topics each notebook entry's vector measures, in order.")

(defun make-topic-vector (&rest weights)
  "Return a simple vector of WEIGHTS, as single-floats, one for each of *TOPICS*."
  (unless (= (length weights) (length *topics*))
    (error "A topic vector needs ~D weights, one for each of ~S, not ~D." (length *topics*) *topics* (length weights)))
  (map 'simple-vector (lambda (weight) (float weight 1.0)) weights))

(defparameter *entries*
  (list (list :specialists "A person should be able to do many things, not just one." (make-topic-vector 0.1 0.1 0.5 0.2 0.2))
        (list :debts "Paying debts, and the freedom that comes of owing nothing." (make-topic-vector 0.0 0.9 0.1 0.1 0.0))
        (list :bargains "A bargain both sides are glad of is the only kind worth making." (make-topic-vector 0.2 0.8 0.0 0.1 0.0))
        (list :courage "Courage, and dying well when it can't be helped." (make-topic-vector 0.3 0.0 0.8 0.3 0.0))
        (list :lovers "Treating a lover kindly, and keeping promises to one." (make-topic-vector 0.9 0.1 0.0 0.1 0.1))
        (list :cooking "A good cook, and why a meal is worth the trouble." (make-topic-vector 0.3 0.1 0.0 0.0 0.9))
        (list :history "People who forget the past, and what happens to them." (make-topic-vector 0.0 0.1 0.3 0.9 0.0))
        (list :taxes "Governments, taxes, and who pays for both." (make-topic-vector 0.0 0.7 0.3 0.4 0.0))
        (list :wars "Why wars are fought, and who wins them." (make-topic-vector 0.0 0.3 0.9 0.6 0.0))
        (list :children "Raising children, and what they owe their parents." (make-topic-vector 0.7 0.2 0.0 0.2 0.2))
        (list :feasts "Celebrating with friends, at a long table." (make-topic-vector 0.5 0.1 0.0 0.1 0.8))
        (list :pioneers "Settling new planets, and what the first settlers need." (make-topic-vector 0.1 0.3 0.3 0.7 0.3)))
  "Lazarus Long's notebook entries, each as a list of a keyword, a description in this book's words, and a topic vector.")

(defun entry-name (entry) "Return ENTRY's keyword." (first entry))

(defun entry-description (entry) "Return ENTRY's description." (second entry))

(defun entry-vector (entry) "Return ENTRY's topic vector." (third entry))
```

### In the REPL

```lisp
(load "vectors.lisp")

(length *entries*)

(entry-vector (assoc :cooking *entries*))

(mapcar #'entry-name *entries*)

(loop for topic in *topics*
      for i from 0
      collect (list topic (entry-name (first (sort (copy-list *entries*) #'> :key (lambda (entry) (svref (entry-vector entry) i)))))))

(make-topic-vector 0.5 0.5)
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (length *entries*)
12

* (entry-vector (assoc :cooking *entries*))
#(0.3 0.1 0.0 0.0 0.9)

* (mapcar #'entry-name *entries*)
(:SPECIALISTS :DEBTS :BARGAINS :COURAGE :LOVERS :COOKING :HISTORY :TAXES :WARS
 :CHILDREN :FEASTS :PIONEERS)

* (loop for topic in *topics*
        for i from 0
        collect (list topic (entry-name (first (sort (copy-list *entries*) #'> :key (lambda (entry) (svref (entry-vector entry) i)))))))
((LOVE :LOVERS) (MONEY :DEBTS) (WAR :WARS) (HISTORY :HISTORY) (FOOD :COOKING))

* (make-topic-vector 0.5 0.5)
;; Error (SIMPLE-ERROR): A topic vector needs 5 weights, one for each of (LOVE MONEY WAR HISTORY FOOD), not 2.
```

Twelve entries, each with five weights.  Asking which entry weighs each topic most picks the obvious ones: lovers for love, debts for money, wars for war, history for history, cooking for food.  A vector with the wrong number of weights is refused when it's made, which is the cheapest place to catch it: a five-number vector compared with a two-number one would give a distance, computed over the first two numbers, and no error at all.

The descriptions aren't used in the distances; they're the *payload*, what a search returns to the person who asked.  A vector database keeps both, and searches only by the vectors, which is the division the rest of the chapter keeps.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-01-vector-databases/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-03-distance/">Next &raquo;</a><li>
</ul>
