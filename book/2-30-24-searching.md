<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Searching the Log</li>
</ol>

## Extra Credit Exercise 2.30.24

# Searching the Log


The order log of Exercise 2.30.16 grows with every relief, and a ship's officer looking through it wants orders *like* one they remember, not only ones that match exactly.  Exercise 1.27.13 measured how alike two lists of numbers are by comparing their directions as vectors, and anything you can turn into a vector can be compared the same way.  An order is a few words, the watch, the station, who was relieved and who relieved them, and the simplest vector for a few words is a *bag of words*: one dimension for each word in the log, one in each dimension for each word the order has.  Two orders' *cosine similarity*, the dot product of their vectors divided by the product of their lengths, is 1 when they have the same words and 0 when they share none, and the most similar orders are the nearest.

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))

(setf *orders* '())

(handler-bind ((error #'continue))
  (let ((bill (plan-day)))
    (dolist (order '((first bridge rasczak) (middle engines jelal) (morning bridge carmen)
                     (forenoon engines shujumi) (afternoon bridge rico) (dog engines ace)
                     (first engines flores) (dog bridge rasczak)))
      (setf bill (apply #'relieve bill order)))))

(length *orders*)

(defun words (order)
  "Return the words of ORDER, from the order log, leaving out NIL."
  (remove nil order))

(defun bag-of-words (order vocabulary)
  "Return a vector counting each word of VOCABULARY in ORDER."
  (map 'vector (lambda (word) (count word (words order))) vocabulary))

(defun cosine (a b)
  "Return the cosine similarity of the vectors A and B."
  (let ((dot (reduce #'+ (map 'vector #'* a b)))
        (lengths (* (sqrt (reduce #'+ (map 'vector #'* a a))) (sqrt (reduce #'+ (map 'vector #'* b b))))))
    (if (zerop lengths) 0 (/ dot lengths))))

(defun similar-orders (query &key (count 3))
  "Return the COUNT orders in *ORDERS* most similar to QUERY, a list of words, with their similarities, most similar first."
  (let* ((vocabulary (remove-duplicates (mapcan (lambda (order) (copy-list (words order))) (cons query *orders*))))
         (target (bag-of-words query vocabulary)))
    (subseq (sort (mapcar (lambda (order) (list order (float (cosine target (bag-of-words order vocabulary)))))
                          *orders*)
                  #'> :key #'second)
            0 count)))

(similar-orders '(dog bridge rasczak))

(similar-orders '(engines jelal))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (load (asdf:system-relative-pathname "watch-bill" "muster.lisp"))
T

* (setf *orders* '())
NIL

* (handler-bind ((error #'continue))
    (let ((bill (plan-day)))
      (dolist (order '((first bridge rasczak) (middle engines jelal) (morning bridge carmen)
                       (forenoon engines shujumi) (afternoon bridge rico) (dog engines ace)
                       (first engines flores) (dog bridge rasczak)))
        (setf bill (apply #'relieve bill order)))))
NIL

* (length *orders*)
8

* (defun words (order)
    "Return the words of ORDER, from the order log, leaving out NIL."
    (remove nil order))
WORDS

* (defun bag-of-words (order vocabulary)
    "Return a vector counting each word of VOCABULARY in ORDER."
    (map 'vector (lambda (word) (count word (words order))) vocabulary))
BAG-OF-WORDS

* (defun cosine (a b)
    "Return the cosine similarity of the vectors A and B."
    (let ((dot (reduce #'+ (map 'vector #'* a b)))
          (lengths (* (sqrt (reduce #'+ (map 'vector #'* a a))) (sqrt (reduce #'+ (map 'vector #'* b b))))))
      (if (zerop lengths) 0 (/ dot lengths))))
COSINE

* (defun similar-orders (query &key (count 3))
    "Return the COUNT orders in *ORDERS* most similar to QUERY, a list of words, with their similarities, most similar first."
    (let* ((vocabulary (remove-duplicates (mapcan (lambda (order) (copy-list (words order))) (cons query *orders*))))
           (target (bag-of-words query vocabulary)))
      (subseq (sort (mapcar (lambda (order) (list order (float (cosine target (bag-of-words order vocabulary)))))
                            *orders*)
                    #'> :key #'second)
              0 count)))
SIMILAR-ORDERS

* (similar-orders '(dog bridge rasczak))
(((DOG BRIDGE RICO RASCZAK) 0.86602545)
 ((AFTERNOON BRIDGE RASCZAK RICO) 0.57735026)
 ((FIRST BRIDGE CARMEN RASCZAK) 0.57735026))

* (similar-orders '(engines jelal))
(((MIDDLE ENGINES FLORES JELAL) 0.70710677)
 ((FIRST ENGINES ACE FLORES) 0.35355338) ((DOG ENGINES SHUJUMI ACE) 0.35355338))
```

Eight reliefs went into the log, through the aspect, with the contract's complaints taken care of by its restart, since some of them broke it.  The order most like "dog, bridge, Rasczak" is the dog watch's relief on the bridge, Rasczak for Rico, which has all three of its words and one more, then two that share two of them, Rasczak and the bridge; the most like "engines, Jelal" is Jelal's relief of Flores at the engines, then two that share only the engines, ranked by how much of each order the shared words make up.  The vectors are tiny here, a dimension for each of the few words in the log, and Chapter 3.12's vector databases are this idea at scale, with vectors that capture more than which words appear.

### Your Own Schedule

Keep a log of your schedule's changes, and search it by similarity, with whatever words describe your changes.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-23-thousand-days/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-00-00-overview/">Next &raquo;</a><li>
</ul>
