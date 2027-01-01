<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">What It Says About Itself</li>
</ol>

## Extra Credit Project 3.11.5

# What It Says About Itself

<!-- Replayed on 2027-01-01 with SBCL 2.7.0, CL-ISAAC 2.1.0, cl-falsify 0.1.2 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04, as an ordinary user, against a snapshot of the finished project.  Every number comes from a seed and the dist.  Changed from the outline: the words come from the names of each project's systems, which are in systems.txt, not from its description, which is only in its downloaded release; the method is the same, and a reader who wants descriptions can read them from each system's definition with ASDF, once the releases are installed. -->

A library that nobody uses yet has no vector in Stage 2's atlas, so Pete has nothing to say about it, and, as Stage 4 found, a recommender built on use only makes the popular more popular.  But every library says something about itself, even before anyone uses it, and the least it says is its name.  Quicklisp's index has the name of every system in every project: `drakma-async`, `chirp-drakma`, `cl-json-pointer`.  The words in them are a second kind of likeness, by what the authors called things.

Vectors from words can be made the same way as vectors from users: give each word a random signature, and make a project's vector the sum of its words' signatures.  Some words say more than others: `json` is in many projects' names, and `falsify` in one, so each word's signature is weighted by how rare it is, by the logarithm of how many projects there are over how many have the word, a weighting called *inverse document frequency*, which Chapter 3.12 comes back to.  And some words say nothing at all, such as `cl`, `lisp` and `test`, and are left out.

Then there are two lists of suggestions, from two kinds of likeness, and their scores don't mean the same thing: a cosine of 0.3 between two libraries' users and 0.3 between their names are different amounts of evidence.  So they're joined by rank instead, by *reciprocal rank fusion*, from the Case Study: each library scores one over sixty plus its rank in each list that it's in, and the totals are sorted.  A weight on the list of names says how much to trust it, and you'll choose it as Stage 4 chose its settings, on the tuning set, and then test the choice, once, pair by pair.

### In the File

Add `(:file "names")` after `(:file "smaller")`, in both systems in `pete.asd`, and the new exports:

```lisp
   #:memory-needed
   ;; What its name says
   #:name-words
   #:project-words
   #:make-name-atlas
   #:fuse-ranks
   #:fused-guesser))
```

Create `src/names.lisp`.  A name atlas is an ordinary atlas, so `like` and `suggest` work on it unchanged, with a vector for every project in the dist, used or not.

```lisp
;;;; src/names.lisp

(in-package #:pete)

;;; What its name says: a second kind of likeness, for libraries that
;;; nobody uses yet

(defparameter *noise-words* '("cl" "lisp" "common" "test" "tests" "asdf" "system")
  "Words in systems' names that say nothing about what a library does.")

(defun name-words (name)
  "Return the words in the system name NAME, split wherever there's something other than a letter or a digit, in lower case, leaving out noise words and single letters."
  (remove-if (lambda (word)
               (or (< (length word) 2) (member word *noise-words* :test #'string=)))
             (uiop:split-string (string-downcase name)
                                :separator (remove-if #'alphanumericp
                                                      (remove-duplicates (string-downcase name))))))

(defun project-words (index)
  "Return a hash table from each project in INDEX to the words in the names of all of its systems."
  (let ((words (make-hash-table :test 'equal)))
    (maphash (lambda (system project)
               (dolist (word (name-words system))
                 (pushnew word (gethash project words) :test #'string=)))
             (index-project-of index))
    words))

(defun make-name-atlas (index &key (dimensions 2048) (seed 1))
  "Return an atlas of every project in INDEX, used or not, with a vector for each: the sum of the signatures of the words in its systems' names, each weighted by how rare the word is, as the logarithm of how many projects there are over how many have it."
  (let* ((words (project-words index))
         (counts (make-hash-table :test 'equal))
         (projects (index-projects index))
         (n (length projects)))
    (maphash (lambda (project list)
               (declare (ignore project))
               (dolist (word list) (incf (gethash word counts 0))))
             words)
    (let ((atlas (%make-atlas :names (make-array n :adjustable t :fill-pointer n :initial-contents projects)
                              :rows (make-array n :adjustable t :fill-pointer n)
                              :sums (make-array n :adjustable t :fill-pointer n)
                              :popularity (make-array n :adjustable t :fill-pointer n)
                              :dimensions dimensions :weighting nil :seed seed)))
      (loop for project across projects
            for row from 0
            do (let ((sum (make-vec dimensions)))
                 (dolist (word (gethash project words))
                   (add-into sum (signature word dimensions seed)
                             (coerce (log (/ n (gethash word counts))) 'single-float)))
                 (setf (gethash project (atlas-row-of atlas)) row
                       (aref (atlas-sums atlas) row) sum
                       (aref (atlas-rows atlas) row) (normalize sum)
                       (aref (atlas-popularity atlas) row) (length (users index project)))))
      atlas)))

(defun fuse-ranks (lists &key (k 10) (constant 60) (weights (make-list (length lists) :initial-element 1)))
  "Join LISTS of names, each best first, by reciprocal rank fusion: each name scores one over CONSTANT plus its rank in each list it's in, times that list's weight in WEIGHTS, and the K with the highest totals win.  Only ranks are used, so lists whose scores mean different things can be joined."
  (let ((scores (make-hash-table :test 'equal)))
    (loop for list in lists
          for weight in weights
          do (loop for name in list
                   for rank from 1
                   do (incf (gethash name scores 0) (/ weight (+ constant rank)))))
    (let ((best '()))
      (maphash (lambda (name score) (setf best (keep-best best score name k))) scores)
      (mapcar #'cdr best))))

(defun fused-guesser (atlas names &key (boost 0.02) (depth 50) (weight 1))
  "Return a function that guesses ten libraries from the ones it's given, joining the DEPTH best by who uses them, from ATLAS, with the DEPTH best by their names, from NAMES, whose ranks count WEIGHT times as much."
  (lambda (known)
    (fuse-ranks (list (mapcar #'car (suggest atlas known depth :boost boost))
                      (mapcar #'car (suggest names known depth)))
                :weights (list 1 weight))))
```

Create `tests/names.lisp`:

```lisp
;;;; tests/names.lisp

(in-package #:pete/tests)

(def-suite names :in pete :description "Names, and joining by rank.")

(in-suite names)

(test words-in-names
  "Names split into words, without noise words or single letters."
  (is (equal '("json" "pointer") (name-words "cl-json-pointer")))
  (is (equal '("hunchentoot" "cgi") (name-words "hunchentoot-cgi/test"))))

(test fusing-favours-what-both-lists-agree-on
  "A name ranked well in two lists beats one ranked first in only one."
  (is (string= "b" (first (fuse-ranks '(("a" "b") ("c" "b")) :k 3)))))
```

### In the REPL

Split a name into words; make the name atlas, and ask what's like Drakma by name, and like cl-falsify, which Stage 8 had nothing to say about; make Stage 4's split again, and try five weights for the names on the tuning set; then, on the test set, find the hit rate of names alone, and compare names and use, joined with equal weights, with Stage 4's recommender, pair by pair; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(name-words "cl-json-pointer")

(defparameter *index* (read-index))

(gethash "drakma" (project-words *index*))

(defparameter *names* (make-name-atlas *index*))

(like *names* "drakma" 5)

(gethash "cl-falsify" (project-words *index*))

(like *names* "cl-falsify" 5)

(defparameter *build* nil)

(defparameter *tune* nil)

(defparameter *test* nil)

(progn
  (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
  (length *test*))

(defparameter *tuning* (make-atlas *index* :projects *build* :dimensions 2048
                                           :weighting #'uniform-weight))

(defparameter *tuning-cases* (hidden-cases *index* *tune* *tuning*))

(loop for weight in '(0 0.1 0.25 0.5 1)
      collect (list weight (float (hit-rate (hits (fused-guesser *tuning* *names* :weight weight)
                                                  *tuning-cases*)))))

(defparameter *atlas*
  (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                      :dimensions 2048 :weighting #'uniform-weight))

(defparameter *final* (hidden-cases *index* *test* *atlas*))

(defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))

(float (hit-rate (hits (vector-guesser *names*) *final*)))

(paired-difference (hits (fused-guesser *atlas* *names* :weight 1) *final*) *ours*)

(in-package :cl-user)

(asdf:test-system "pete")
```

### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete]........
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (name-words "cl-json-pointer")
("json" "pointer")

* (defparameter *index* (read-index))
*INDEX*

* (gethash "drakma" (project-words *index*))
("drakma")
T

* (defparameter *names* (make-name-atlas *index*))
*NAMES*

* (like *names* "drakma" 5)
(("drakma-async" . 0.7293338) ("oxenfurt" . 0.48361003) ("chirp" . 0.4703102)
 ("north" . 0.4478275) ("collectors" . 0.06836031))

* (gethash "cl-falsify" (project-words *index*))
("falsify")
T

* (like *names* "cl-falsify" 5)
(("kl-verify" . 0.06794079) ("cl-strings" . 0.066406906)
 ("aserve" . 0.063477434) ("portable-threads" . 0.059481755)
 ("cl-ipfs-api2" . 0.05494417))

* (defparameter *build* nil)
*BUILD*

* (defparameter *tune* nil)
*TUNE*

* (defparameter *test* nil)
*TEST*

* (progn
    (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
    (length *test*))
489

* (defparameter *tuning* (make-atlas *index* :projects *build* :dimensions 2048
                                             :weighting #'uniform-weight))
*TUNING*

* (defparameter *tuning-cases* (hidden-cases *index* *tune* *tuning*))
*TUNING-CASES*

* (loop for weight in '(0 0.1 0.25 0.5 1)
        collect (list weight (float (hit-rate (hits (fused-guesser *tuning* *names* :weight weight)
                                                    *tuning-cases*)))))
((0 0.50282484) (0.1 0.49717513) (0.25 0.45762712) (0.5 0.42937854)
 (1 0.3502825))

* (defparameter *atlas*
    (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                        :dimensions 2048 :weighting #'uniform-weight))
*ATLAS*

* (defparameter *final* (hidden-cases *index* *test* *atlas*))
*FINAL*

* (defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))
*OURS*

* (float (hit-rate (hits (vector-guesser *names*) *final*)))
0.06806283

* (paired-difference (hits (fused-guesser *atlas* *names* :weight 1) *final*) *ours*)
-21/191
-32/191
-10/191

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (asdf:test-system "pete")

Running test suite PETE
 Running test suite INDEX
  Running test PROJECTS-NOT-SYSTEMS ..
  Running test USERS-ARE-COUNTED ..
  Running test UNKNOWN-SYSTEMS-ARE-IGNORED .
  Running test TESTS-ARE-LEFT-OUT ..
 Running test suite INDEX
 Running test suite VECTORS
  Running test COSINES-OF-KNOWN-ANGLES ...
  Running test SIGNATURES-REPEAT ..
  Running test SIGNATURES-ARE-NEARLY-ORTHOGONAL .
  Running test ATLASES-HOLD-EVERY-LIBRARY ..
 Running test suite VECTORS
 Running test suite NEAREST
  Running test NEAREST-AGREES-WITH-SORTING .
  Running test LIKE-LEAVES-ITSELF-OUT .
  Running test FILTERING-FIRST-KEEPS-K ..
 Running test suite NEAREST
 Running test suite EVALUATE
  Running test SPLITS-COVER-EVERY-PROJECT-ONCE ..
  Running test HIT-RATES-COUNT-HITS ..
  Running test IDENTICAL-GUESSERS-DIFFER-BY-NOTHING ...
 Running test suite EVALUATE
 Running test suite APPROXIMATE
  Running test RECALL-COUNTS-WHAT-WAS-FOUND .
  Running test GRAPH-SEARCH-FINDS-MOST-NEIGHBOURS .
  Running test HYPERPLANES-WITH-FEW-BITS-FIND-NEARLY-EVERYTHING .
 Running test suite APPROXIMATE
 Running test suite DATABASE
  Running test VECTOR-LITERALS .
  Running test WIDE-VECTORS-ARE-HALF-PRECISION ..
 Running test suite DATABASE
 Running test suite QUERY
  Running test QUERIES-BECOME-SQL ..
  Running test IMPOSSIBLE-QUERIES-ARE-REFUSED ...
 Running test suite QUERY
 Running test suite UPDATE
  Running test UPDATING-EQUALS-STARTING-OVER ..
  Running test NOTHING-CHANGES-NOTHING .
 Running test suite UPDATE
 Running test suite SMALLER
  Running test OCTETS-KEEP-THE-SHAPE ..
  Running test BITS-ARE-SIGNS .
  Running test MEMORY-IS-ARITHMETIC .
 Running test suite SMALLER
 Running test suite NAMES
  Running test WORDS-IN-NAMES ..
  Running test FUSING-FAVOURS-WHAT-BOTH-LISTS-AGREE-ON .
 Running test suite NAMES
 Did 47 checks.
    Pass: 47 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

By name, Drakma's neighbours are its family: `drakma-async`, and three projects, Oxenfurt, Chirp and North, that each have a system with `drakma` in its name, and another with `dexador`, one for each HTTP client.  That's something use can't find, and it's exactly the kind of thing that a new library's author would want to be found by.  cl-falsify's neighbours are noise, with cosines of about 0.06: no other project's name has `falsify` in it, and the only word left, once `cl` is removed, is one nobody shares.

On the tuning set, every weight on the names made the recommender worse: 50.3% with none, 49.7% with 0.1, and down to 35.0% with the names counting as much as use.  On the test set, names alone find the hidden library 6.8% of the time, and joining them with use, equally, is 11 points worse than use alone, between 5.2 and 16.8 points.

So the names don't help guess what a project depends on, and the tuning set said so before the test set was touched, which is what it's for.  It doesn't make them worthless: a project's dependencies are mostly general libraries, Alexandria and CL-PPCRE, which nothing in a project's name predicts, while the names are best at finding relatives, which is a different question.  Fusion, here, is a way of answering *both* questions in one list, and the weight is how you'd choose between them; for a library with no users, where use says nothing, names are all there is, whatever the weight.

<ul class="pager">
  <li class="previous"><a href="/book/3-11-04-smaller-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-12-00-information-retrieval/">Next &raquo;</a><li>
</ul>
