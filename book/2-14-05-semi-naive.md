<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Semi-Naive Evaluation</li>
</ol>

## Exercise 2.14.5

# Semi-Naive Evaluation


Naive evaluation repeats itself.  In every round, each rule is matched against every fact, including all the facts it had already used in earlier rounds, to find again everything it found before, plus perhaps one or two new facts.  For a recursive rule over a long chain, that's most of the work.  *Semi-naive* evaluation notices that a rule can only derive something new in this round if at least one of the facts it uses is new since the last round.  So each round matches each rule several times, once for each positive literal in its body, with that literal matched only against the new facts, called the *delta*, and the other literals against all the facts.

`solutions` gains two optional arguments: a second database, of new facts, and the position of the literal to match against it.  Called with only two, it does what it did before.

Replace `solutions` in `logic.lisp` with:

```lisp
(defun solutions (body database &optional new position)
  "Return every set of bindings that makes all the literals of BODY true in DATABASE.
If NEW is given, the literal at POSITION in BODY is matched against the facts of NEW instead."
  (let ((bindings-list (list '())))
    (loop for literal in body
          for index from 0
          do (setf bindings-list
                   (if (negative-p literal)
                       (remove-if (lambda (bindings)
                                    (member (instantiate (second literal) bindings)
                                            (facts-of (first (second literal)) database) :test #'equal))
                                  bindings-list)
                       (let ((source (if (and new (= index position)) new database)))
                         (loop for bindings in bindings-list
                               nconc (loop for fact in (facts-of (first literal) source)
                                           for extended = (progn (incf *tries*) (match literal fact bindings))
                                           unless (eq extended :fail) collect extended))))))
    bindings-list))
```

Add to the end of `logic.lisp`:

```lisp
(defun semi-naive-evaluate (rules database)
  "Apply RULES to DATABASE until they derive nothing new, using in each round only matches that involve
at least one fact new in the round before; return the number of rounds."
  (let ((new (make-database)))
    (dolist (rule rules)
      (dolist (fact (apply-rule rule database))
        (when (add-fact fact database)
          (add-fact fact new))))
    (loop for round from 2
          while (plusp (hash-table-count new))
          do (let ((next (make-database)))
               (dolist (rule rules)
                 (loop for literal in (rest rule)
                       for position from 0
                       unless (negative-p literal)
                         do (dolist (bindings (solutions (rest rule) database new position))
                              (let ((fact (instantiate (first rule) bindings)))
                                (when (add-fact fact database)
                                  (add-fact fact next))))))
               (setf new next))
          finally (return (1- round)))))
```

### In the REPL

```lisp
(load "logic.lisp")

(defun chain (length)
  "Return a database of doors from universe 0 to universe 1, 1 to 2, and so on, LENGTH doors in all."
  (let ((database (make-database)))
    (dotimes (i length database)
      (add-fact (list 'door i (1+ i)) database))))

(defparameter *rules*
  '(((reach ?a ?b) (door ?a ?b))
    ((reach ?a ?c) (reach ?a ?b) (door ?b ?c))))

(defparameter *naive* (chain 40))

(setf *tries* 0)

(naive-evaluate *rules* *naive*)

(list (length (facts-of 'reach *naive*)) *tries*)

(defparameter *semi-naive* (chain 40))

(setf *tries* 0)

(semi-naive-evaluate *rules* *semi-naive*)

(list (length (facts-of 'reach *semi-naive*)) *tries*)

(equal (query '(reach 0 ?x) *naive*) (query '(reach 0 ?x) *semi-naive*))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defun chain (length)
    "Return a database of doors from universe 0 to universe 1, 1 to 2, and so on, LENGTH doors in all."
    (let ((database (make-database)))
      (dotimes (i length database)
        (add-fact (list 'door i (1+ i)) database))))
CHAIN

* (defparameter *rules*
    '(((reach ?a ?b) (door ?a ?b))
      ((reach ?a ?c) (reach ?a ?b) (door ?b ?c))))
*RULES*

* (defparameter *naive* (chain 40))
*NAIVE*

* (setf *tries* 0)
0

* (naive-evaluate *rules* *naive*)
40

* (list (length (facts-of 'reach *naive*)) *tries*)
(820 909340)

* (defparameter *semi-naive* (chain 40))
*SEMI-NAIVE*

* (setf *tries* 0)
0

* (semi-naive-evaluate *rules* *semi-naive*)
40

* (list (length (facts-of 'reach *semi-naive*)) *tries*)
(820 58141)

* (equal (query '(reach 0 ?x) *naive*) (query '(reach 0 ?x) *semi-naive*))
T
```

Both strategies derived the same 820 `reach` facts, every pair of universes along the chain with a path between them, and both took forty rounds, one for each door in the longest path, but semi-naive evaluation tried about a sixteenth as many matches to do it, 58,141 against 909,340.  Naive evaluation's work grows with every round, because each round matches all the paths found so far; semi-naive evaluation's stays small, because each round matches only the paths found in the round before.

Semi-naive evaluation is the standard way to evaluate Datalog, and every serious engine uses it, along with indexes on the facts' arguments, which this one doesn't have.  It derives exactly what naive evaluation derives, as the last line checks, and it's correct for the same reason: a fact can only be new if it was built from at least one new fact.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-04-engine/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-06-negation/">Next &raquo;</a><li>
</ul>
