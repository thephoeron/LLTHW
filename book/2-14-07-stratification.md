<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Stratification</li>
</ol>

## Exercise 2.14.7

# Stratification


Negation has another trap: order.  A rule that negates `hostile` can only be evaluated correctly once every `hostile` fact is known, including any that other rules derive.  If the safe rule ran first, it would call a universe safe, and later another rule might find it hostile, but the `safe` fact would already be there, and semi-naive evaluation never takes a fact back.  And some programs can't be ordered at all: "a universe is hostile if it isn't safe, and safe if it isn't hostile" has no answer that both rules agree on.

*Stratification* solves the first problem and detects the second.  Each predicate gets a *stratum*, a number, so that a predicate is in a stratum at least as high as every predicate it uses, and strictly higher than every predicate it negates.  Evaluating the strata in order, each one completely, means every negated predicate is finished before it's used.  `stratify` finds the strata by raising a predicate's stratum whenever a rule requires it, until nothing changes; if a predicate depends on its own negation, through any chain of rules, its stratum would rise without end, so `stratify` signals an error once a stratum passes the number of rules, which no stratifiable program needs.

Add to the end of `logic.lisp`:

```lisp
(defun literal-predicate (literal)
  "Return the predicate of LITERAL, looking inside a negation."
  (if (negative-p literal) (first (second literal)) (first literal)))

(defun stratify (rules)
  "Return RULES grouped into strata, lowest first, so that every predicate a rule negates is completely derived
in an earlier stratum; signal an error if no such grouping exists."
  (let ((stratum (make-hash-table)))
    (loop with changed = t
          while changed
          do (setf changed nil)
             (dolist (rule rules)
               (let ((head (first (first rule))))
                 (dolist (literal (rest rule))
                   (let ((needed (+ (gethash (literal-predicate literal) stratum 0)
                                    (if (negative-p literal) 1 0))))
                     (when (> needed (gethash head stratum 0))
                       (when (> needed (length rules))
                         (error "The rules can't be stratified: ~S depends on its own negation." head))
                       (setf (gethash head stratum) needed
                             changed t)))))))
    (loop for level from 0 to (reduce #'max rules :key (lambda (rule) (gethash (first (first rule)) stratum 0)))
          collect (remove-if-not (lambda (rule) (= (gethash (first (first rule)) stratum 0) level)) rules))))

(defun evaluate (rules database)
  "Evaluate RULES on DATABASE, one stratum at a time, and return DATABASE."
  (dolist (stratum (stratify rules) database)
    (semi-naive-evaluate stratum database)))
```

### In the REPL

```lisp
(load "logic.lisp")

(defparameter *database* (make-database))

(dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                (door home oz) (door oz lilliput) (door barsoom lilliput)
                (warlord barsoom)))
  (add-fact fact *database*))

(defparameter *rules*
  '(((safe ?u) (universe ?u) (not (hostile ?u)))
    ((hostile ?u) (warlord ?u))
    ((hostile ?v) (door ?u ?v) (warlord ?u))))

(mapcar (lambda (stratum) (mapcar #'caar stratum)) (stratify *rules*))

(evaluate *rules* *database*)

(query '(safe ?u) *database*)

(defparameter *wrong* (make-database))

(dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                (door home oz) (door oz lilliput) (door barsoom lilliput)
                (warlord barsoom)))
  (add-fact fact *wrong*))

(semi-naive-evaluate *rules* *wrong*)

(query '(safe ?u) *wrong*)

(stratify '(((hostile ?u) (universe ?u) (not (safe ?u)))
            ((safe ?u) (universe ?u) (not (hostile ?u)))))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defparameter *database* (make-database))
*DATABASE*

* (dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                  (door home oz) (door oz lilliput) (door barsoom lilliput)
                  (warlord barsoom)))
    (add-fact fact *database*))
NIL

* (defparameter *rules*
    '(((safe ?u) (universe ?u) (not (hostile ?u)))
      ((hostile ?u) (warlord ?u))
      ((hostile ?v) (door ?u ?v) (warlord ?u))))
*RULES*

* (mapcar (lambda (stratum) (mapcar #'caar stratum)) (stratify *rules*))
((HOSTILE HOSTILE) (SAFE))

* (evaluate *rules* *database*)
#<HASH-TABLE :TEST EQL :COUNT 5 {1202F0A0E3}>

* (query '(safe ?u) *database*)
((SAFE HOME) (SAFE OZ))

* (defparameter *wrong* (make-database))
*WRONG*

* (dolist (fact '((universe home) (universe oz) (universe lilliput) (universe barsoom)
                  (door home oz) (door oz lilliput) (door barsoom lilliput)
                  (warlord barsoom)))
    (add-fact fact *wrong*))
NIL

* (semi-naive-evaluate *rules* *wrong*)
2

* (query '(safe ?u) *wrong*)
((SAFE BARSOOM) (SAFE HOME) (SAFE LILLIPUT) (SAFE OZ))

* (stratify '(((hostile ?u) (universe ?u) (not (safe ?u)))
              ((safe ?u) (universe ?u) (not (hostile ?u)))))
;; Error (SIMPLE-ERROR): The rules can't be stratified: HOSTILE depends on its own negation.
```

`stratify` put both `hostile` rules in the lowest stratum and the `safe` rule above them, so `evaluate` derived that Barsoom and Lilliput are hostile, Lilliput because Barsoom's warlords can reach it, before it decided which universes are safe.  Run without strata, in the order written, the `safe` rule ran first, before any `hostile` fact existed, and called every universe safe, Barsoom included; nothing took that back.  The pair of rules that define safety and hostility by each other's absence was refused, with the predicate whose stratum would never stop rising.

Stratified negation is the standard meaning of negation in Datalog, and it's what makes negated programs give one clear answer.  Programs that can't be stratified need other meanings, which logicians have defined, but which are harder to compute and harder to understand.  Sorites, the chapter's language, in Exercise 2.14.17, checks stratification at macroexpansion time, so that a program like the last one never gets as far as running.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-06-negation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-08-recursion/">Next &raquo;</a><li>
</ul>
