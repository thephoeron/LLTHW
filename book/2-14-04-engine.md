<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">A Datalog Engine</li>
</ol>

## Exercise 2.14.4

# A Datalog Engine


This exercise builds a Datalog engine in a file of its own, which the next four exercises extend.  It's the engine of Chapter 1.29, rebuilt with two changes.  Facts are kept in a database indexed by predicate, a hash table from each predicate to a table of its facts, so that a literal is only matched against facts that could match it, and adding a fact that's already there is cheap to detect.  And the engine counts how many facts it tries to match, in `*tries*`, so that the next exercise can compare evaluation strategies.

As in Chapter 1.29, a variable is a symbol whose name starts with `?`, a fact is a list of a predicate and constants, and a rule is a list of a head and body literals: `((grandparent ?x ?z) (parent ?x ?y) (parent ?y ?z))`.  A body literal may also be a negation, `(not literal)`, which Exercise 2.14.6 explains; `solutions` handles it already.

Make a folder called `logic`, and start your Lisp there.

Create `logic.lisp`:

```lisp
;;;; logic.lisp --- a Datalog engine: facts, rules, matching and evaluation

(defvar *tries* 0
  "How many times a literal has been matched against a fact.")

(defun variable-p (x)
  "Return true if X is a logic variable, a symbol whose name starts with ?."
  (and (symbolp x) (plusp (length (symbol-name x))) (char= (char (symbol-name x) 0) #\?)))

(defun match (pattern fact bindings)
  "Return BINDINGS extended so that PATTERN matches FACT, or :FAIL if it can't."
  (cond ((eq bindings :fail) :fail)
        ((and (null pattern) (null fact)) bindings)
        ((or (null pattern) (null fact)) :fail)
        ((variable-p (first pattern))
         (let ((binding (assoc (first pattern) bindings)))
           (cond ((null binding)
                  (match (rest pattern) (rest fact) (acons (first pattern) (first fact) bindings)))
                 ((equal (cdr binding) (first fact))
                  (match (rest pattern) (rest fact) bindings))
                 (t :fail))))
        ((equal (first pattern) (first fact))
         (match (rest pattern) (rest fact) bindings))
        (t :fail)))

(defun instantiate (pattern bindings)
  "Return PATTERN with each of its variables replaced by its value in BINDINGS."
  (mapcar (lambda (x) (if (variable-p x) (cdr (assoc x bindings)) x)) pattern))

(defun make-database ()
  "Return a new, empty database of facts, indexed by predicate."
  (make-hash-table))

(defun add-fact (fact database)
  "Add FACT to DATABASE, and return true if it wasn't there already."
  (let ((table (or (gethash (first fact) database)
                   (setf (gethash (first fact) database) (make-hash-table :test 'equal)))))
    (unless (gethash fact table)
      (setf (gethash fact table) t))))

(defun facts-of (predicate database)
  "Return the facts in DATABASE whose predicate is PREDICATE."
  (let ((table (gethash predicate database)))
    (if table
        (loop for fact being the hash-keys of table collect fact)
        '())))

(defun negative-p (literal)
  "Return true if LITERAL is a negation, (NOT atom)."
  (eq (first literal) 'not))

(defun solutions (body database)
  "Return every set of bindings that makes all the literals of BODY true in DATABASE."
  (let ((bindings-list (list '())))
    (dolist (literal body bindings-list)
      (setf bindings-list
            (if (negative-p literal)
                (remove-if (lambda (bindings)
                             (member (instantiate (second literal) bindings)
                                     (facts-of (first (second literal)) database) :test #'equal))
                           bindings-list)
                (loop for bindings in bindings-list
                      nconc (loop for fact in (facts-of (first literal) database)
                                  for extended = (progn (incf *tries*) (match literal fact bindings))
                                  unless (eq extended :fail) collect extended)))))))

(defun apply-rule (rule database)
  "Return the facts that RULE derives from DATABASE."
  (mapcar (lambda (bindings) (instantiate (first rule) bindings))
          (solutions (rest rule) database)))

(defun naive-evaluate (rules database)
  "Apply all of RULES to DATABASE, round after round, until a round derives nothing new; return the number of rounds."
  (loop for round from 1
        for new = (loop for rule in rules
                        nconc (remove-if-not (lambda (fact) (add-fact fact database))
                                             (apply-rule rule database)))
        while new
        finally (return round)))

(defun query (pattern database)
  "Return the facts in DATABASE that match PATTERN, in alphabetical order."
  (sort (remove-if (lambda (fact) (eq (match pattern fact '()) :fail))
                   (facts-of (first pattern) database))
        #'string< :key #'princ-to-string))
```

### In the REPL

```lisp
(load "logic.lisp")

(defparameter *database* (make-database))

(dolist (fact '((parent jake deety) (married zeb deety) (married jake hilda)))
  (add-fact fact *database*))

(add-fact '(parent jake deety) *database*)

(defparameter *rules*
  '(((spouse ?x ?y) (married ?x ?y))
    ((spouse ?x ?y) (married ?y ?x))
    ((in-law ?x ?y) (spouse ?y ?z) (parent ?x ?z))))

(naive-evaluate *rules* *database*)

(query '(in-law ?who zeb) *database*)

(query '(spouse ?x ?y) *database*)

*tries*
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defparameter *database* (make-database))
*DATABASE*

* (dolist (fact '((parent jake deety) (married zeb deety) (married jake hilda)))
    (add-fact fact *database*))
NIL

* (add-fact '(parent jake deety) *database*)
NIL

* (defparameter *rules*
    '(((spouse ?x ?y) (married ?x ?y))
      ((spouse ?x ?y) (married ?y ?x))
      ((in-law ?x ?y) (spouse ?y ?z) (parent ?x ?z))))
*RULES*

* (naive-evaluate *rules* *database*)
2

* (query '(in-law ?who zeb) *database*)
((IN-LAW JAKE ZEB))

* (query '(spouse ?x ?y) *database*)
((SPOUSE DEETY ZEB) (SPOUSE HILDA JAKE) (SPOUSE JAKE HILDA) (SPOUSE ZEB DEETY))

* *tries*
24
```

Adding a fact that was already there returned `nil`, which is how the engine knows when a round has found nothing new.  Three rules replaced the whole of the last exercise's `in-laws` function, and more: `spouse` says marriage goes both ways, once, so `in-law` doesn't have to, and the same database answers any question about either relation.  Evaluation took two rounds, the second of which found nothing new; the rules are applied in order within a round, and each sees the facts the ones before it added.

`query` sorts its results by their printed form only so that they're easy to read and compare; the engine's tables have no order.  `*tries*` counts every fact that a literal was matched against, which is the engine's main work, and the next exercise reduces it.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-03-logic-programming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-05-semi-naive/">Next &raquo;</a><li>
</ul>
