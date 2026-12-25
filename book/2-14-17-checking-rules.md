<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Checking Rules</li>
</ol>

## Exercise 2.14.17

# Checking Rules


Three more mistakes can be found in a `rules` form's text, before anything runs.  A predicate used with different numbers of arguments in different places, `(door home oz)` here and `(door home)` there, is almost always a typing mistake, and it silently matches nothing.  A fact with a variable in it, `(door home ?u)`, isn't a fact at all, since a fact must be ground.  And an unsafe rule, from Exercise 2.14.6, can't be evaluated.  Together with stratification, which `rules` already checks, that covers what can go wrong with a Datalog program before it runs.

Add to the end of `rules.lisp`:

```lisp
(defun check-statements (facts rules)
  "Signal an error, at macroexpansion time, unless FACTS are ground, RULES are safe, and every predicate has one arity."
  (let ((arities (make-hash-table)))
    (dolist (literal (append facts
                             (mapcar #'first rules)
                             (mapcar (lambda (literal) (if (negative-p literal) (second literal) literal))
                                     (mapcan (lambda (rule) (copy-list (rest rule))) rules))))
      (let ((known (gethash (first literal) arities)))
        (cond ((null known) (setf (gethash (first literal) arities) (length (rest literal))))
              ((/= known (length (rest literal)))
               (error "~S is used with ~D argument~:P in ~S, but with ~D elsewhere."
                      (first literal) (length (rest literal)) literal known))))))
  (dolist (fact facts)
    (when (some #'variable-p fact)
      (error "The fact ~S has a variable in it; a fact must say exactly what's true." fact)))
  (dolist (rule rules)
    (unless (safe-rule-p rule)
      (error "The rule for ~S is unsafe: every variable in its head and its negations must appear in a positive literal."
             (first rule)))))
```

Replace `rules` in `rules.lisp` with:

```lisp
(defmacro rules (&body statements)
  "Return a database of every fact that the facts and rules in STATEMENTS imply.
Refuse, at macroexpansion time, a program with mixed arities, facts with variables, unsafe rules,
or negation that can't be stratified."
  (multiple-value-bind (facts rules) (parse-statements statements)
    (check-statements facts rules)
    (let ((database (gensym "DATABASE")))
      `(let ((,database (make-database)))
         (dolist (fact ',facts)
           (add-fact fact ,database))
         (dolist (stratum ',(stratify rules) ,database)
           (semi-naive-evaluate stratum ,database))))))
```

### In the REPL

```lisp
(load "logic.lisp")

(load "rules.lisp")

(macroexpand-1 '(rules (door home oz) (<- (near ?u) (door home))))

(macroexpand-1 '(rules (door home ?u)))

(macroexpand-1 '(rules (universe oz) (<- (safe ?u) (not (hostile ?u)))))

(macroexpand-1 '(rules (universe oz)
                  (<- (hostile ?u) (universe ?u) (not (safe ?u)))
                  (<- (safe ?u) (universe ?u) (not (hostile ?u)))))

(query '(near ?u) (rules (door home oz) (door oz lilliput) (<- (near ?u) (door home ?u))))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (load "rules.lisp")
T

* (macroexpand-1 '(rules (door home oz) (<- (near ?u) (door home))))
;; Error (SIMPLE-ERROR): DOOR is used with 1 argument in (DOOR HOME), but with 2 elsewhere.

* (macroexpand-1 '(rules (door home ?u)))
;; Error (SIMPLE-ERROR): The fact (DOOR HOME ?U) has a variable in it; a fact must say exactly what's true.

* (macroexpand-1 '(rules (universe oz) (<- (safe ?u) (not (hostile ?u)))))
;; Error (SIMPLE-ERROR): The rule for (SAFE ?U) is unsafe: every variable in its head and its negations must appear in a positive literal.

* (macroexpand-1 '(rules (universe oz)
                    (<- (hostile ?u) (universe ?u) (not (safe ?u)))
                    (<- (safe ?u) (universe ?u) (not (hostile ?u)))))
;; Error (SIMPLE-ERROR): The rules can't be stratified: HOSTILE depends on its own negation.

* (query '(near ?u) (rules (door home oz) (door oz lilliput) (<- (near ?u) (door home ?u))))
((NEAR OZ))
```

Each bad program was refused while the macro expanded, with a message that names the literal or rule at fault: the `door` with one argument, the fact with a variable, the rule whose negation has nothing to bind its variable, and the pair of rules that negate each other, refused by `stratify`.  The good program ran as before.

`check-statements` puts the arity check first, so that a mistyped predicate is reported as what it is, rather than as some other problem it causes.  `copy-list` keeps `mapcan`, which joins lists destructively, from changing the rules themselves.  With these checks, a program that gets past `rules` is guaranteed to finish, and to mean one thing, which is more than most languages can promise about their programs before they run.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-16-compiling-rules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-18-navigator/">Next &raquo;</a><li>
</ul>
