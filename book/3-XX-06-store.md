<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-30):</strong> This was Exercise 3.11.6 of Vector Databases, before the chapter was recast as a Case Study and Project (<code>3-11-00-vector-databases.md</code>), where its material goes to Stage 3. This file is no longer linked from the book. It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">An In-Memory Store</li>
</ol>

## Exercise 3.11.6

# An In-Memory Store


A vector database keeps three things for each record: an identifier, the vector, and the payload, whatever the record holds besides its vector.  It checks that every vector has the right number of dimensions as it's added, so that a search can't compare vectors of different lengths, and it lets the caller choose the distance for each search.  This exercise wraps the brute-force search in a small class that does those things, which is the shape of every vector store, however it searches.

The vectors are kept in one adjustable vector, and the records in another, at the same indices, so that a search can run over the vectors alone, which is how real stores lay them out: contiguous vectors are faster to scan than vectors scattered through records.

Add to the end of `vectors.lisp`:

```lisp
(defclass vector-store ()
  ((dimensions :initarg :dimensions :reader dimensions
               :documentation "How many dimensions every vector in the store has.")
   (vectors :initform (make-array 0 :adjustable t :fill-pointer t) :reader store-vectors
            :documentation "The stored vectors, in the order they were added.")
   (records :initform (make-array 0 :adjustable t :fill-pointer t) :reader store-records
            :documentation "Each stored vector's record, at the same index as its vector."))
  (:documentation "An in-memory vector store, searched by brute force."))

(defun add-record (store record vector)
  "Add RECORD with VECTOR to STORE, signalling an error if VECTOR has the wrong number of dimensions; return the record's index."
  (unless (= (length vector) (dimensions store))
    (error "This store holds vectors of ~D dimensions, not ~D." (dimensions store) (length vector)))
  (vector-push-extend vector (store-vectors store))
  (vector-push-extend record (store-records store)))

(defun search-store (store query k &key (distance #'euclidean-distance))
  "Return the K records of STORE whose vectors are nearest to QUERY by DISTANCE, as conses of record and distance, nearest first."
  (mapcar (lambda (pair) (cons (aref (store-records store) (car pair)) (cdr pair)))
          (nearest query (loop for i below (length (store-vectors store)) collect i) k
                   :key (lambda (i) (aref (store-vectors store) i))
                   :distance distance)))

(defun notebook-store ()
  "Return a vector store of the notebook entries, with each entry's keyword and description as its record."
  (let ((store (make-instance 'vector-store :dimensions (length *topics*))))
    (dolist (entry *entries* store)
      (add-record store (list (entry-name entry) (entry-description entry)) (entry-vector entry)))))
```

### In the REPL

```lisp
(load "vectors.lisp")

(defparameter *store* (notebook-store))

(length (store-vectors *store*))

(search-store *store* (make-topic-vector 0 0.8 0.2 0.3 0) 2)

(search-store *store* (make-topic-vector 0.8 0 0 0 0.3) 2 :distance #'cosine-distance)

(add-record *store* (list :short "Too short.") (make-topic-vector 0.5 0.5 0.5 0.5 0.5))

(add-record *store* (list :short "Too short.") #(0.5 0.5))
```

### What You Should See

```lisp
* (load "vectors.lisp")
T

* (defparameter *store* (notebook-store))
*STORE*

* (length (store-vectors *store*))
12

* (search-store *store* (make-topic-vector 0 0.8 0.2 0.3 0) 2)
(((:TAXES "Governments, taxes, and who pays for both.") . 0.17320509)
 ((:DEBTS "Paying debts, and the freedom that comes of owing nothing.")
  . 0.24494898))

* (search-store *store* (make-topic-vector 0.8 0 0 0 0.3) 2 :distance #'cosine-distance)
(((:LOVERS "Treating a lover kindly, and keeping promises to one.")
  . 0.042232275)
 ((:CHILDREN "Raising children, and what they owe their parents.")
  . 0.07089394))

* (add-record *store* (list :short "Too short.") (make-topic-vector 0.5 0.5 0.5 0.5 0.5))
12

* (add-record *store* (list :short "Too short.") #(0.5 0.5))
;; Error (SIMPLE-ERROR): This store holds vectors of 5 dimensions, not 2.
```

Each result is the record, keyword and description, with its distance.  A query about money with some war and history finds taxes and debts; one about love with some food finds lovers and children, by cosine distance.  Adding a thirteenth record returned its index, 12, and adding one with two dimensions was refused.

The store searches by index, and turns indices back into records only for the k results, so the search itself touches nothing but vectors.  That separation is what lets a real vector database keep its vectors in one block of memory, or on disk, laid out for fast scanning, and the records anywhere else, such as in an ordinary table of a relational database, joined to the vectors by identifier.

<ul class="pager">
  <li class="previous"><a href="/book/3-XX-05-brute-force/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-XX-07-filtering/">Next &raquo;</a><li>
</ul>
