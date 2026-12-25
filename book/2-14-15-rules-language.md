<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Sorites: A Language of Rules</li>
</ol>

## Exercise 2.14.15

# Sorites: A Language of Rules


The Datalog engine works, but writing a program for it means quoting lists of facts and rules, adding them to a database by hand, and remembering to stratify.  Sorites, the chapter's language, puts a whole program in one form.  A `rules` form contains *statements*: a fact is written as itself, `(door home oz)`, and a rule is written with `<-`, Prolog's arrow, before its head and body, `(<- (safe ?u) (universe ?u) (not (hostile ?u)))`, read "safe ?u if universe ?u and not hostile ?u".  The form's value is a database with every fact the program implies, ready for `query`.

```lisp
(rules
  (universe home)
  (universe barsoom)
  (warlord barsoom)
  (<- (hostile ?u) (warlord ?u))
  (<- (safe ?u) (universe ?u) (not (hostile ?u))))
```

This exercise writes the part of Sorites that reads its statements: `parse-statements` sorts them into facts and rules, turning each rule into the engine's form, a list of a head and its body.

Create `rules.lisp`:

```lisp
;;;; rules.lisp --- Sorites: a Datalog program as one form, checked at macroexpansion time

(defun rule-statement-p (statement)
  "Return true if STATEMENT is a rule, written (<- head body...)."
  (eq (first statement) '<-))

(defun parse-statements (statements)
  "Return the facts among STATEMENTS, and their rules in the engine's form, (head body...), as two values."
  (values (remove-if #'rule-statement-p statements)
          (mapcar #'rest (remove-if-not #'rule-statement-p statements))))
```

### In the REPL

```lisp
(load "logic.lisp")

(load "rules.lisp")

(defparameter *statements*
  '((universe home)
    (universe barsoom)
    (warlord barsoom)
    (<- (hostile ?u) (warlord ?u))
    (<- (safe ?u) (universe ?u) (not (hostile ?u)))))

(multiple-value-list (parse-statements *statements*))

(multiple-value-bind (facts rules) (parse-statements *statements*)
  (declare (ignore facts))
  (mapcar (lambda (stratum) (mapcar #'caar stratum)) (stratify rules)))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (load "rules.lisp")
T

* (defparameter *statements*
    '((universe home)
      (universe barsoom)
      (warlord barsoom)
      (<- (hostile ?u) (warlord ?u))
      (<- (safe ?u) (universe ?u) (not (hostile ?u)))))
*STATEMENTS*

* (multiple-value-list (parse-statements *statements*))
(((UNIVERSE HOME) (UNIVERSE BARSOOM) (WARLORD BARSOOM))
 (((HOSTILE ?U) (WARLORD ?U)) ((SAFE ?U) (UNIVERSE ?U) (NOT (HOSTILE ?U)))))

* (multiple-value-bind (facts rules) (parse-statements *statements*)
    (declare (ignore facts))
    (mapcar (lambda (stratum) (mapcar #'caar stratum)) (stratify rules)))
((HOSTILE) (SAFE))
```

The facts stayed as they were, and each rule lost its arrow, becoming the list of a head and a body that `semi-naive-evaluate` expects.  The rules then stratify as in Exercise 2.14.7, `hostile` below `safe`.

The arrow is the only syntax that Sorites adds, and it's there so that a fact and a rule can't be confused: without it, a rule would be a list whose first element is a list, which is easy to misread.  Everything else is the engine's own representation, written out, so a program in Sorites is plain data, which is what lets the macro in the next exercise do all its work at macroexpansion time.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-14-negation-as-failure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-16-compiling-rules/">Next &raquo;</a><li>
</ul>
