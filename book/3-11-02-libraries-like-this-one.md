<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-11-00-vector-databases/">Vector Databases</a></li>
  <li class="active">Libraries Like This One</li>
</ol>

## Project 3.11.2

# Libraries Like This One

<!-- Every transcript below was replayed on 2027-01-01 with SBCL 2.7.0, CL-ISAAC 2.1.0, cl-falsify 0.1.2, Postmodern and CLML from the 2026-12-26 Quicklisp dist, PostgreSQL 16.16 and pgvector 1.0.0 (built from its release tag), on Ubuntu 24.04, as an ordinary user who may create extensions, each stage against a snapshot of the project as it stands at the end of that stage; Stage 1 with an empty ASDF cache, and the rest with the cache that the stage before them left.  Before Stage 6, a hidden step dropped the extension and the tables, so that it starts from an empty database, as yours will.  Stage 5's comparison with CLML ran in a separate SBCL with a larger heap, as the stage shows, with CLML already compiled.  Object addresses, times, and the dots that Quicklisp prints while it loads, will be different on your computer; so will the recall of pgvector's index in Stage 6, by a point or two, since pgvector places each vector in its graph's layers at random; every other number comes from the dist of 2026-12-26 and a seed, and will be the same if your dist is that one. -->

In *The Door into Summer*, Dan Davis's cat, Petronius the Arbiter, Pete for short, has a theory: of all the doors in the house, one of them must lead to summer, and so, every winter, he insists on trying every one.  The program that you'll write in this Project is named after him, since its job is to find the door you're looking for when you don't know its name, and it tries a great many of them.

Quicklisp keeps, on your computer, a list of every system in its dist and what each one depends on.  Every line of it is a decision that somebody made about which libraries belong together, and Pete will turn those decisions into a *vector* for each library, so that libraries that are used together point the same way.  Then *what's like this one?* is a question of which vectors point nearest, and you'll answer it by looking at all of them, and then by looking at very few; find out, as Chapter 3.10 taught you to, whether the answers are any good; ask the same questions of PostgreSQL, with pgvector; give the questions a language of their own; and keep the answers up to date as the dist changes.

### Requirements

* Reads the index of systems and dependencies that Quicklisp keeps on your computer
* Gives every library a vector, worked out from who uses it, with nothing downloaded and no machine-learning model
* Answers *what's like this one?*, and *I'm using these; what am I missing?*
* Says how good its answers are, by hiding dependencies that it should be able to guess, with an interval, on dependencies that none of its tuning ever saw, and beats the ten most popular libraries at it, compared pair by pair on the same hidden dependencies
* Filters: only libraries that at least so many projects use, and never one that you already have
* Works in two ways, with the same answers: in memory, in plain Common Lisp, and in PostgreSQL with pgvector
* Finds nearly the nearest without looking at everything, and says how often it misses
* Keeps up: a new dist only adds what's new

### Tools

* SBCL with Quicklisp, whose own files are the data.  With ocicl or Ultralisp, the index is somewhere else, and Stage 1 shows where.
* **CL-ISAAC** (BSD), for random numbers that come out the same in every Lisp, as in Chapters 3.9 and 3.10
* **cl-falsify** (MIT), for Wilson's interval and the bootstrap, as in Chapter 3.10
* **CLML** (LLGPL), by Mathematical Systems Inc. and others, for its locality-sensitive hashing, to compare with in Stage 5.  It's large, and it needs SBCL started with a heap of at least 2,560 megabytes to compile; nothing else in the Project depends on it.
* **PostgreSQL** (PostgreSQL Licence), any version that pgvector supports, 16 here, with **pgvector** (PostgreSQL Licence), by Andrew Kane, version 0.8.2 or later, which fixed CVE-2026-3172, a buffer overflow in parallel HNSW index builds; 1.0.0 came out on 2026-12-08.  Your distribution may package it as `postgresql-16-pgvector`; otherwise, it builds from its source with `make` and `make install`, against PostgreSQL's development headers.
* **Postmodern** (zlib), by Marijn Haverbeke and others, to talk to PostgreSQL, as in Chapter 2.13
* **FiveAM** (BSD), for the tests
* Commercial variant, for Stages 6 and 7: **LispWorks Enterprise 8.1**, whose Common SQL connects to PostgreSQL through an interface of its own, as well as through ODBC.  Since Stage 6 sends every vector to the database as text, and reads the answers back as ordinary columns, the same SQL works through Common SQL's `sql:query`, with the vector as a string; TODO(verify): not run, since the workspace has no LispWorks, and the connection's arguments, and how Common SQL passes a parameter, are to be checked against Chapter 23 of the LispWorks User Guide.

Every Lisp library is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/pete/`.

### Building It

#### Stage 1: Reading the Index

Quicklisp keeps a dist's index of systems in `systems.txt`, in the dist's folder, and Ultralisp, added as a second dist, keeps one of its own, in its own folder, which `systems-file` finds when you give it the dist's name, `"ultralisp"`; ocicl keeps no such index, so with it you'd read Quicklisp's or Ultralisp's.<!-- TODO(verify): that ocicl keeps no local index of every system and its dependencies. -->  The index has one line for each system, giving its project, the file that defines it, its name, and the names of the systems it depends on, separated by spaces.  A project is a release, such as `drakma`, which may have several systems, such as `drakma` and `drakma-test`; a library, for Pete, is a project that some other project depends on.

Two decisions make the data mean what you want it to.  Dependencies are between projects, not systems, so that a project's own systems depending on each other don't make it its own best friend.  And a project's tests are left out, since a test suite depends on its test framework and on whatever it needs to exercise the library, and that says little about what the library is for.  A test system, here, is one whose name ends in `test` or `tests`, after a slash, a hyphen or a dot, which is how nearly every project names them; a few don't, and will be counted as the projects' real dependencies.

##### In the File

Make a folder called `pete` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `pete.asd`:

```lisp
;;;; pete.asd

(asdf:defsystem "pete"
  :description "Libraries like this one, from who uses them."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "index"))))
  :in-order-to ((test-op (test-op "pete/tests"))))

(asdf:defsystem "pete/tests"
  :description "Tests for Pete."
  :depends-on ("pete" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "index"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :pete :pete/tests))
               (error "Pete's tests failed."))))
```

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:pete
  (:use #:cl)
  (:export
   ;; The index
   #:index
   #:systems-file
   #:test-system-p
   #:read-index
   #:index-projects
   #:dependencies
   #:users
   #:libraries
   #:most-used
   #:project-of))
```

Create `src/index.lisp`.  `systems-file` asks Quicklisp where the dist keeps its index, through `uiop:symbol-call`, so that Pete doesn't have to depend on Quicklisp itself to be compiled.  Lines are read with their carriage returns removed, in case the file came from Windows.

```lisp
;;;; src/index.lisp

(in-package #:pete)

;;; Quicklisp's index of systems: who depends on what

(defstruct (index (:constructor %make-index))
  "What every project in a dist depends on: DEPENDENCIES maps a project's name to the names of the other projects it needs, USERS maps a library's name to the names of the projects that need it, and PROJECT-OF maps each system's name to its project's."
  (dependencies (make-hash-table :test 'equal))
  (users (make-hash-table :test 'equal))
  (project-of (make-hash-table :test 'equal)))

(defun systems-file (&optional (dist "quicklisp"))
  "Return the path of the index of systems that Quicklisp keeps for DIST."
  (merge-pathnames "systems.txt"
                   (uiop:symbol-call :ql-dist :base-directory
                                     (uiop:symbol-call :ql-dist :find-dist dist))))

(defun split-words (line)
  "Return the words of LINE, which are separated by single spaces."
  (uiop:split-string line :separator " "))

(defun test-system-p (name)
  "True if the system called NAME looks like a project's tests, by the usual names for them: ending in test or tests, after a slash, a hyphen or a dot."
  (some (lambda (ending)
          (let ((start (- (length name) (length ending))))
            (and (plusp start) (string-equal ending name :start2 start))))
        '("/test" "/tests" "-test" "-tests" ".test" ".tests")))

(defun read-index (&optional (file (systems-file)) &key tests)
  "Read FILE, an index of systems in Quicklisp's format, one system a line: its project, its system file, its name, and the systems it depends on.  Return an index of projects, in which a project depends on another when any of its systems depends on any of the other's, and never on itself.  Systems for tests are left out, unless TESTS is true, since what a project needs to test itself says little about what it is."
  (let* ((index (%make-index))
         (project-of (index-project-of index))
         (lines '()))
    (with-open-file (in file)
      (loop for line = (read-line in nil)
            while line
            unless (or (zerop (length line)) (char= (char line 0) #\#))
              do (let ((words (split-words (string-right-trim '(#\Return) line))))
                   (setf (gethash (third words) project-of) (first words))
                   (when (or tests (not (test-system-p (third words))))
                     (push words lines)))))
    (dolist (words (nreverse lines) index)
      (let ((project (first words)))
        (multiple-value-bind (needs present) (gethash project (index-dependencies index))
          (declare (ignore needs))
          (unless present
            (setf (gethash project (index-dependencies index)) '())))
        (dolist (system (nthcdr 3 words))
          (let ((library (gethash system project-of)))
            (when (and library
                       (string/= library project)
                       (not (member library (gethash project (index-dependencies index))
                                    :test #'string=)))
              (push library (gethash project (index-dependencies index)))
              (push project (gethash library (index-users index))))))))))

(defun index-projects (index)
  "Return the names of every project in INDEX, in alphabetical order, as a vector."
  (let ((names '()))
    (maphash (lambda (name dependencies)
               (declare (ignore dependencies))
               (push name names))
             (index-dependencies index))
    (sort (coerce names 'vector) #'string<)))

(defun dependencies (index project)
  "Return the names of the projects that PROJECT needs, in INDEX."
  (values (gethash project (index-dependencies index))))

(defun users (index library)
  "Return the names of the projects in INDEX that need LIBRARY."
  (values (gethash library (index-users index))))

(defun libraries (index)
  "Return every library in INDEX, that is, every project that some other project needs, with how many need it, as a list of (NAME . USERS), the most used first."
  (let ((libraries '()))
    (maphash (lambda (name users)
               (push (cons name (length users)) libraries))
             (index-users index))
    (sort libraries (lambda (a b)
                      (or (> (cdr a) (cdr b))
                          (and (= (cdr a) (cdr b)) (string< (car a) (car b))))))))

(defun most-used (index count)
  "Return the COUNT most used libraries in INDEX, as (NAME . USERS)."
  (subseq (libraries index) 0 (min count (hash-table-count (index-users index)))))

(defun project-of (index system)
  "Return the name of the project in INDEX that the system called SYSTEM belongs to, or NIL."
  (values (gethash system (index-project-of index))))
```

Create `tests/package.lisp`, and a small index whose answers are known, `tests/tiny-systems.txt`:

```lisp
;;;; tests/package.lisp

(defpackage #:pete/tests
  (:use #:cl #:pete #:fiveam))

(in-package #:pete/tests)

(def-suite pete :description "All of Pete's tests.")

(defparameter *tiny-index*
  (asdf:system-relative-pathname "pete" "tests/tiny-systems.txt")
  "A small index, in Quicklisp's format, whose answers are known.")
```

```
# project system-file system-name [dependency1..dependencyN]
apple apple apple base
apple apple apple/tests apple base checker
base base base
checker checker checker base
pear pear pear base apple
plum plum plum base checker sb-posix
quince quince quince
```

Create `tests/index.lisp`:

```lisp
;;;; tests/index.lisp

(in-package #:pete/tests)

(def-suite index :in pete :description "Reading Quicklisp's index.")

(in-suite index)

(test projects-not-systems
  "A project depends on the projects of its systems' dependencies, never on itself, and once each."
  (let ((index (read-index *tiny-index*)))
    (is (equal '("apple" "base") (sort (copy-list (dependencies index "pear")) #'string<)))
    (is (null (dependencies index "base")))))

(test users-are-counted
  "Base is used by four projects, and the most."
  (let ((index (read-index *tiny-index*)))
    (is (equal '("base" . 4) (first (libraries index))))
    (is (= 6 (length (index-projects index))))))

(test unknown-systems-are-ignored
  "A dependency on a system outside the index, such as one built into a Lisp, is left out."
  (let ((index (read-index *tiny-index*)))
    (is (equal '("base" "checker") (sort (copy-list (dependencies index "plum")) #'string<)))))

(test tests-are-left-out
  "A project's tests don't count as what it depends on, unless asked for."
  (is (equal '("base") (dependencies (read-index *tiny-index*) "apple")))
  (is (equal '("base" "checker")
             (sort (copy-list (dependencies (read-index *tiny-index* :tests t) "apple")) #'string<))))
```

##### In the REPL

Find the index and read it; count the projects and the libraries; look at the most used, with and without tests, and at how many libraries have only one user; look at what Drakma needs, and how many projects need Drakma; count the projects with four or more dependencies, which Stage 4 will need; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(systems-file)

(defparameter *index* (read-index))

(length (index-projects *index*))

(length (libraries *index*))

(most-used *index* 12)

(most-used (read-index (systems-file) :tests t) 3)

(count 1 (libraries *index*) :key #'cdr)

(dependencies *index* "drakma")

(length (users *index* "drakma"))

(count-if (lambda (project) (>= (length (dependencies *index* project)) 4))
          (index-projects *index*))

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package cl-isaac]................................
[package pete].
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (systems-file)
#P"/home/you/quicklisp/dists/quicklisp/systems.txt"

* (defparameter *index* (read-index))
*INDEX*

* (length (index-projects *index*))
2445

* (length (libraries *index*))
1075

* (most-used *index* 12)
(("alexandria" . 769) ("cl-ppcre" . 360) ("cffi" . 289)
 ("bordeaux-threads" . 229) ("closer-mop" . 226) ("split-sequence" . 162)
 ("uiop" . 161) ("iterate" . 158) ("babel" . 149) ("local-time" . 145)
 ("documentation-utils" . 120) ("flexi-streams" . 117))

* (most-used (read-index (systems-file) :tests t) 3)
(("alexandria" . 790) ("fiveam" . 390) ("cl-ppcre" . 373))

* (count 1 (libraries *index*) :key #'cdr)
462

* (dependencies *index* "drakma")
("usocket" "puri" "flexi-streams" "cl-ppcre" "cl-base64" "cl+ssl" "chunga"
 "chipz")

* (length (users *index* "drakma"))
106

* (count-if (lambda (project) (>= (length (dependencies *index* project)) 4))
            (index-projects *index*))
864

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
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The dist of 2026-12-26 has 2,445 projects, once the ones that are nothing but tests are left out, and 1,075 of them are libraries.  Alexandria is needed by 769 projects, twice as many as the next; with tests counted, FiveAM comes second, with 390 users, nearly all of them for their tests.  At the other end, 462 libraries, 43% of them, have exactly one user, which is the first sign of a problem you'll meet again: a library that only one project uses has a vector made of one project's signature, and there's very little to go on.

#### Stage 2: A Place for Everything

Chapter 1.27 gave you vectors, and the *cosine* of the angle between two of them, the dot product over the product of their lengths: 1 when they point the same way, 0 at right angles, and -1 when they're opposite.  It doesn't care how long the vectors are, only which way they point, which is what you want when one library has 700 users and another has 3.

The obvious vector for a library is a list of who uses it: one number for each of the 2,445 projects, 1 if that project needs the library and 0 if not.  Two libraries' cosine is then how many projects use both, over the square root of the product of how many use each.  It's exact, and it's long, and nearly all of it is zeros.

So squeeze it.  Give every project a *signature*: a list of a few hundred or thousand numbers, each 1 or -1 at random, always the same for the same project, drawn from a CL-ISAAC generator seeded by a hash of the project's name.  Two different projects' signatures are nearly at right angles, since their numbers agree about half the time, and more nearly the more numbers they have.  A library's vector is the sum of the signatures of the projects that use it.  Then two libraries' dot product is the sum of their users' signatures' dot products, which is about the number of users they share, plus noise from every pair that isn't shared, and the noise shrinks as the signatures get longer.  That this works, and how long the vectors need to be, is the content of a lemma by William Johnson and Joram Lindenstrauss: a random projection into enough dimensions very nearly keeps every distance.  Built this way, one signature at a time, it's called *random indexing*, after Pentti Kanerva's work on it.

A project that uses forty libraries says less about each than a project that uses two, so each signature can be weighted, here by one over the square root of the project's number of dependencies; Stage 4 finds out whether that helps.  The collection of every library's vector is the *atlas*, which is what Pete calls it, since `space` is already a symbol in the Common Lisp package.

##### In the File

Add `(:file "vectors")` after `(:file "index")`, in both systems in `pete.asd`, and the new exports to `src/package.lisp`, in place of its last line:

```lisp
   #:project-of
   ;; Vectors and atlases
   #:vec
   #:dot
   #:norm
   #:cosine
   #:normalize
   #:signature
   #:atlas
   #:make-atlas
   #:atlas-names
   #:atlas-dimensions
   #:library-vector
   #:similarity
   #:exact-similarity
   #:uniform-weight
   #:damped-weight))
```

Create `src/vectors.lisp`.  The vectors are single floats, declared in `dot` and `add-into`, which do nearly all the work; an atlas keeps each library's sum as well as its scaled vector, and the projects it was made from, which Stage 8 will need, in vectors that can grow.

```lisp
;;;; src/vectors.lisp

(in-package #:pete)

;;; Vectors, and the angles between them

(deftype vec () '(simple-array single-float (*)))

(defun make-vec (dimensions)
  "Return a vector of DIMENSIONS numbers, all zero."
  (make-array dimensions :element-type 'single-float :initial-element 0.0))

(defun vec (&rest numbers)
  "Return a vector of NUMBERS."
  (map 'vec (lambda (x) (coerce x 'single-float)) numbers))

(defun dot (a b)
  "Return the dot product of the vectors A and B: the sum of the products of their numbers, pair by pair."
  (declare (type vec a b) (optimize speed))
  (let ((sum 0.0))
    (declare (type single-float sum))
    (dotimes (i (length a) sum)
      (incf sum (* (aref a i) (aref b i))))))

(defun norm (a)
  "Return the length of the vector A."
  (sqrt (dot a a)))

(defun cosine (a b)
  "Return the cosine of the angle between A and B: 1 when they point the same way, 0 when they're at right angles, and -1 when they're opposite."
  (let ((lengths (* (norm a) (norm b))))
    (if (zerop lengths) 0.0 (/ (dot a b) lengths))))

(defun normalize (a)
  "Return A scaled to a length of 1, or A itself when it's all zeros."
  (let ((length (norm a)))
    (if (zerop length) a (map 'vec (lambda (x) (/ x length)) a))))

(defun add-into (sum a &optional (weight 1.0))
  "Add WEIGHT times the vector A into SUM, and return SUM."
  (declare (type vec sum a) (type single-float weight) (optimize speed))
  (dotimes (i (length sum) sum)
    (incf (aref sum i) (* weight (aref a i)))))

;;; Random signatures, the same in every Lisp

(defun name-hash (name)
  "Return a number made from NAME's letters, the same in every Lisp, by the FNV-1a method, as in Chapter 3.9."
  (let ((hash 2166136261))
    (loop for char across name
          do (setf hash (ldb (byte 32 0) (* (logxor hash (char-code char)) 16777619))))
    hash))

(defun make-generator (seed)
  "Return an ISAAC generator seeded with SEED, a non-negative integer, as in Chapter 3.9."
  (let ((generator (isaac:make-isaac-ctx)))
    (loop for i from 0 below 256
          for word = (ldb (byte 32 (* 32 i)) seed)
          do (setf (aref (isaac:isaac-ctx-randrsl generator) i) word))
    (isaac:scramble generator)))

(defun signature (name dimensions &optional (seed 0))
  "Return NAME's random signature: DIMENSIONS numbers, each 1 or -1 at random, always the same for the same NAME and SEED.  Two different names' signatures are nearly at right angles, and more nearly the more numbers they have."
  (let ((generator (make-generator (+ (name-hash name) (ash seed 32))))
        (vector (make-vec dimensions)))
    (loop for i from 0 below dimensions by 32
          do (let ((bits (isaac:rand32 generator)))
               (loop for j from i below (min dimensions (+ i 32))
                     for bit from 0
                     do (setf (aref vector j) (if (logbitp bit bits) 1.0 -1.0)))))
    vector))

;;; An atlas of libraries

(defstruct (atlas (:constructor %make-atlas))
  "Every library's vector, scaled to a length of 1, one a row of ROWS, in the order of NAMES, whose positions ROW-OF keeps; the sums of signatures they were scaled from, in SUMS; how many projects used each library, in POPULARITY; the PROJECTS they were made from; and how they were made."
  names
  (row-of (make-hash-table :test 'equal))
  rows
  sums
  popularity
  (projects (make-hash-table :test 'equal))
  dimensions
  weighting
  seed)

(defun uniform-weight (dependencies)
  "Every project counts the same."
  (declare (ignore dependencies))
  1.0)

(defun damped-weight (dependencies)
  "A project counts for less the more it depends on, as one over the square root of how many: one that needs everything says less about each thing than one that needs two."
  (/ 1.0 (sqrt dependencies)))

(defun make-atlas (index &key (projects (index-projects index)) (dimensions 512)
                              (weighting #'damped-weight) (seed 0))
  "Return an atlas of the libraries that PROJECTS use, in INDEX, with a vector of DIMENSIONS numbers for each: the sum of the signatures of the projects that use it, each weighted by WEIGHTING, a function of how many libraries that project uses, and scaled to a length of 1."
  (let ((sums (make-hash-table :test 'equal))
        (counts (make-hash-table :test 'equal)))
    (loop for project across (coerce projects 'vector)
          for needs = (dependencies index project)
          when needs
            do (let ((signature (signature project dimensions seed))
                     (weight (coerce (funcall weighting (length needs)) 'single-float)))
                 (dolist (library needs)
                   (incf (gethash library counts 0))
                   (add-into (or (gethash library sums)
                                 (setf (gethash library sums) (make-vec dimensions)))
                             signature weight))))
    (let* ((names (sort (loop for name being the hash-keys of sums collect name) #'string<))
           (n (length names))
           (atlas (%make-atlas :names (make-array n :adjustable t :fill-pointer n
                                                    :initial-contents names)
                               :rows (make-array n :adjustable t :fill-pointer n)
                               :sums (make-array n :adjustable t :fill-pointer n)
                               :popularity (make-array n :adjustable t :fill-pointer n)
                               :dimensions dimensions :weighting weighting :seed seed)))
      (loop for name in names
            for row from 0
            do (setf (gethash name (atlas-row-of atlas)) row
                     (aref (atlas-sums atlas) row) (gethash name sums)
                     (aref (atlas-rows atlas) row) (normalize (gethash name sums))
                     (aref (atlas-popularity atlas) row) (gethash name counts)))
      (loop for project across (coerce projects 'vector)
            do (setf (gethash project (atlas-projects atlas)) t))
      atlas)))

(defun library-vector (atlas name)
  "Return the vector of the library called NAME in ATLAS, or NIL if it has none."
  (let ((row (gethash name (atlas-row-of atlas))))
    (and row (aref (atlas-rows atlas) row))))

(defun similarity (atlas a b)
  "Return the cosine between the libraries called A and B in ATLAS."
  (cosine (library-vector atlas a) (library-vector atlas b)))

(defun exact-similarity (index a b &key (weighting #'damped-weight))
  "Return the cosine between the libraries called A and B as the signatures would give it with infinitely many numbers: from the projects that use both, each counted by the square of its WEIGHTING, over the same for each library alone."
  (flet ((weight (project)
           (expt (funcall weighting (length (dependencies index project))) 2)))
    (let ((users-a (users index a))
          (users-b (users index b)))
      (if (and users-a users-b)
          (/ (reduce #'+ (intersection users-a users-b :test #'string=) :key #'weight)
             (sqrt (* (reduce #'+ users-a :key #'weight)
                      (reduce #'+ users-b :key #'weight))))
          0))))
```

Create `tests/vectors.lisp`:

```lisp
;;;; tests/vectors.lisp

(in-package #:pete/tests)

(def-suite vectors :in pete :description "Vectors, signatures and atlases.")

(in-suite vectors)

(test cosines-of-known-angles
  "Cosines of vectors at known angles."
  (is (= 1.0 (pete::cosine (pete::vec 1 0) (pete::vec 2 0))))
  (is (= 0.0 (pete::cosine (pete::vec 1 0) (pete::vec 0 3))))
  (is (< (abs (- -1.0 (pete::cosine (pete::vec 1 1) (pete::vec -1 -1)))) 1e-6)))

(test signatures-repeat
  "The same name and seed give the same signature, and a different seed another."
  (is (equalp (pete::signature "drakma" 64) (pete::signature "drakma" 64)))
  (is (not (equalp (pete::signature "drakma" 64) (pete::signature "drakma" 64 1)))))

(test signatures-are-nearly-orthogonal
  "Different names' signatures of 4,096 numbers are within 0.1 of right angles."
  (is (< (abs (pete::cosine (pete::signature "drakma" 4096) (pete::signature "dexador" 4096)))
         0.1)))

(test atlases-hold-every-library
  "A atlas of the tiny index has a unit vector for each of its three libraries."
  (let ((atlas (pete::make-atlas (read-index *tiny-index*) :dimensions 64)))
    (is (= 3 (length (pete::atlas-names atlas))))
    (is (< (abs (- 1 (pete::norm (pete::library-vector atlas "base")))) 1e-5))))
```

##### In the REPL

Measure some angles by hand, small enough to draw; look at a signature, and at the cosine of two, short and long; work out the exact cosines of some pairs of libraries; make an atlas with 128 numbers a library, and one with 2,048, and compare their cosines with the exact ones; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(cosine (vec 3 4) (vec 4 3))

(cosine (vec 3 4) (vec -4 3))

(cosine (vec 1 1 0) (vec 1 1 1))

(signature "drakma" 16)

(cosine (signature "drakma" 16) (signature "dexador" 16))

(cosine (signature "drakma" 4096) (signature "dexador" 4096))

(defparameter *index* (read-index))

(defparameter *pairs*
  '(("drakma" "dexador") ("drakma" "cl-ppcre") ("hunchentoot" "clack")
    ("cffi" "cl-opengl") ("drakma" "cl-opengl") ("cl-json" "yason")))

(loop for (a b) in *pairs*
      collect (list a b (float (exact-similarity *index* a b))))

(defparameter *small* (make-atlas *index* :dimensions 128))

(defparameter *atlas* (make-atlas *index* :dimensions 2048))

(length (atlas-names *atlas*))

(loop for (a b) in *pairs*
      collect (list a b (similarity *small* a b) (similarity *atlas* a b)))

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete]..
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (cosine (vec 3 4) (vec 4 3))
0.96

* (cosine (vec 3 4) (vec -4 3))
0.0

* (cosine (vec 1 1 0) (vec 1 1 1))
0.8164966

* (signature "drakma" 16)
#(-1.0 1.0 1.0 -1.0 1.0 -1.0 -1.0 1.0 1.0 -1.0 1.0 1.0 1.0 1.0 -1.0 -1.0)

* (cosine (signature "drakma" 16) (signature "dexador" 16))
-0.25

* (cosine (signature "drakma" 4096) (signature "dexador" 4096))
0.0053710938

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *pairs*
    '(("drakma" "dexador") ("drakma" "cl-ppcre") ("hunchentoot" "clack")
      ("cffi" "cl-opengl") ("drakma" "cl-opengl") ("cl-json" "yason")))
*PAIRS*

* (loop for (a b) in *pairs*
        collect (list a b (float (exact-similarity *index* a b))))
(("drakma" "dexador" 0.036691025) ("drakma" "cl-ppcre" 0.14420374)
 ("hunchentoot" "clack" 0.032574967) ("cffi" "cl-opengl" 0.08921494)
 ("drakma" "cl-opengl" 0.0) ("cl-json" "yason" 0.014553597))

* (defparameter *small* (make-atlas *index* :dimensions 128))
*SMALL*

* (defparameter *atlas* (make-atlas *index* :dimensions 2048))
*ATLAS*

* (length (atlas-names *atlas*))
1075

* (loop for (a b) in *pairs*
        collect (list a b (similarity *small* a b) (similarity *atlas* a b)))
(("drakma" "dexador" 0.19916388 0.016129486)
 ("drakma" "cl-ppcre" 0.14594728 0.12268895)
 ("hunchentoot" "clack" -0.12434918 -6.6800497e-4)
 ("cffi" "cl-opengl" 0.028207092 0.10133319)
 ("drakma" "cl-opengl" 0.17599675 0.0151599655)
 ("cl-json" "yason" -0.087898664 0.013214246))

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
 Did 15 checks.
    Pass: 15 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Three-four-five triangles give a cosine of 0.96, nearly the same direction, and turning one a quarter of the way round gives 0.  Two signatures of 16 numbers have a cosine of -0.25, nowhere near right angles, and two of 4,096 have 0.005.

The exact cosines are small, since most pairs of libraries share few users.  Drakma and CL-PPCRE have 0.144, since many projects that fetch web pages also search what they fetch; Drakma and cl-opengl share no user at all; and Drakma and Dexador, both HTTP clients, have only 0.037.  That's the first thing to understand about likeness from use: it finds libraries that are used *together*, which are usually complements, not the ones that do the same job, which are usually used *instead* of each other.  Two JSON libraries rarely appear in the same project, and cl-json and Yason have an exact cosine of 0.015.

With 128 numbers, the atlas says that Drakma is nearly as like cl-opengl, 0.18, as like Dexador, 0.20, and more like either than like CL-PPCRE, which is noise; with 2,048, every cosine is within 0.035 of the exact one, and Drakma and cl-opengl are 0.015.  The signatures of 2,048 numbers cost 8 kilobytes for each library, about 9 megabytes for them all, and the exact lists would cost less; the point of the signatures isn't size, here, but that every library's vector has the same length, and is made by adding, which Stage 8 will use.

#### Stage 3: The Nearest Ten

To find the ten libraries nearest a vector, measure every one, and keep the best ten as you go.  It's a few lines, it's always right, and for a thousand vectors of 2,048 numbers it takes about a millisecond: two million multiplications, which is nothing to a computer.  `keep-best` keeps a short list, best first, and only merges a new score into it when it beats the worst.

*Filters* are where it gets interesting.  Asking only for libraries used by at least twenty projects can be done before the search, by passing over the others without measuring them, or after it, by searching for ten and then throwing away the ones that don't qualify.  The first always gives ten answers, if there are ten to give; the second gives however many of the ten happened to qualify, which may be none, and that's how many vector databases behave when an index does the searching, as Stage 6 will show.

To ask about several libraries at once, add their vectors, and search near the sum: a project that uses Hunchentoot, CL-WHO and Parenscript is asking about whatever those three have in common.

##### In the File

Add `(:file "nearest")` after `(:file "vectors")`, in both systems, and the new exports:

```lisp
   #:damped-weight
   ;; The nearest
   #:nearest
   #:nearest-then-filter
   #:like
   #:query-for
   #:suggest))
```

Create `src/nearest.lisp`:

```lisp
;;;; src/nearest.lisp

(in-package #:pete)

;;; The nearest ten, by looking at everything

(defun keep-best (best score item k)
  "Add (SCORE . ITEM) to BEST, a list of at most K pairs, best first, if it belongs there, and return the new list."
  (if (and (= (length best) k) (<= score (car (first (last best)))))
      best
      (let ((new (merge 'list (list (cons score item)) best #'> :key #'car)))
        (if (> (length new) k) (butlast new) new))))

(defun nearest (atlas query k &key (exclude '()) (min-users 1) (boost 0))
  "Return the K libraries in ATLAS whose vectors have the largest dot product with QUERY, as (NAME . SCORE), best first: the cosine, when QUERY has a length of 1, plus BOOST times the logarithm of how many projects use the library.  Libraries named in EXCLUDE, and those used by fewer than MIN-USERS projects, are passed over before they're measured."
  (let ((best '()))
    (loop for name across (atlas-names atlas)
          for row from 0
          for popularity = (aref (atlas-popularity atlas) row)
          unless (or (< popularity min-users)
                     (member name exclude :test #'string=))
            do (setf best (keep-best best
                                     (+ (dot query (aref (atlas-rows atlas) row))
                                        (* boost (log popularity)))
                                     name k)))
    (mapcar (lambda (pair) (cons (cdr pair) (car pair))) best)))

(defun nearest-then-filter (atlas query k &key (min-users 1))
  "Return the K nearest libraries to QUERY, and then only those used by at least MIN-USERS projects: what's left when a filter comes after the search."
  (remove-if (lambda (pair)
               (< (aref (atlas-popularity atlas) (gethash (car pair) (atlas-row-of atlas)))
                  min-users))
             (nearest atlas query k)))

(defun like (atlas name &optional (k 10) &key (min-users 1))
  "Return the K libraries most like the one called NAME in ATLAS, leaving it out."
  (let ((vector (library-vector atlas name)))
    (and vector (nearest atlas vector k :exclude (list name) :min-users min-users))))

(defun query-for (atlas names)
  "Return a question made from the libraries called NAMES: the sum of their vectors, scaled to a length of 1.  Names that ATLAS doesn't know are skipped."
  (let ((sum (make-vec (atlas-dimensions atlas))))
    (dolist (name names (normalize sum))
      (let ((vector (library-vector atlas name)))
        (when vector
          (add-into sum vector))))))

(defun suggest (atlas names &optional (k 10) &key (min-users 1) (boost 0))
  "Return the K libraries nearest to the ones called NAMES together, leaving those out, with BOOST for popularity."
  (nearest atlas (query-for atlas names) k :exclude names :min-users min-users :boost boost))
```

Create `tests/nearest.lisp`:

```lisp
;;;; tests/nearest.lisp

(in-package #:pete/tests)

(def-suite nearest :in pete :description "Exact search.")

(in-suite nearest)

(defun brute-force (atlas query k)
  "The K best names in ATLAS for QUERY, by sorting every score."
  (mapcar #'car
          (subseq (sort (map 'list (lambda (name) (cons name (pete::dot query (library-vector atlas name))))
                             (atlas-names atlas))
                        #'> :key #'cdr)
                  0 k)))

(test nearest-agrees-with-sorting
  "Keeping the best as it goes finds what sorting everything finds."
  (let* ((atlas (make-atlas (read-index *tiny-index*) :dimensions 64))
         (query (library-vector atlas "apple")))
    (is (equal (brute-force atlas query 2) (mapcar #'car (nearest atlas query 2))))))

(test like-leaves-itself-out
  "A library is never its own answer."
  (let ((atlas (make-atlas (read-index *tiny-index*) :dimensions 64)))
    (is (not (member "base" (like atlas "base" 5) :key #'car :test #'string=)))))

(test filtering-first-keeps-k
  "Filtering before the search still gives K answers when there are that many; filtering after may not."
  (let* ((atlas (make-atlas (read-index *tiny-index*) :dimensions 64))
         (query (library-vector atlas "checker")))
    (is (= 1 (length (nearest atlas query 1 :min-users 2))))
    (is (<= (length (nearest-then-filter atlas query 1 :min-users 2)) 1))))
```

##### In the REPL

Make an atlas of 2,048 numbers, and ask what's like Drakma, and like cl-opengl; ask again with the filter before the search, and then after it; ask what goes with Hunchentoot, CL-WHO and Parenscript; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(defparameter *index* (read-index))

(defparameter *atlas* (make-atlas *index* :dimensions 2048))

(like *atlas* "drakma")

(like *atlas* "cl-opengl" 5)

(like *atlas* "drakma" 10 :min-users 20)

(nearest-then-filter *atlas* (library-vector *atlas* "drakma") 10 :min-users 20)

(suggest *atlas* '("hunchentoot" "cl-who" "parenscript"))

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete]...
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *atlas* (make-atlas *index* :dimensions 2048))
*ATLAS*

* (like *atlas* "drakma")
(("yason" . 0.28202814) ("cl-json" . 0.25430214) ("url-rewrite" . 0.18219243)
 ("monkeylib-json" . 0.17121947) ("flexi-streams" . 0.1617173)
 ("ironclad" . 0.16106074) ("hunchentoot" . 0.15450673)
 ("st-json" . 0.14522316) ("crypto-shortcuts" . 0.14039107)
 ("json-mop" . 0.1329013))

* (like *atlas* "cl-opengl" 5)
(("mathkit" . 0.389942) ("defpackage-plus" . 0.22505063)
 ("cl-openal" . 0.20401801) ("glfw-blob" . 0.1921203) ("imago" . 0.17981759))

* (like *atlas* "drakma" 10 :min-users 20)
(("yason" . 0.28202814) ("cl-json" . 0.25430214) ("flexi-streams" . 0.1617173)
 ("ironclad" . 0.16106074) ("hunchentoot" . 0.15450673) ("babel" . 0.13184829)
 ("cl-base64" . 0.12285047) ("cl-ppcre" . 0.122688994) ("cxml" . 0.119627714)
 ("puri" . 0.10846721))

* (nearest-then-filter *atlas* (library-vector *atlas* "drakma") 10 :min-users 20)
(("drakma" . 1.0000002) ("yason" . 0.28202814) ("cl-json" . 0.25430214)
 ("flexi-streams" . 0.1617173) ("ironclad" . 0.16106074)
 ("hunchentoot" . 0.15450673))

* (suggest *atlas* '("hunchentoot" "cl-who" "parenscript"))
(("cl-css" . 0.16405758) ("paren-files" . 0.1507052) ("3bmd" . 0.12984434)
 ("easy-routes" . 0.12443431) ("pretty-function" . 0.123191275)
 ("cl-smtp" . 0.12036191) ("cl-mimeparse" . 0.11727563) ("drakma" . 0.1172111)
 ("cl-json" . 0.11392931) ("cl-html-parse" . 0.111871205))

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
 Did 19 checks.
    Pass: 19 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Drakma's neighbours are what you'd reach for next when you fetch things from the web: JSON, in five libraries, the URL rewriting and streams that Hunchentoot uses, Ironclad for the hashes that APIs ask for, and Hunchentoot itself; cl-opengl's are the rest of a graphics program, matrices, sound, a window library and images, with a package utility that the same authors happen to like.  Most of the list is uncanny, and some of it is luck: `monkeylib-json`, `st-json` and `crypto-shortcuts` have fewer than twenty users each, as the filter shows, and a library with a handful of users has a vector made of a handful of signatures, so a few projects that use it alongside Drakma are enough to put it near.

Filtering first gives ten libraries with at least twenty users each.  Filtering afterwards gives six, one of which is Drakma itself, which the filter-after version didn't know to leave out: the other four of the first ten had too few users.  Hunchentoot, CL-WHO and Parenscript together suggest CSS, more Parenscript, Markdown, routing, mail and MIME, Drakma and JSON, and an HTML parser: the rest of a web application.

#### Stage 4: Is It Any Good?

An answer that looks right isn't evidence.  To measure a recommender, take projects whose dependencies you know, hide one dependency of each, ask for ten suggestions from the rest, and count how often the hidden one is among them: the *hit rate at ten*.  It's a fraction of the cases, so Wilson's interval from Chapter 3.10 says how well it's known.

Three things would make the measurement worthless, and each is a trap from Chapter 3.10:

* **Testing on the training data.**  If a project's own signature is in the vectors, then its hidden dependency's vector contains that signature, and so do its other dependencies', and the recommender finds the hidden one by recognizing the project.  So the projects are split at random, before anything else, into three sets: the vectors are made from the first, the settings are chosen on the second, and the third is used once, at the end, to measure what was chosen.
* **Tuning on the test.**  Trying twenty settings and reporting the best is twenty comparisons, and the best of twenty is lucky.  The settings are chosen on the tuning set; the test set says how good the choice was.
* **Comparing unpaired.**  Two recommenders asked about the same hidden dependencies are a paired design, as in Chapter 3.10's Stage 5, and the difference between them is far better known than either hit rate alone, so the comparison is a bootstrap interval for the difference, case by case.

What to beat is the most boring recommender possible: the ten most popular libraries, whatever you're using.  It's harder to beat than it sounds, because a few libraries, as Stage 1 showed, are used by hundreds of projects each.

##### In the File

Add `"cl-falsify"` to the system's dependencies, `(:file "evaluate")` after `(:file "nearest")` in both systems, and the new exports:

```lisp
   #:suggest
   ;; Judging it
   #:split-projects
   #:hidden-cases
   #:most-popular
   #:popularity-guesser
   #:vector-guesser
   #:hits
   #:hit-rate
   #:paired-difference
   #:tune))
```

Change `nearest` and `suggest` in `src/nearest.lisp` to add a little for popularity, `boost` times the logarithm of how many projects use the library, which makes a library with a thousand users worth a little more than one with ten when their cosines are close:

```lisp
(defun nearest (atlas query k &key (exclude '()) (min-users 1) (boost 0))
  "Return the K libraries in ATLAS whose vectors have the largest dot product with QUERY, as (NAME . SCORE), best first: the cosine, when QUERY has a length of 1, plus BOOST times the logarithm of how many projects use the library.  Libraries named in EXCLUDE, and those used by fewer than MIN-USERS projects, are passed over before they're measured."
  (let ((best '()))
    (loop for name across (atlas-names atlas)
          for row from 0
          for popularity = (aref (atlas-popularity atlas) row)
          unless (or (< popularity min-users)
                     (member name exclude :test #'string=))
            do (setf best (keep-best best
                                     (+ (dot query (aref (atlas-rows atlas) row))
                                        (* boost (log popularity)))
                                     name k)))
    (mapcar (lambda (pair) (cons (cdr pair) (car pair))) best)))

(defun suggest (atlas names &optional (k 10) &key (min-users 1) (boost 0))
  "Return the K libraries nearest to the ones called NAMES together, leaving those out, with BOOST for popularity."
  (nearest atlas (query-for atlas names) k :exclude names :min-users min-users :boost boost))
```

Create `src/evaluate.lisp`:

```lisp
;;;; src/evaluate.lisp

(in-package #:pete)

;;; Is it any good?  Hide a dependency, and ask for it back.

(defun shuffled (vector seed)
  "Return a copy of VECTOR in a random order, drawn from SEED, by a Fisher-Yates shuffle."
  (let ((copy (copy-seq vector))
        (generator (make-generator seed)))
    (loop for i from (1- (length copy)) downto 1
          do (rotatef (aref copy i) (aref copy (mod (isaac:rand32 generator) (1+ i)))))
    copy))

(defun split-projects (index &key (seed 1) (build 3/5) (tune 1/5))
  "Split INDEX's projects at random, from SEED, into three vectors: BUILD of them to make vectors from, TUNE of them to choose settings on, and the rest to test on, once, at the end."
  (let* ((projects (shuffled (index-projects index) seed))
         (n (length projects))
         (a (round (* n build)))
         (b (+ a (round (* n tune)))))
    (values (subseq projects 0 a) (subseq projects a b) (subseq projects b))))

(defun hidden-cases (index projects atlas &key (seed 2) (min-dependencies 4))
  "For each of PROJECTS that depends on at least MIN-DEPENDENCIES libraries, hide one of them, chosen at random from SEED among those ATLAS knows, and return a list of cases, each (KNOWN . HIDDEN): the libraries left, and the one to guess."
  (let ((generator (make-generator seed)))
    (loop for project across projects
          for needs = (dependencies index project)
          for known-to-atlas = (remove-if-not (lambda (name) (library-vector atlas name)) needs)
          when (and (>= (length needs) min-dependencies) known-to-atlas)
            collect (let ((hidden (nth (mod (isaac:rand32 generator) (length known-to-atlas))
                                       known-to-atlas)))
                      (cons (remove hidden needs :test #'string=) hidden)))))

(defun most-popular (atlas k exclude)
  "Return the names of the K libraries in ATLAS used by the most projects, leaving out EXCLUDE."
  (let ((best '()))
    (loop for name across (atlas-names atlas)
          for row from 0
          unless (member name exclude :test #'string=)
            do (setf best (keep-best best (aref (atlas-popularity atlas) row) name k)))
    (mapcar #'cdr best)))

(defun popularity-guesser (atlas &optional (k 10))
  "Return a function that guesses the K most popular libraries, whatever it's given."
  (lambda (known) (most-popular atlas k known)))

(defun vector-guesser (atlas &key (k 10) (boost 0))
  "Return a function that guesses the K libraries nearest to the ones it's given, with BOOST for popularity."
  (lambda (known) (mapcar #'car (suggest atlas known k :boost boost))))

(defun hits (guesser cases)
  "Return a list with a 1 for each of CASES whose hidden library GUESSER guesses, and a 0 for each it misses."
  (mapcar (lambda (case)
            (if (member (cdr case) (funcall guesser (car case)) :test #'string=) 1 0))
          cases))

(defun hit-rate (hits)
  "Return the fraction of HITS that are 1, the hit rate at ten, and the limits of Wilson's 95% interval for it."
  (let ((found (count 1 hits))
        (n (length hits)))
    (multiple-value-bind (lower upper) (cl-falsify:wilson-interval found n)
      (values (/ found n) lower upper))))

(defun paired-difference (hits-a hits-b &key (seed 3))
  "Compare two guessers on the same cases, by their HITS-A and HITS-B: return how much higher A's hit rate is than B's, and the limits of a 95% bootstrap interval for the difference, resampling the cases, drawn from SEED."
  (let ((differences (mapcar #'- hits-a hits-b)))
    (multiple-value-bind (lower upper)
        (cl-falsify:bootstrap-interval differences :resamples 4000
                                                   :prng (cl-falsify:make-prng seed))
      (values (/ (reduce #'+ differences) (length differences)) lower upper))))

(defun tune (index build-projects tune-projects &key (dimensions '(128 512 2048))
                                                     (weightings (list #'uniform-weight #'damped-weight))
                                                     (boosts '(0 0.01 0.02 0.05)))
  "Try every combination of DIMENSIONS, WEIGHTINGS and BOOSTS, with vectors made from BUILD-PROJECTS, on cases hidden from TUNE-PROJECTS.  Return a list of (HIT-RATE DIMENSIONS WEIGHTING BOOST), best first."
  (let ((results '()))
    (dolist (dimension dimensions)
      (dolist (weighting weightings)
        (let* ((atlas (make-atlas index :projects build-projects :dimensions dimension
                                        :weighting weighting))
               (cases (hidden-cases index tune-projects atlas)))
          (dolist (boost boosts)
            (push (list (float (hit-rate (hits (vector-guesser atlas :boost boost) cases)))
                        dimension
                        (if (eq weighting #'damped-weight) :damped :uniform)
                        boost)
                  results)))))
    (sort results #'> :key #'first)))
```

Create `tests/evaluate.lisp`:

```lisp
;;;; tests/evaluate.lisp

(in-package #:pete/tests)

(def-suite evaluate :in pete :description "Judging the guesses.")

(in-suite evaluate)

(test splits-cover-every-project-once
  "The three sets of a split are disjoint and cover every project."
  (let ((index (read-index *tiny-index*)))
    (multiple-value-bind (build tune test) (split-projects index :seed 5)
      (is (= 6 (+ (length build) (length tune) (length test))))
      (is (= 6 (length (remove-duplicates (concatenate 'list build tune test) :test #'string=)))))))

(test hit-rates-count-hits
  "Three hits in four is a hit rate of 3/4, inside its own interval."
  (multiple-value-bind (rate lower upper) (hit-rate '(1 1 0 1))
    (is (= 3/4 rate))
    (is (< lower 3/4 upper))))

(test identical-guessers-differ-by-nothing
  "A guesser compared with itself differs by exactly nothing."
  (multiple-value-bind (difference lower upper) (paired-difference '(1 0 1 1) '(1 0 1 1))
    (is (zerop difference))
    (is (zerop lower))
    (is (zerop upper))))
```

##### In the REPL

Split the projects; make an atlas of 128 numbers from the first set, hide a dependency of each project in the second, and compare it with popularity; tune, on the second set; then make the chosen atlas from the first two sets, and measure it once on the third, beside popularity, pair by pair; do the whole thing again on five other splits; and see whether the recommender favours popular libraries more than real projects do:

```lisp
(ql:quickload "pete")

(in-package :pete)

(defparameter *index* (read-index))

(defparameter *build* nil)

(defparameter *tune* nil)

(defparameter *test* nil)

(progn
  (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
  (list (length *build*) (length *tune*) (length *test*)))

(defparameter *small* (make-atlas *index* :projects *build* :dimensions 128))

(defparameter *cases* (hidden-cases *index* *tune* *small*))

(length *cases*)

(first *cases*)

(hit-rate (hits (popularity-guesser *small*) *cases*))

(hit-rate (hits (vector-guesser *small*) *cases*))

(subseq (tune *index* *build* *tune*) 0 8)

(defparameter *atlas*
  (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                      :dimensions 2048 :weighting #'uniform-weight))

(defparameter *final* (hidden-cases *index* *test* *atlas*))

(length *final*)

(defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))

(defparameter *popular* (hits (popularity-guesser *atlas*) *final*))

(hit-rate *ours*)

(hit-rate *popular*)

(paired-difference *ours* *popular*)

(loop for seed from 11 to 15
      collect (multiple-value-bind (build tune test) (split-projects *index* :seed seed)
                (let* ((atlas (make-atlas *index* :projects (concatenate 'vector build tune)
                                                  :dimensions 2048 :weighting #'uniform-weight))
                       (cases (hidden-cases *index* test atlas :seed seed)))
                  (list (float (hit-rate (hits (vector-guesser atlas :boost 0.02) cases)))
                        (float (hit-rate (hits (popularity-guesser atlas) cases)))))))

(let ((top (mapcar #'car (most-used *index* 100))))
  (flet ((share (names) (/ (count-if (lambda (name) (member name top :test #'string=)) names)
                           (float (length names)))))
    (list (share (mapcar #'cdr *final*))
          (share (loop for case in *final*
                       append (funcall (vector-guesser *atlas* :boost 0.02) (car case)))))))

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package closer-mop]..............................
[package closer-common-lisp]......................
[package closer-common-lisp-user].................
[package cl-falsify]..............................
..................................................
[package pete]....
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *build* nil)
*BUILD*

* (defparameter *tune* nil)
*TUNE*

* (defparameter *test* nil)
*TEST*

* (progn
    (multiple-value-setq (*build* *tune* *test*) (split-projects *index*))
    (list (length *build*) (length *tune*) (length *test*)))
(1467 489 489)

* (defparameter *small* (make-atlas *index* :projects *build* :dimensions 128))
*SMALL*

* (defparameter *cases* (hidden-cases *index* *tune* *small*))
*CASES*

* (length *cases*)
177

* (first *cases*)
(("rtg-math" "fn" "documentation-utils" "cepl") . "varjo")

* (hit-rate (hits (popularity-guesser *small*) *cases*))
20/59
0.27332735435714106d0
0.4114794351273653d0

* (hit-rate (hits (vector-guesser *small*) *cases*))
37/177
0.1556347885205166d0
0.2748055503725389d0

* (subseq (tune *index* *build* *tune*) 0 8)
((0.50282484 2048 :UNIFORM 0.02) (0.49717513 2048 :UNIFORM 0.05)
 (0.4858757 2048 :UNIFORM 0.01) (0.46892655 512 :UNIFORM 0.05)
 (0.46327683 2048 :DAMPED 0.05) (0.4519774 2048 :DAMPED 0.02)
 (0.4519774 512 :DAMPED 0.05) (0.42937854 2048 :DAMPED 0.01))

* (defparameter *atlas*
    (make-atlas *index* :projects (concatenate 'vector *build* *tune*)
                        :dimensions 2048 :weighting #'uniform-weight))
*ATLAS*

* (defparameter *final* (hidden-cases *index* *test* *atlas*))
*FINAL*

* (length *final*)
191

* (defparameter *ours* (hits (vector-guesser *atlas* :boost 0.02) *final*))
*OURS*

* (defparameter *popular* (hits (popularity-guesser *atlas*) *final*))
*POPULAR*

* (hit-rate *ours*)
101/191
0.4581357922838883d0
0.5983203647710785d0

* (hit-rate *popular*)
68/191
0.29156693082122653d0
0.4261522839039382d0

* (paired-difference *ours* *popular*)
33/191
18/191
48/191

* (loop for seed from 11 to 15
        collect (multiple-value-bind (build tune test) (split-projects *index* :seed seed)
                  (let* ((atlas (make-atlas *index* :projects (concatenate 'vector build tune)
                                                    :dimensions 2048 :weighting #'uniform-weight))
                         (cases (hidden-cases *index* test atlas :seed seed)))
                    (list (float (hit-rate (hits (vector-guesser atlas :boost 0.02) cases)))
                          (float (hit-rate (hits (popularity-guesser atlas) cases)))))))
((0.5243902 0.34146342) (0.53846157 0.32417583) (0.5595855 0.3316062)
 (0.575 0.37) (0.503268 0.37908497))

* (let ((top (mapcar #'car (most-used *index* 100))))
    (flet ((share (names) (/ (count-if (lambda (name) (member name top :test #'string=)) names)
                             (float (length names)))))
      (list (share (mapcar #'cdr *final*))
            (share (loop for case in *final*
                         append (funcall (vector-guesser *atlas* :boost 0.02) (car case)))))))
(0.7591623 0.78638744)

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
 Did 26 checks.
    Pass: 26 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The obvious version doesn't beat popularity.  With 128 numbers and no help, the vectors find the hidden library 21% of the time, between 16% and 27%, and the ten most popular find it 34% of the time, between 27% and 41%.

Tuning tried 24 settings on 177 cases, and the best was 2,048 numbers, every project counting the same, and a boost of 0.02, at 50%.  The weighting by the square root, which seemed a good idea, came out slightly worse, though the tuning set is too small to be sure: the top eight are within 8 points of each other, and the interval on any one of them is about ±7.  That's why the test set exists.

On the test set, used once, the chosen recommender finds the hidden library 53% of the time, between 46% and 60%, and popularity 36%, between 29% and 43%.  The two intervals nearly touch, but the paired comparison is far surer: the recommender is 17 points better, between 9 and 25, because on most cases they agree, and the difference comes from the cases where they don't.  On five other random splits, the recommender's hit rate is between 50% and 58%, and popularity's between 32% and 38%, so the difference isn't the luck of one split.

The last line is the cost.  Of the libraries that real projects hid, 76% were among the hundred most used; of the recommender's suggestions, 79%.  A recommender built on use favours what's already used, and a new library with no users has no vector at all; if everyone picked their libraries from its suggestions, the popular would get more popular.  That's not a reason not to build one, but it's a reason to know it, and Stage 8 and the second Extra Credit Project come back to it.

#### Stage 5: Nearly the Nearest

A thousand libraries don't need anything cleverer than looking at them all.  A hundred million product photographs do, and the cleverness costs accuracy, so it's worth seeing how.  Quicklisp isn't big enough for this, so this stage makes up points from a seed: like real data, they fall in clusters, and they don't fill the space they're in, since they're made in 12 hidden dimensions and then mixed, by the same random matrix for every point, into 128.  The queries are a hundred more points from the same distribution, kept out of the data.

*High dimensions* are strange.  In two dimensions, the farthest of a thousand random points from a random query is hundreds of times farther than the nearest; in 512, it's only 17% farther, since nearly everything is about equally far from everything.  A tree that splits the space in halves, which works beautifully in two or three dimensions, has to visit most of its leaves in a hundred, since they're all about equally close; this is the *curse of dimensionality*, and it's why vector databases use other methods.  Two of them:

* **Random hyperplanes.**  Cut the space with a random hyperplane through the middle, and two points that are close together are usually on the same side: the chance that they're split is their angle over π, as Moses Charikar showed.  Cut it with *b* of them, and record which side of each a point falls on as *b* bits; points with the same bits are probably close.  Look only at the points with the same bits as the query, in each of several tables, each with its own hyperplanes, and measure only those exactly.  More bits look at fewer points and miss more; more tables look at more and miss less.
* **A graph of neighbours.**  Link every point to a few of its nearest, and search by walking: start anywhere, move to whichever neighbour is nearest the query, and keep going until nothing is nearer, keeping a list of the best few seen, so that a wrong turn can be undone.  Built by adding one point at a time, linked to the nearest of those already in the graph, it's a *navigable small world*, in Yury Malkov's term; adding layers of longer links on top, so that a search crosses the space quickly before it walks, gives the *hierarchical* version, HNSW, which is what pgvector and most vector databases use.

What's being traded is *recall*, the share of the true ten nearest that a search finds, for how much it looks at.  Recall is measured on each query and averaged, with a bootstrap interval over the queries, since one query's ten answers aren't independent of each other.

##### In the File

Add `(:file "approximate")` after `(:file "evaluate")` in both systems, the system for comparing with CLML at the end of `pete.asd`, and the new exports:

```lisp
(asdf:defsystem "pete/clml"
  :description "CLML's nearest-neighbour search, beside Pete's, for comparison."
  :depends-on ("pete" "clml.nearest-search")
  :components ((:module "src"
                :components ((:file "clml")))))
```

```lisp
   #:tune
   ;; Nearly the nearest
   #:random-points
   #:distance-contrast
   #:exact-nearest
   #:make-hyperplane-index
   #:hyperplane-nearest
   #:make-graph-index
   #:graph-search
   #:recall
   #:measure-search))
```

Create `src/approximate.lisp`:

```lisp
;;;; src/approximate.lisp

(in-package #:pete)

;;; Nearly the nearest, without looking at everything.  Quicklisp isn't
;;; big enough to need it, so these are tried on points made up from a
;;; seed, in clusters, as real data comes.

(defun gaussian (generator)
  "Return a number from the standard normal distribution, drawn from GENERATOR, by the Box-Muller transform."
  (flet ((uniform () (/ (+ (isaac:rand32 generator) 0.5d0) 4294967296d0)))
    (coerce (* (sqrt (* -2 (log (uniform)))) (cos (* 2 pi (uniform)))) 'single-float)))

(defun random-direction (dimensions generator)
  "Return a vector of length 1 pointing in a random direction."
  (let ((vector (make-vec dimensions)))
    (dotimes (i dimensions (normalize vector))
      (setf (aref vector i) (gaussian generator)))))

(defun random-points (n dimensions &key (clusters 100) (spread 0.5) (hidden 12) (seed 1))
  "Return a vector of N points of DIMENSIONS numbers, each of length 1, all drawn from SEED.  Like real data, they don't fill the space: they're scattered with SPREAD around CLUSTERS centres in HIDDEN dimensions, and then turned into DIMENSIONS by the same random mixing for every point, so each number depends on all of the hidden ones."
  (let* ((generator (make-generator seed))
         (mixing (coerce (loop repeat hidden collect (random-direction dimensions generator)) 'vector))
         (centres (coerce (loop repeat clusters collect (random-direction hidden generator)) 'vector)))
    (coerce (loop repeat n
                  collect (let ((inside (add-into (copy-seq (aref centres (mod (isaac:rand32 generator)
                                                                               clusters)))
                                                  (random-direction hidden generator) spread))
                                (point (make-vec dimensions)))
                            (dotimes (j hidden (normalize point))
                              (add-into point (aref mixing j) (aref inside j)))))
            'vector)))

(defun distance-contrast (dimensions &key (n 1000) (seed 4))
  "Return how much farther the farthest of N random points is from a random point than the nearest, as a ratio, in DIMENSIONS: large in two dimensions, and close to 1 in hundreds, where everything is about equally far from everything."
  (let* ((generator (make-generator seed))
         (points (loop repeat n collect (random-direction dimensions generator)))
         (query (random-direction dimensions generator))
         (distances (mapcar (lambda (point) (sqrt (max 0 (- 2 (* 2 (dot point query)))))) points)))
    (/ (reduce #'max distances) (reduce #'min distances))))

(defun exact-nearest (points query k)
  "Return the positions of the K points nearest QUERY, best first, by looking at every one, and how many it looked at."
  (let ((best '()))
    (dotimes (i (length points))
      (setf best (keep-best best (dot query (aref points i)) i k)))
    (values (mapcar #'cdr best) (length points))))

;;; Random hyperplanes

(defstruct (hyperplane-index (:constructor %make-hyperplane-index))
  "TABLES hash tables, each keyed by which side of BITS random hyperplanes a point falls on."
  points planes tables)

(defun hyperplane-key (planes table point)
  "Return, as an integer, which side of each of TABLE's PLANES POINT falls on, one bit a plane."
  (let ((key 0))
    (loop for plane across (aref planes table)
          for bit from 0
          when (plusp (dot plane point))
            do (setf key (logior key (ash 1 bit))))
    key))

(defun make-hyperplane-index (points &key (tables 8) (bits 8) (seed 5))
  "Return an index of POINTS in TABLES tables of BITS random hyperplanes each, drawn from SEED.  Points close together usually fall on the same side of a hyperplane, so they share a key more often than points far apart."
  (let* ((generator (make-generator seed))
         (dimensions (length (aref points 0)))
         (planes (coerce (loop repeat tables
                               collect (coerce (loop repeat bits
                                                     collect (random-direction dimensions generator))
                                               'vector))
                         'vector))
         (index (%make-hyperplane-index :points points :planes planes
                                        :tables (coerce (loop repeat tables
                                                              collect (make-hash-table))
                                                        'vector))))
    (dotimes (i (length points) index)
      (dotimes (table tables)
        (push i (gethash (hyperplane-key planes table (aref points i))
                         (aref (hyperplane-index-tables index) table)))))))

(defun hyperplane-nearest (index query k)
  "Return the positions of the K nearest points to QUERY among those that share a key with it in any table, and how many points it looked at."
  (let ((candidates (make-hash-table))
        (planes (hyperplane-index-planes index)))
    (dotimes (table (length planes))
      (dolist (i (gethash (hyperplane-key planes table query)
                          (aref (hyperplane-index-tables index) table)))
        (setf (gethash i candidates) t)))
    (let ((best '())
          (points (hyperplane-index-points index)))
      (loop for i being the hash-keys of candidates
            do (setf best (keep-best best (dot query (aref points i)) i k)))
      (values (mapcar #'cdr best) (hash-table-count candidates)))))

;;; A graph of neighbours

(defstruct (graph-index (:constructor %make-graph-index))
  "Each point's NEIGHBOURS, a list of positions, so that a search can walk from any point towards a query, as a navigable small world."
  points neighbours)

(defun graph-search (index query k &key (width 32) (entry 0))
  "Walk INDEX's graph from ENTRY towards QUERY, keeping the WIDTH best points seen, and always going on from the best one not yet explored, until none of those is left.  Return the positions of the K best, and how many points it looked at."
  (let* ((points (graph-index-points index))
         (neighbours (graph-index-neighbours index))
         (seen (make-hash-table))
         (looked 0)
         (best '())
         (explored (make-hash-table)))
    (flet ((visit (i)
             (unless (gethash i seen)
               (setf (gethash i seen) t)
               (incf looked)
               (setf best (keep-best best (dot query (aref points i)) i width)))))
      (visit entry)
      (loop for next = (find-if-not (lambda (pair) (gethash (cdr pair) explored)) best)
            while next
            do (setf (gethash (cdr next) explored) t)
               (dolist (i (aref neighbours (cdr next)))
                 (visit i))))
    (values (mapcar #'cdr (subseq best 0 (min k (length best)))) looked)))

(defun make-graph-index (points &key (degree 16) (width 64))
  "Return a graph of POINTS, built by adding each in turn, linked both ways to the DEGREE nearest of those already in the graph, as a search of WIDTH finds them; a point that gets too many links keeps only its nearest."
  (let* ((n (length points))
         (index (%make-graph-index :points points :neighbours (make-array n :initial-element '()))))
    (flet ((trim (i)
             (let ((links (aref (graph-index-neighbours index) i)))
               (when (> (length links) (* 2 degree))
                 (setf (aref (graph-index-neighbours index) i)
                       (subseq (sort (copy-list links) #'>
                                     :key (lambda (j) (dot (aref points i) (aref points j))))
                               0 (* 2 degree)))))))
      (loop for i from 1 below n
            do (dolist (j (graph-search index (aref points i) degree :width width))
                 (push j (aref (graph-index-neighbours index) i))
                 (push i (aref (graph-index-neighbours index) j))
                 (trim j))))
    index))

;;; How often does it miss?

(defun recall (found truth)
  "Return the share of TRUTH, the true nearest neighbours, that FOUND contains."
  (/ (count-if (lambda (i) (member i found :test #'equal)) truth) (length truth)))

(defun measure-search (search points queries k &key (seed 6))
  "Run SEARCH, a function of a query and K that returns positions and how many points it looked at, on each of QUERIES, and compare with exact search in POINTS.  Return the mean recall, the limits of a 95% bootstrap interval for it over the queries, drawn from SEED, and the mean share of the points looked at."
  (let ((recalls '())
        (looked 0))
    (loop for query across queries
          do (multiple-value-bind (found count) (funcall search query k)
               (push (recall found (exact-nearest points query k)) recalls)
               (incf looked count)))
    (multiple-value-bind (lower upper)
        (cl-falsify:bootstrap-interval recalls :resamples 2000 :prng (cl-falsify:make-prng seed))
      (values (float (/ (reduce #'+ recalls) (length recalls)))
              (float lower) (float upper)
              (float (/ looked (length queries) (length points)))))))
```

Create `src/clml.lisp`.  CLML keeps points as double floats, and returns the points it found rather than their positions, so `clml-search` converts them, and finds their positions again by identity.

```lisp
;;;; src/clml.lisp

(defpackage #:pete/clml
  (:use #:cl #:pete)
  (:export #:clml-search))

(in-package #:pete/clml)

;;; CLML's locality-sensitive hashing, on the same points, for comparison

(defun clml-search (points &key (tables 8) (bits 8))
  "Return a function that searches POINTS with CLML's cosine hashing, in TABLES tables of BITS hyperplanes each, as a function of a query and K that returns the positions of what it found and how many points it looked at, as MEASURE-SEARCH expects.  CLML keeps double floats, and returns points rather than positions, so the points are converted, and found again by identity."
  (let* ((doubles (map 'vector (lambda (point) (map '(simple-array double-float (*))
                                                    (lambda (x) (coerce x 'double-float))
                                                    point))
                       points))
         (position-of (make-hash-table :test 'eq))
         (search (make-instance 'clml.nearest-search.nearest:cosine-locality-sensitive-hashing
                                :input-data doubles :l tables :k bits)))
    (loop for point across doubles
          for i from 0
          do (setf (gethash point position-of) i))
    (clml.nearest-search.nearest:initialize-search search)
    (lambda (query k)
      (let* ((double (map '(simple-array double-float (*))
                          (lambda (x) (coerce x 'double-float)) query))
             (found (clml.nearest-search.nearest:find-nearest-k search double k)))
        (values (loop for point across found
                      when point collect (gethash point position-of))
                (length (clml.nearest-search.nearest::candidates search)))))))
```

Create `compare-clml.lisp`, in the project's folder, to run in a Lisp started with a larger heap:

```lisp
;;;; compare-clml.lisp
;;;;
;;;; Run CLML's cosine hashing on the same points as Stage 5, in a Lisp
;;;; started with room for CLML to compile: sbcl --dynamic-space-size 4096

(ql:quickload "pete/clml" :silent t)

(in-package #:pete)

;; CLML draws its hyperplanes with CL:RANDOM; seed it, so that runs repeat.
#+sbcl (setf *random-state* (sb-ext:seed-random-state 7))

(let* ((all (random-points 20100 128))
       (points (subseq all 0 20000))
       (queries (subseq all 20000)))
  (dolist (tables '(8 64))
    (multiple-value-bind (recall lower upper looked)
        (measure-search (pete/clml:clml-search points :tables tables :bits 8) points queries 10)
      (format t "~&CLML, ~d tables of 8 bits: recall ~,3f (~,3f to ~,3f), looking at ~,2f% of the points~%"
              tables recall lower upper (* 100 looked)))))
```

Create `tests/approximate.lisp`:

```lisp
;;;; tests/approximate.lisp

(in-package #:pete/tests)

(def-suite approximate :in pete :description "Nearly the nearest.")

(in-suite approximate)

(defvar *points* (random-points 2000 32 :seed 21))

(test recall-counts-what-was-found
  "Finding two of four is a recall of a half."
  (is (= 1/2 (recall '(1 9 3) '(1 2 3 4)))))

(test graph-search-finds-most-neighbours
  "On points made up from a seed, the graph finds at least 90% of the true ten nearest."
  (let ((graph (make-graph-index (subseq *points* 0 1900))))
    (is (>= (measure-search (lambda (query k) (graph-search graph query k))
                            (subseq *points* 0 1900) (subseq *points* 1900) 10)
            0.9))))

(test hyperplanes-with-few-bits-find-nearly-everything
  "With two bits a table, most points share a key, so the hyperplanes find nearly every true neighbour."
  (let ((index (make-hyperplane-index (subseq *points* 0 1900) :tables 4 :bits 2)))
    (is (<= 0.95 (measure-search (lambda (query k) (hyperplane-nearest index query k))
                             (subseq *points* 0 1900) (subseq *points* 1900) 10)))))
```

##### In the REPL

Measure how distances crowd together as dimensions grow; make 20,100 points, and keep the last hundred as queries; find the nearest ten to one query exactly, by hyperplanes, and by the graph; and measure each over all the queries, the hyperplanes two ways and the graph two ways:

```lisp
(ql:quickload "pete")

(in-package :pete)

(list (distance-contrast 2) (distance-contrast 16) (distance-contrast 512))

(defparameter *all* (random-points 20100 128))

(defparameter *points* (subseq *all* 0 20000))

(defparameter *queries* (subseq *all* 20000))

(exact-nearest *points* (aref *queries* 0) 10)

(defparameter *planes* (make-hyperplane-index *points*))

(hyperplane-nearest *planes* (aref *queries* 0) 10)

(measure-search (lambda (query k) (hyperplane-nearest *planes* query k))
                *points* *queries* 10)

(defparameter *wide* (make-hyperplane-index *points* :tables 16 :bits 6))

(measure-search (lambda (query k) (hyperplane-nearest *wide* query k))
                *points* *queries* 10)

(defparameter *graph* (make-graph-index *points*))

(graph-search *graph* (aref *queries* 0) 10)

(measure-search (lambda (query k) (graph-search *graph* query k))
                *points* *queries* 10)

(measure-search (lambda (query k) (graph-search *graph* query k :width 128))
                *points* *queries* 10)
```

##### On the Command Line

In the project's folder, run the comparison with CLML, in an SBCL with a heap of 4 gigabytes:

```bash
$ sbcl --noinform --dynamic-space-size 4096 --non-interactive --load compare-clml.lisp
```

##### In the REPL

And run the tests:

```lisp
(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete]......
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (list (distance-contrast 2) (distance-contrast 16) (distance-contrast 512))
(511.99957 2.259973 1.1737789)

* (defparameter *all* (random-points 20100 128))
*ALL*

* (defparameter *points* (subseq *all* 0 20000))
*POINTS*

* (defparameter *queries* (subseq *all* 20000))
*QUERIES*

* (exact-nearest *points* (aref *queries* 0) 10)
(9496 19918 5945 3088 8470 3396 16840 11405 12346 14049)
20000

* (defparameter *planes* (make-hyperplane-index *points*))
*PLANES*

* (hyperplane-nearest *planes* (aref *queries* 0) 10)
(9496 19918 5945 3088 8470 3396 16840 11405 12346 14049)
1624

* (measure-search (lambda (query k) (hyperplane-nearest *planes* query k))
                  *points* *queries* 10)
0.966
0.95
0.98
0.0793865

* (defparameter *wide* (make-hyperplane-index *points* :tables 16 :bits 6))
*WIDE*

* (measure-search (lambda (query k) (hyperplane-nearest *wide* query k))
                  *points* *queries* 10)
1.0
1.0
1.0
0.2926785

* (defparameter *graph* (make-graph-index *points*))
*GRAPH*

* (graph-search *graph* (aref *queries* 0) 10)
(9496 19918 5945 3088 8470 3396 16840 11405 12346 14049)
486

* (measure-search (lambda (query k) (graph-search *graph* query k))
                  *points* *queries* 10)
0.93
0.87
0.98
0.02055

* (measure-search (lambda (query k) (graph-search *graph* query k :width 128))
                  *points* *queries* 10)
0.99
0.97
1.0
0.0285415

$ sbcl --noinform --dynamic-space-size 4096 --non-interactive --load compare-clml.lisp
CLML, 8 tables of 8 bits: recall 0.383 (0.337 to 0.429), looking at 1.12% of the points
CLML, 64 tables of 8 bits: recall 0.410 (0.360 to 0.458), looking at 1.36% of the points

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
 Did 29 checks.
    Pass: 29 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

For the first query, all three find the same ten points; exact search measured all 20,000, the hyperplanes 1,624, and the graph 486.  Over a hundred queries, eight tables of eight hyperplanes find 96.6% of the true neighbours, between 95% and 98%, looking at 7.9% of the points; sixteen tables of six find them all, but look at 29%.  The graph finds 93% looking at 2%, between 87% and 98%, and 99% looking at 2.9% when its search keeps 128 candidates instead of 32: more than the eight tables of hyperplanes find, looking at little more than a third as much, which is why graphs won.  Building it took about six seconds, as the Example Implementation measures, and searching it takes a fraction of a millisecond; a graph is expensive to build and cheap to search.

CLML's hashing finds 38% of the neighbours, between 34% and 43%, and 41% with 64 tables instead of 8.  More tables don't help, because it stops gathering candidates as soon as it has about twice as many as it has tables.  The analysis of locality-sensitive hashing by Piotr Indyk and Rajeev Motwani has a rule like it, stopping after three times as many, which is enough to guarantee, with a fixed probability, finding *a* point nearly as near as the nearest; that's a different promise from finding the true ten, and it's the one CLML's search is built around.  Reading a library's source, to find out which promise it makes, is part of choosing one.

#### Stage 6: In the Database

pgvector adds a `vector` type to PostgreSQL, with operators for distances, `<->` for Euclidean, `<=>` for cosine and `<#>` for the negative inner product, so that the nearest rows are an `order by` and a `limit`, in ordinary SQL, beside every other column and index that the table has.  A table of libraries, with a name, a count of users and a vector, is then a vector database.

Without an index, PostgreSQL measures every row, as Stage 3 did, and gives the same answers.  An HNSW index, `create index ... using hnsw`, builds Stage 5's graph with layers, inside the database: each vector is linked to about `m` others, a search keeps `hnsw.ef_search` candidates, 40 by default, and the index is made for one distance, with an *operator class* such as `vector_cosine_ops`, so a query with a different operator can't use it.  It won't index a `vector` of more than 2,000 numbers, since its pages are 8 kilobytes; `halfvec`, of two-octet floats, goes to 4,000.

Filtering, through an index, is Stage 3's filter after the search: the index finds the nearest, and then the `where` clause throws away the ones that don't qualify.  pgvector 0.8 added *iterative index scans*, which keep going until enough rows qualify, and 1.0 turned them on by default for HNSW.

You create the extension once in each database, as a user who's allowed to, usually a superuser.

##### In the File

Add the database system to `pete.asd`, and `"pete/database"` and `(:file "database")` to the tests:

```lisp
(asdf:defsystem "pete/database"
  :description "Pete's atlas in PostgreSQL, with pgvector."
  :depends-on ("pete" "postmodern")
  :components ((:module "src"
                :serial t
                :components ((:file "database")))))

(asdf:defsystem "pete/tests"
  :description "Tests for Pete."
  :depends-on ("pete" "pete/database" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "index")
                             (:file "vectors")
                             (:file "nearest")
                             (:file "evaluate")
                             (:file "approximate")
                             (:file "database"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :pete :pete/tests))
               (error "Pete's tests failed."))))
```

Create `src/database.lisp`.  A vector goes to PostgreSQL as text, in pgvector's square brackets, as a parameter, never pasted into the SQL; `store-atlas` uses a `halfvec` column for more than 2,000 numbers, so that it can be indexed.  `database-recall` counts ties at the tenth place as right, since libraries used by exactly the same projects have exactly the same vector, and either may come tenth.

```lisp
;;;; src/database.lisp

(defpackage #:pete/database
  (:use #:cl #:pete)
  (:export #:connect
           #:vector-literal
           #:store-atlas
           #:database-like
           #:create-index
           #:drop-index
           #:set-search-width
           #:plan
           #:database-recall
           #:store-points
           #:database-nearest
           #:points-recall))

(in-package #:pete/database)

;;; The same atlas, in PostgreSQL with pgvector

(defun connect (&key (database "you") (user "you") (password "") (host :unix))
  "Connect to DATABASE as USER, through the local socket unless HOST is given, and return DATABASE.  Only warnings and errors are reported from then on, not notices."
  (postmodern:connect-toplevel database user password host)
  (postmodern:execute "set client_min_messages = warning")
  database)

(defun vector-literal (vector)
  "Return VECTOR as pgvector writes it: its numbers in square brackets, separated by commas."
  (format nil "[~{~,7f~^,~}]" (coerce vector 'list)))

(defun column-type (dimensions)
  "Return the type of column for vectors of DIMENSIONS numbers: pgvector's vector, or its halfvec, of two-octet floats, for more than 2,000 numbers, which is as many as a vector index takes."
  (format nil "~:[vector~;halfvec~](~d)" (> dimensions 2000) dimensions))

(defun store-atlas (atlas)
  "Replace the table of libraries with ATLAS: each library's name, how many projects use it, and its vector.  Return how many rows it wrote."
  (let ((names (atlas-names atlas)))
    (postmodern:with-transaction ()
      (postmodern:execute "drop table if exists libraries")
      (postmodern:execute
       (format nil "create table libraries (name text primary key, users integer not null, embedding ~a not null)"
               (column-type (atlas-dimensions atlas))))
      (loop for name across names
            for row from 0
            do (postmodern:execute "insert into libraries values ($1, $2, $3)"
                                   name
                                   (aref (pete::atlas-popularity atlas) row)
                                   (vector-literal (library-vector atlas name)))))
    (length names)))

(defun database-like (name &optional (k 10) &key (min-users 1))
  "Return the K libraries most like the one called NAME, by cosine, as the database finds them, with their similarities."
  (postmodern:query
   "select name, 1 - (embedding <=> (select embedding from libraries where name = $1)) as similarity
      from libraries
     where name <> $1 and users >= $3
     order by embedding <=> (select embedding from libraries where name = $1)
     limit $2"
   name k min-users))

(defun create-index (&key (table "libraries") (m 16) (ef-construction 64))
  "Build an HNSW index on the vectors in TABLE, for cosine distance, linking each to about M others, searching EF-CONSTRUCTION wide while building.  Return the seconds it took."
  (let ((type (postmodern:query (format nil "select format_type(atttypid, atttypmod) from pg_attribute
                                               where attrelid = '~a'::regclass and attname = 'embedding'"
                                        table)
                                :single))
        (start (get-internal-real-time)))
    (postmodern:execute
     (format nil "create index ~a_embedding on ~:*~a using hnsw (embedding ~:[vector~;halfvec~]_cosine_ops) with (m = ~d, ef_construction = ~d)"
             table (search "halfvec" type) m ef-construction))
    (/ (- (get-internal-real-time) start) internal-time-units-per-second 1.0)))

(defun drop-index (&optional (table "libraries"))
  "Drop TABLE's index, if there is one."
  (postmodern:execute (format nil "drop index if exists ~a_embedding" table)))

(defun set-search-width (width)
  "Make the index keep WIDTH candidates while it searches, for this connection: hnsw.ef_search, 40 by default."
  (postmodern:execute (format nil "set hnsw.ef_search = ~d" width)))

(defun plan (name)
  "Return how PostgreSQL plans to find the libraries like NAME: each line of its plan."
  (mapcar #'first
          (postmodern:query
           (format nil "explain select name from libraries order by embedding <=> (select embedding from libraries where name = '~a') limit 10"
                   (remove #\' name)))))

(defun database-recall (atlas names &optional (k 10))
  "Return the share of the K answers the database gives for each of NAMES that are as like it as the Kth true answer, by exact search in ATLAS, and the limits of a 95% bootstrap interval for that share over NAMES.  Libraries used by exactly the same projects have the same vector, so the Kth place is often a tie, and any of the tied libraries is a right answer."
  (let ((recalls (mapcar (lambda (name)
                           (let ((kth (cdr (first (last (like atlas name k))))))
                             (/ (count-if (lambda (found)
                                            (>= (similarity atlas name found) (- kth 1e-5)))
                                          (mapcar #'first (database-like name k)))
                                k)))
                         names)))
    (multiple-value-bind (lower upper)
        (cl-falsify:bootstrap-interval recalls :prng (cl-falsify:make-prng 8))
      (values (float (/ (reduce #'+ recalls) (length recalls))) (float lower) (float upper)))))

;;; Stage 5's points, where an index has work to do

(defun store-points (points)
  "Replace the table of points with POINTS, each with its position as its id.  Return how many it wrote."
  (postmodern:with-transaction ()
    (postmodern:execute "drop table if exists points")
    (postmodern:execute (format nil "create table points (id integer primary key, embedding vector(~d) not null)"
                                (length (aref points 0))))
    (loop for point across points
          for id from 0
          do (postmodern:execute "insert into points values ($1, $2)" id (vector-literal point))))
  (length points))

(defun database-nearest (query k)
  "Return the ids of the K points nearest QUERY, by cosine, as the database finds them."
  (postmodern:query "select id from points order by embedding <=> $1 limit $2"
                    (vector-literal query) k :column))

(defun points-recall (points queries &optional (k 10))
  "Return the share of the true K nearest points to each of QUERIES, by exact search in POINTS, that the database finds, and the limits of a 95% bootstrap interval for it over QUERIES."
  (let ((recalls (map 'list (lambda (query)
                              (recall (database-nearest query k) (exact-nearest points query k)))
                      queries)))
    (multiple-value-bind (lower upper)
        (cl-falsify:bootstrap-interval recalls :prng (cl-falsify:make-prng 9))
      (values (float (/ (reduce #'+ recalls) (length recalls))) (float lower) (float upper)))))
```

Create `tests/database.lisp`, whose tests don't need a database:

```lisp
;;;; tests/database.lisp

(in-package #:pete/tests)

(def-suite database :in pete :description "Talking to PostgreSQL, without a database.")

(in-suite database)

(test vector-literals
  "A vector is written as pgvector reads it."
  (is (string= "[1.0000000,-0.5000000]" (pete/database:vector-literal (pete::vec 1 -0.5)))))

(test wide-vectors-are-half-precision
  "More than 2,000 numbers are stored as halfvec, so that they can be indexed."
  (is (string= "vector(512)" (pete/database::column-type 512)))
  (is (string= "halfvec(2048)" (pete/database::column-type 2048))))
```

##### On the Command Line

Create the extension, and check its version:

```bash
$ psql -c 'create extension vector'
$ psql -Atc "select extversion from pg_extension where extname = 'vector'"
```

##### In the REPL

Connect, and store an atlas of 512 numbers a library; ask the database what's like Drakma, and ask Lisp; measure the database's recall against Lisp's over the 200 most used libraries, before and after building an index, and look at the plan; store Stage 5's points, index them with a smaller graph, and measure its recall, and again with a wider search; ask for Drakma's neighbours with a strict filter; try to index vectors of 2,048 numbers, and then store them as `halfvec`, index them, and measure the recall; and run the tests:

```lisp
(ql:quickload "pete/database")

(in-package :pete/database)

(connect)

(defparameter *index* (read-index))

(defparameter *atlas* (make-atlas *index* :dimensions 512 :weighting #'uniform-weight))

(store-atlas *atlas*)

(database-like "drakma" 5)

(like *atlas* "drakma" 5)

(defparameter *popular* (map 'list #'car (most-used *index* 200)))

(database-recall *atlas* *popular*)

(create-index)

(plan "drakma")

(database-recall *atlas* *popular*)

(defparameter *all* (random-points 20100 128))

(defparameter *points* (subseq *all* 0 20000))

(defparameter *queries* (subseq *all* 20000))

(store-points *points*)

(create-index :table "points" :m 8 :ef-construction 16)

(points-recall *points* *queries*)

(set-search-width 200)

(points-recall *points* *queries*)

(database-like "drakma" 10 :min-users 50)

(postmodern:execute "create temporary table wide (embedding vector(2048))")

(postmodern:execute "create index on wide using hnsw (embedding vector_cosine_ops)")

(defparameter *large* (make-atlas *index* :dimensions 2048 :weighting #'uniform-weight))

(store-atlas *large*)

(create-index)

(database-recall *large* *popular*)

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
$ psql -c 'create extension vector'
CREATE EXTENSION

$ psql -Atc "select extversion from pg_extension where extname = 'vector'"
1.0.0

* (ql:quickload "pete/database")
To load "pete/database":
  Load 1 ASDF system:
    pete/database
; Loading "pete/database"
..................................................
[package pete]....................................
[package md5].....................................
[package ironclad]................................
[package ironclad-vm].............................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
..................................................
[package uax-15]..................................
[package cl-postgres].............................
[package cl-postgres-error].......................
[package cl-postgres-oid].........................
[package cl-postgres.features]....................
[package cl-postgres-trivial-utf-8]...............
[package cl-postgres-ieee-floats].................
..................................................
[package s-sql]...................................
..................................................
[package postmodern]..............................
[package pete/database].
("pete/database")

* (in-package :pete/database)
#<PACKAGE "PETE/DATABASE">

* (connect)
"you"

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *atlas* (make-atlas *index* :dimensions 512 :weighting #'uniform-weight))
*ATLAS*

* (store-atlas *atlas*)
1075

* (database-like "drakma" 5)
(("cl-json" 0.33780855020438083d0) ("hunchentoot" 0.29834551771772544d0)
 ("ironclad" 0.23930242466374274d0) ("flexi-streams" 0.22988597808909805d0)
 ("yason" 0.22441072820712882d0))
5

* (like *atlas* "drakma" 5)
(("cl-json" . 0.33780876) ("hunchentoot" . 0.2983454) ("ironclad" . 0.23930241)
 ("flexi-streams" . 0.22988605) ("yason" . 0.22441064))

* (defparameter *popular* (map 'list #'car (most-used *index* 200)))
*POPULAR*

* (database-recall *atlas* *popular*)
1.0
1.0
1.0

* (create-index)
0.185227

* (plan "drakma")
("Limit  (cost=20.37..32.51 rows=10 width=40)" "  InitPlan 1 (returns $0)"
 "    ->  Index Scan using libraries_pkey on libraries libraries_1  (cost=0.28..8.29 rows=1 width=32)"
 "          Index Cond: (name = 'drakma'::text)"
 "  ->  Index Scan using libraries_embedding on libraries  (cost=12.07..1317.50 rows=1075 width=40)"
 "        Order By: (embedding <=> $0)")

* (database-recall *atlas* *popular*)
1.0
1.0
1.0

* (defparameter *all* (random-points 20100 128))
*ALL*

* (defparameter *points* (subseq *all* 0 20000))
*POINTS*

* (defparameter *queries* (subseq *all* 20000))
*QUERIES*

* (store-points *points*)
20000

* (create-index :table "points" :m 8 :ef-construction 16)
0.421094

* (points-recall *points* *queries*)
0.947
0.909
0.977

* (set-search-width 200)
0

* (points-recall *points* *queries*)
0.978
0.966
0.989

* (database-like "drakma" 10 :min-users 50)
(("cl-json" 0.33780855020438083d0) ("hunchentoot" 0.29834551771772544d0)
 ("ironclad" 0.23930242466374274d0) ("flexi-streams" 0.22988597808909805d0)
 ("yason" 0.22441072820712882d0) ("alexandria" 0.20583008930029412d0)
 ("cl-ppcre" 0.18663762866931777d0) ("cl-base64" 0.1613531838726463d0)
 ("babel" 0.15531893695915666d0) ("closer-mop" 0.1145127769433476d0))
10

* (postmodern:execute "create temporary table wide (embedding vector(2048))")
0

* (postmodern:execute "create index on wide using hnsw (embedding vector_cosine_ops)")
;; Error (PROGRAM-LIMIT-EXCEEDED): Database error 54000: vector column cannot have more than 2000 dimensions for hnsw indexHINT: Use halfvec or binary quantization.QUERY: create index on wide using hnsw (embedding vector_cosine_ops)

* (defparameter *large* (make-atlas *index* :dimensions 2048 :weighting #'uniform-weight))
*LARGE*

* (store-atlas *large*)
1075

* (create-index)
0.35052

* (database-recall *large* *popular*)
1.0
1.0
1.0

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
 Did 32 checks.
    Pass: 32 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The database and Lisp give the same libraries in the same order, with the same cosines to five figures, since both keep the vectors as single floats.  Without the index, the database's recall is 100%, which is only a check that both measure the same thing; with it, the plan says `Index Scan using libraries_embedding`, and the recall is still 100%, since a graph of 1,075 vectors with 16 links each is small enough to search completely.

The 20,000 points are another matter.  With a graph of 8 links and a build that searched only 16 wide, the index finds 94.7% of the true neighbours, between 91% and 98%, and with `hnsw.ef_search` at 200, 97.8%: the same trade as Stage 5, inside the database, and a number you'd never know if you didn't measure it.  The strict filter, at least 50 users, still returns ten libraries; with the search width at 200, that proves little, since 200 candidates would have held ten qualifying libraries without the iterative scan, and the first Extra Credit Project is a better place to watch it work.  The index refuses 2,048 numbers as `vector`, and its message says to use `halfvec` or binary quantization, which is the first Extra Credit Project's subject; as `halfvec`, the recall is 100%.

Whether the database was worth it, for this, is a fair question.  Lisp answers a question about a thousand libraries of 2,048 numbers in about a millisecond; PostgreSQL, with its index, in about half of one, and without it, in about seven, as the Example Implementation measures, once PostgreSQL has analysed the table.  For a thousand vectors, the list in memory is fine; what the database gives is everything else, the vectors kept with the rest of the data, filtered by the same `where` clauses, updated in transactions, backed up and shared by every program that connects, which matters long before speed does.

#### Stage 7: A Language for Asking

Every question to the database so far has been SQL in a string, written by hand, with the operator chosen, the vector converted and the parameters numbered, correctly, every time.  A macro can do that instead, as Chapter 2.13's query language did for records: `vector-query` takes the parts of a question, the table, the vector to search near, the measure, the columns, the filters and the limit, and writes the SQL when the program is compiled, so that running it only sends the vector and the values.

A macro can also refuse a question that can't be right, before it gets anywhere near the database: a measure that doesn't exist, a missing vector, a limit that isn't a whole number, a comparison that isn't one, and, most important, a table or column name that isn't a symbol.  Names are the one part of a query that can't be sent as a parameter, so they're the way that text typed by a user becomes SQL; allowing only symbols, written into the program, closes it.  The error comes when the form is compiled, as a condition of its own, so a broken query in a function is reported when the function is compiled, not the first time a user happens to run it.

##### In the File

Add `(:file "query")` after `(:file "database")`, in the database system, whose files are loaded in order, and in the tests, and the new exports to the package at the top of `src/database.lisp`:

```lisp
(defpackage #:pete/database
  (:use #:cl #:pete)
  (:export #:connect
           #:vector-literal
           #:store-atlas
           #:database-like
           #:create-index
           #:drop-index
           #:set-search-width
           #:plan
           #:database-recall
           #:store-points
           #:database-nearest
           #:points-recall
           #:query-error
           #:vector-query))
```

Create `src/query.lisp`:

```lisp
;;;; src/query.lisp

(in-package #:pete/database)

;;; A language for asking: nearest-neighbour questions, checked and
;;; turned into SQL when the program is compiled

(define-condition query-error (error)
  ((reason :initarg :reason :reader query-error-reason))
  (:report (lambda (condition stream)
             (format stream "That vector query can't be right: ~a." (query-error-reason condition))))
  (:documentation "Signalled when VECTOR-QUERY is expanded, for a question that can't be right, before it gets anywhere near the database."))

(defparameter *measures* '((:euclidean "<->" "") (:cosine "<=>" "1 - ") (:inner "<#>" "-"))
  "Each distance a query may use: pgvector's operator for it, and what turns its distance into a similarity, bigger for nearer.")

(defparameter *comparisons* '(:= :<> :< :> :<= :>=)
  "The comparisons a :WHERE clause may make.")

(defparameter *clauses* '(:from :column :near :measure :select :where :limit)
  "The clauses a vector query may have.")

(defun sql-name (symbol)
  "Return SYMBOL's name as an SQL identifier: lower case, with hyphens as underscores.  Only symbols are allowed, so nothing a user typed can become SQL."
  (unless (and (symbolp symbol) symbol (not (keywordp symbol)))
    (error 'query-error :reason (format nil "~s isn't the name of a table or column" symbol)))
  (substitute #\_ #\- (string-downcase (symbol-name symbol))))

(defun clause (key clauses)
  "Return the arguments of the clause of CLAUSES whose key is KEY."
  (rest (assoc key clauses)))

(defun check-clauses (clauses)
  "Signal a QUERY-ERROR if CLAUSES can't make a sensible question."
  (dolist (clause clauses)
    (unless (and (consp clause) (member (first clause) *clauses*))
      (error 'query-error :reason (format nil "~s isn't a clause; the clauses are ~{~s~^, ~}"
                                          clause *clauses*))))
  (unless (clause :from clauses)
    (error 'query-error :reason "it needs a :FROM clause naming the table"))
  (unless (clause :near clauses)
    (error 'query-error :reason "it needs a :NEAR clause, giving the vector to search near"))
  (let ((measure (first (clause :measure clauses)))
        (limit (first (clause :limit clauses))))
    (when (and measure (not (assoc measure *measures*)))
      (error 'query-error :reason (format nil "there's no measure called ~s; there are ~{~s~^, ~}"
                                          measure (mapcar #'first *measures*))))
    (when (and limit (not (typep limit '(integer 1))))
      (error 'query-error :reason (format nil "the limit must be a whole number of rows, not ~s" limit))))
  (dolist (where (remove :where clauses :key #'first :test-not #'eq))
    (unless (= (length where) 4)
      (error 'query-error :reason (format nil "~s should be (:where column comparison value)" where)))
    (unless (member (third where) *comparisons*)
      (error 'query-error :reason (format nil "~s can't compare; the comparisons are ~{~s~^ ~}"
                                          (third where) *comparisons*)))))

(defun query-sql (clauses)
  "Return the SQL for the question that CLAUSES ask, and the forms for its parameters after the vector."
  (check-clauses clauses)
  (destructuring-bind (operator similarity)
      (rest (assoc (or (first (clause :measure clauses)) :cosine) *measures*))
    (let* ((column (sql-name (or (first (clause :column clauses)) 'embedding)))
           (wheres (remove :where clauses :key #'first :test-not #'eq)))
      (values (format nil "select ~{~a, ~}~a(~a ~a $1) as similarity from ~a~:[~; where ~:*~{~a~^ and ~}~] order by ~a ~a $1 limit ~d"
                      (mapcar #'sql-name (clause :select clauses))
                      similarity column operator
                      (sql-name (first (clause :from clauses)))
                      (loop for (nil name comparison nil) in wheres
                            for n from 2
                            collect (format nil "~a ~a $~d" (sql-name name) (symbol-name comparison) n))
                      column operator
                      (or (first (clause :limit clauses)) 10))
              (mapcar #'fourth wheres)))))

(defmacro vector-query (&body clauses)
  "Return the rows of the :FROM clause's table whose vectors, in the :COLUMN clause's column, embedding by default, are nearest the :NEAR clause's vector, by the :MEASURE clause's distance, :COSINE by default: each with the :SELECT clause's columns and its similarity, filtered by every :WHERE clause, up to the :LIMIT clause's number, 10 by default.  The question is checked, and its SQL written, when the macro is expanded; only the vector and the values to compare with are sent when it runs, as parameters."
  (multiple-value-bind (sql parameters) (query-sql clauses)
    `(postmodern:query ,sql (vector-literal ,(first (clause :near clauses))) ,@parameters)))
```

Create `tests/query.lisp`:

```lisp
;;;; tests/query.lisp

(in-package #:pete/tests)

(def-suite query :in pete :description "Vector queries, checked before they're sent.")

(in-suite query)

(test queries-become-sql
  "A query with a filter becomes one SQL statement, with its values as parameters."
  (multiple-value-bind (sql parameters)
      (pete/database::query-sql '((:from libraries) (:near v) (:select name) (:where users :>= 5) (:limit 3)))
    (is (string= "select name, 1 - (embedding <=> $1) as similarity from libraries where users >= $2 order by embedding <=> $1 limit 3" sql))
    (is (equal '(5) parameters))))

(test impossible-queries-are-refused
  "Unknown measures, missing clauses and strings for names never reach the database."
  (signals pete/database:query-error
    (pete/database::query-sql '((:from libraries) (:near v) (:measure :manhattan))))
  (signals pete/database:query-error
    (pete/database::query-sql '((:from libraries))))
  (signals pete/database:query-error
    (pete/database::query-sql '((:from "libraries; drop table libraries") (:near v)))))
```

##### In the REPL

With the `halfvec` table that Stage 6 left, expand a query, and run it; write a function that uses one, and call it twice; expand four queries that can't be right; define a function with a fifth; and run the tests:

```lisp
(ql:quickload "pete/database")

(in-package :pete/database)

(connect)

(defparameter *index* (read-index))

(defparameter *large* (make-atlas *index* :dimensions 2048 :weighting #'uniform-weight))

(macroexpand-1
 '(vector-query (:from libraries)
                (:near (library-vector *large* "drakma"))
                (:select name users)
                (:where users :>= 50)
                (:where name :<> "drakma")
                (:limit 5)))

(vector-query (:from libraries)
              (:near (library-vector *large* "drakma"))
              (:select name users)
              (:where users :>= 50)
              (:where name :<> "drakma")
              (:limit 5))

(defun neighbours-of (name &optional (users 1))
  (vector-query (:from libraries)
                (:near (library-vector *large* name))
                (:select name)
                (:where users :>= users)
                (:where name :<> name)
                (:limit 3)))

(neighbours-of "cl-opengl")

(neighbours-of "cl-opengl" 20)

(macroexpand-1 '(vector-query (:from libraries) (:near (library-vector *large* "drakma"))
                              (:measure :manhattan)))

(macroexpand-1 '(vector-query (:from libraries) (:select name)))

(macroexpand-1 '(vector-query (:from "libraries; drop table libraries")
                              (:near (library-vector *large* "drakma"))))

(macroexpand-1 '(vector-query (:from libraries) (:near (library-vector *large* "drakma"))
                              (:limit 2.5)))

(defun broken (vector)
  (vector-query (:from libraries) (:near vector) (:where users :like "cl-%")))

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete/database")
To load "pete/database":
  Load 1 ASDF system:
    pete/database
; Loading "pete/database"
..................................................
[package pete]....................................
[package pete/database]...
("pete/database")

* (in-package :pete/database)
#<PACKAGE "PETE/DATABASE">

* (connect)
"you"

* (defparameter *index* (read-index))
*INDEX*

* (defparameter *large* (make-atlas *index* :dimensions 2048 :weighting #'uniform-weight))
*LARGE*

* (macroexpand-1
   '(vector-query (:from libraries)
                  (:near (library-vector *large* "drakma"))
                  (:select name users)
                  (:where users :>= 50)
                  (:where name :<> "drakma")
                  (:limit 5)))
(POSTMODERN:QUERY
 "select name, users, 1 - (embedding <=> $1) as similarity from libraries where users >= $2 and name <> $3 order by embedding <=> $1 limit 5"
 (VECTOR-LITERAL (LIBRARY-VECTOR *LARGE* "drakma")) 50 "drakma")
T

* (vector-query (:from libraries)
                (:near (library-vector *large* "drakma"))
                (:select name users)
                (:where users :>= 50)
                (:where name :<> "drakma")
                (:limit 5))
(("cl-json" 64 0.28431741227794904d0) ("yason" 60 0.2627690029759162d0)
 ("flexi-streams" 117 0.2515531481552856d0)
 ("hunchentoot" 66 0.2374060203404893d0) ("ironclad" 86 0.22330509640281238d0))
5

* (defun neighbours-of (name &optional (users 1))
    (vector-query (:from libraries)
                  (:near (library-vector *large* name))
                  (:select name)
                  (:where users :>= users)
                  (:where name :<> name)
                  (:limit 3)))
NEIGHBOURS-OF

* (neighbours-of "cl-opengl")
(("mathkit" 0.37593950266124d0) ("glfw-blob" 0.2547652823899944d0)
 ("defpackage-plus" 0.251544932084532d0))
3

* (neighbours-of "cl-opengl" 20)
(("cffi" 0.1637265980532987d0) ("float-features" 0.12379511488042794d0)
 ("split-sequence" 0.11463489809056071d0))
3

* (macroexpand-1 '(vector-query (:from libraries) (:near (library-vector *large* "drakma"))
                                (:measure :manhattan)))
;; Error (QUERY-ERROR): That vector query can't be right: there's no measure called :MANHATTAN; there are :EUCLIDEAN, :COSINE, :INNER.

* (macroexpand-1 '(vector-query (:from libraries) (:select name)))
;; Error (QUERY-ERROR): That vector query can't be right: it needs a :NEAR clause, giving the vector to search near.

* (macroexpand-1 '(vector-query (:from "libraries; drop table libraries")
                                (:near (library-vector *large* "drakma"))))
;; Error (QUERY-ERROR): That vector query can't be right: "libraries; drop table libraries" isn't the name of a table or column.

* (macroexpand-1 '(vector-query (:from libraries) (:near (library-vector *large* "drakma"))
                                (:limit 2.5)))
;; Error (QUERY-ERROR): That vector query can't be right: the limit must be a whole number of rows, not 2.5.

* (defun broken (vector)
    (vector-query (:from libraries) (:near vector) (:where users :like "cl-%")))
; in: DEFUN BROKEN
;     (PETE/DATABASE:VECTOR-QUERY
;       (:FROM PETE:LIBRARIES)
;       (:NEAR VECTOR)
;       (:WHERE PETE:USERS :LIKE "cl-%"))
; 
; caught ERROR:
;   during macroexpansion of
;   (VECTOR-QUERY
;     (:FROM LIBRARIES)
;     (:NEAR VECTOR)
;     ...).
;   Use *BREAK-ON-SIGNALS* to intercept.
;
;    That vector query can't be right: :LIKE can't compare; the comparisons are := :<> :< :> :<= :>=.
; 
; compilation unit finished
;   caught 1 ERROR condition
BROKEN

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
 Did 37 checks.
    Pass: 37 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The SQL is one statement, with the vector as `$1`, used twice, and the two values to compare with as `$2` and `$3`; the names in it came from symbols, at compile time.  PostgreSQL works out that `$1` is a `halfvec` from the column it's compared with, so the same macro works on either kind of column.  In `neighbours-of`, `users` and `name` are columns where they're the first part of a `:where` clause, and the function's parameters where they're the last, since those are Lisp forms.

Each bad query is refused with a reason.  The last one is the point: `broken` was defined, but SBCL reported the error while compiling it, with the reason, and the function that it defined signals an error if it's ever called, rather than sending `like`, which isn't one of the comparisons, to the database.

#### Stage 8: Keeping Up

Quicklisp makes a new dist every month or two: new projects, old ones gone, and some that changed what they need.  Making the atlas again takes about a tenth of a second for the whole dist, so, for Quicklisp, starting over is always fine; for a hundred million products, it isn't, and it's worth seeing why random indexing makes updating easy.  A library's vector is a *sum* of its users' signatures, and a sum can be changed one term at a time: take away the signature of every project that's gone or changed, add the signature of every project that's new or changed, and scale again only the vectors that moved.  The result is exactly what starting over would give, up to rounding, which is something that most ways of making vectors can't promise.

Quicklisp keeps only the current dist on your computer, so the old one is simulated, by leaving a hundred random projects out of the current index.

And a library that nobody uses yet has no vector, and nothing to be near.  The honest thing to do is say so, rather than answer with nothing, or with the most popular libraries dressed up as an answer.

Last, two commands that you can use: `libraries-like`, with the name of a library, and `missing-from`, with the name of an ASDF system, which can be your own, in `local-projects`, that the dist has never heard of.

##### In the File

Add `(:file "update")` after `(:file "approximate")` in both systems, and the new exports:

```lisp
   #:measure-search
   ;; Keeping up, and commands
   #:update-atlas
   #:index-without
   #:largest-difference
   #:*atlas*
   #:*index*
   #:libraries-like
   #:system-libraries
   #:missing-from))
```

Create `src/update.lisp`:

```lisp
;;;; src/update.lisp

(in-package #:pete)

;;; Keeping up with a new dist, and commands to use

(defun library-row (atlas name)
  "Return the row of the library called NAME in ATLAS, adding an empty one if it has none."
  (or (gethash name (atlas-row-of atlas))
      (let ((row (vector-push-extend name (atlas-names atlas))))
        (vector-push-extend (make-vec (atlas-dimensions atlas)) (atlas-sums atlas))
        (vector-push-extend (make-vec (atlas-dimensions atlas)) (atlas-rows atlas))
        (vector-push-extend 0 (atlas-popularity atlas))
        (setf (gethash name (atlas-row-of atlas)) row))))

(defun change-project (atlas project needs sign)
  "Add, when SIGN is 1, or take away, when it's -1, PROJECT's weighted signature to the sums of the libraries NEEDS, and count it among their users.  Return the rows it touched."
  (when needs
    (let ((signature (signature project (atlas-dimensions atlas) (atlas-seed atlas)))
          (weight (* sign (coerce (funcall (atlas-weighting atlas) (length needs)) 'single-float))))
      (loop for library in needs
            for row = (library-row atlas library)
            do (add-into (aref (atlas-sums atlas) row) signature weight)
               (incf (aref (atlas-popularity atlas) row) sign)
            collect row))))

(defun update-atlas (atlas old-index new-index)
  "Bring ATLAS, made from OLD-INDEX, up to date with NEW-INDEX: take away every project that's gone or changed what it needs, and add every project that's new or changed, by adding and subtracting their signatures.  Only the libraries they touched are scaled again.  Return how many projects changed."
  (let ((touched '())
        (changed 0))
    (flet ((same-needs-p (project)
             (null (set-exclusive-or (dependencies old-index project)
                                     (dependencies new-index project) :test #'string=))))
      (loop for project being the hash-keys of (atlas-projects atlas)
            unless (and (nth-value 1 (gethash project (index-dependencies new-index)))
                        (same-needs-p project))
              do (incf changed)
                 (setf touched (nconc (change-project atlas project (dependencies old-index project) -1)
                                      touched))
                 (remhash project (atlas-projects atlas)))
      (loop for project across (index-projects new-index)
            unless (gethash project (atlas-projects atlas))
              do (unless (nth-value 1 (gethash project (index-dependencies old-index)))
                   (incf changed))
                 (setf touched (nconc (change-project atlas project (dependencies new-index project) 1)
                                      touched))
                 (setf (gethash project (atlas-projects atlas)) t)))
    (dolist (row (remove-duplicates touched))
      (setf (aref (atlas-rows atlas) row) (normalize (aref (atlas-sums atlas) row))))
    changed))

(defun index-without (index projects)
  "Return a copy of INDEX as it would be without PROJECTS: a stand-in for an older dist, since Quicklisp keeps only the current one on your computer."
  (let ((old (%make-index)))
    (maphash (lambda (project needs)
               (unless (member project projects :test #'string=)
                 (setf (gethash project (index-dependencies old)) needs)
                 (dolist (library needs)
                   (push project (gethash library (index-users old))))))
             (index-dependencies index))
    (maphash (lambda (system project)
               (setf (gethash system (index-project-of old)) project))
             (index-project-of index))
    old))

(defun largest-difference (a b)
  "Return the largest difference between any number in two atlases' vectors, for the libraries they share."
  (loop for name across (atlas-names a)
        for other = (library-vector b name)
        when other
          maximize (loop for x across (library-vector a name)
                         for y across other
                         maximize (abs (- x y)))))

;;; Commands

(defvar *atlas* nil
  "The atlas that the commands use, made the first time one needs it.")

(defvar *index* nil
  "The index that the commands use.")

(defun default-atlas ()
  "Return the commands' atlas, making it from Quicklisp's index, with the settings that did best in Stage 4, the first time."
  (or *atlas*
      (setf *atlas* (make-atlas (or *index* (setf *index* (read-index)))
                                :dimensions 2048 :weighting #'uniform-weight))))

(defun libraries-like (name &optional (k 10))
  "Return the K libraries most like the one called NAME, with a note when there's nothing to go on."
  (let ((atlas (default-atlas)))
    (cond ((library-vector atlas name)
           (mapcar #'car (like atlas name k)))
          ((gethash name (index-dependencies *index*))
           (values nil (format nil "No project in the dist uses ~a yet, so there's nothing to go on." name)))
          (t
           (values nil (format nil "There's no project called ~a in the dist." name))))))

(defun system-libraries (system)
  "Return the projects, in the commands' index, of the systems that the ASDF system called SYSTEM depends on: it can be your own, in local-projects, which the dist knows nothing about."
  (default-atlas)
  (remove-duplicates
   (loop for dependency in (asdf:system-depends-on (asdf:find-system system))
         for name = (and (or (stringp dependency) (symbolp dependency))
                         (string-downcase (string dependency)))
         for project = (and name (project-of *index* name))
         when project collect project)
   :test #'string=))

(defun missing-from (system &optional (k 10))
  "Return the K libraries that projects which use what SYSTEM uses also tend to use, with a little weight for popularity, as Stage 4 found best."
  (let ((uses (system-libraries system)))
    (if uses
        (mapcar #'car (suggest (default-atlas) uses k :boost 0.02))
        (values nil (format nil "~a uses nothing that the dist knows about." system)))))
```

Create `tests/update.lisp`:

```lisp
;;;; tests/update.lisp

(in-package #:pete/tests)

(def-suite update :in pete :description "Keeping up with a new dist.")

(in-suite update)

(test updating-equals-starting-over
  "An atlas brought up to date gives the same vectors as one made from the new index."
  (let* ((new (read-index *tiny-index*))
         (old (pete::index-without new '("plum")))
         (atlas (make-atlas old :dimensions 64)))
    (is (= 1 (update-atlas atlas old new)))
    (is (< (largest-difference atlas (make-atlas new :dimensions 64)) 1e-5))))

(test nothing-changes-nothing
  "Updating an atlas to the index it came from changes no project."
  (let* ((index (read-index *tiny-index*))
         (atlas (make-atlas index :dimensions 64)))
    (is (zerop (update-atlas atlas index index)))))
```

##### In the REPL

Simulate an older index, without a hundred projects; make an atlas from it, bring it up to date, and compare it with one made from the current index; then use the commands, on a popular library, on one that nobody uses yet, and on one that doesn't exist, and ask what Pete itself is missing; and run the tests:

```lisp
(ql:quickload "pete")

(in-package :pete)

(defparameter *new* (read-index))

(defparameter *gone*
  (coerce (subseq (shuffled (index-projects *new*) 7) 0 100) 'list))

(defparameter *old* (index-without *new* *gone*))

(length (index-projects *old*))

(defparameter *atlas* (make-atlas *old* :dimensions 2048 :weighting #'uniform-weight))

(length (atlas-names *atlas*))

(update-atlas *atlas* *old* *new*)

(length (atlas-names *atlas*))

(largest-difference *atlas* (make-atlas *new* :dimensions 2048 :weighting #'uniform-weight))

(progn (setf *index* *new*) (length (atlas-names *atlas*)))

(libraries-like "drakma" 5)

(libraries-like "cl-falsify")

(libraries-like "no-such-library")

(system-libraries "pete")

(missing-from "pete")

(system-libraries "pete/database")

(missing-from "pete/database")

(in-package :cl-user)

(asdf:test-system "pete")
```

##### What You Should See

```
* (ql:quickload "pete")
To load "pete":
  Load 1 ASDF system:
    pete
; Loading "pete"
[package pete].......
("pete")

* (in-package :pete)
#<PACKAGE "PETE">

* (defparameter *new* (read-index))
*NEW*

* (defparameter *gone*
    (coerce (subseq (shuffled (index-projects *new*) 7) 0 100) 'list))
*GONE*

* (defparameter *old* (index-without *new* *gone*))
*OLD*

* (length (index-projects *old*))
2345

* (defparameter *atlas* (make-atlas *old* :dimensions 2048 :weighting #'uniform-weight))
*ATLAS*

* (length (atlas-names *atlas*))
1060

* (update-atlas *atlas* *old* *new*)
100

* (length (atlas-names *atlas*))
1075

* (largest-difference *atlas* (make-atlas *new* :dimensions 2048 :weighting #'uniform-weight))
0.0

* (progn (setf *index* *new*) (length (atlas-names *atlas*)))
1075

* (libraries-like "drakma" 5)
("cl-json" "yason" "flexi-streams" "hunchentoot" "ironclad")

* (libraries-like "cl-falsify")
NIL
"No project in the dist uses cl-falsify yet, so there's nothing to go on."

* (libraries-like "no-such-library")
NIL
"There's no project called no-such-library in the dist."

* (system-libraries "pete")
("cl-isaac" "cl-falsify")

* (missing-from "pete")
("print-licenses" "clog-terminal" "clog-ace" "cl-pass" "cl-indentify"
 "definitions" "cl-template" "colorize" "trivial-main-thread" "cl-sqlite")

* (system-libraries "pete/database")
("postmodern")

* (missing-from "pete/database")
("oxenfurt" "harmony" "deeds" "chirp" "cl-mysql" "cl-sqlite" "qmynd" "cl-mssql"
 "cl-ixf" "cl-db3")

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
 Did 40 checks.
    Pass: 40 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The old index had 2,345 projects and an atlas of 1,060 libraries; bringing it up to date changed 100 projects, added 15 libraries that only those projects used, and left every number exactly what starting over gives.

`libraries-like` gives Drakma's neighbours as before.  It has nothing to say about cl-falsify, which is in the dist but used by no other project, and says so; and it knows when a name isn't in the dist at all.  Pete itself uses two libraries that the dist knows, CL-ISAAC, which two projects use, Session-Token and CLOG, and cl-falsify, which none does, so what it suggests for Pete is CLOG's extensions and whatever else those two projects need: a thin guess from two users.  `pete/database` uses Postmodern, and gets libraries for MySQL, SQLite, SQL Server, DB2's export files and dBase, since pgloader, one of Postmodern's fifteen users, reads from all of them; and four more from Maiden, another of its users, which needs a great many libraries of its own.  It's a fair picture of what the data can and can't say, and the second Extra Credit Project tries to say more about the libraries that nobody uses yet.

<ul class="pager">
  <li class="previous"><a href="/book/3-11-01-customers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-11-03-petronius/">Next &raquo;</a><li>
</ul>
