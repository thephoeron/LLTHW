<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Compiling Rules</li>
</ol>

## Exercise 2.13.16

# Compiling Rules


The `rules` macro does at macroexpansion time everything that doesn't depend on the facts' values at run time: it sorts the statements, and works out the strata.  Its expansion then only has to build a database, add the facts, and evaluate each stratum in order, with the strata written into the expansion as quoted data.

Add to the end of `rules.lisp`:

```lisp
(defmacro rules (&body statements)
  "Return a database of every fact that the facts and rules in STATEMENTS imply."
  (multiple-value-bind (facts rules) (parse-statements statements)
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

(macroexpand-1 '(rules
                  (universe home)
                  (warlord barsoom)
                  (<- (hostile ?u) (warlord ?u))
                  (<- (safe ?u) (universe ?u) (not (hostile ?u)))))

(defparameter *travel*
  (rules
    (universe home)
    (universe oz)
    (universe barsoom)
    (door home oz)
    (door home barsoom)
    (warlord barsoom)
    (<- (hostile ?u) (warlord ?u))
    (<- (safe ?u) (universe ?u) (not (hostile ?u)))
    (<- (visit ?u) (door home ?u) (safe ?u))))

(query '(safe ?u) *travel*)

(query '(visit ?u) *travel*)
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (load "rules.lisp")
T

* (macroexpand-1 '(rules
                    (universe home)
                    (warlord barsoom)
                    (<- (hostile ?u) (warlord ?u))
                    (<- (safe ?u) (universe ?u) (not (hostile ?u)))))
(LET ((#:DATABASE812 (MAKE-DATABASE)))
  (DOLIST (FACT '((UNIVERSE HOME) (WARLORD BARSOOM)))
    (ADD-FACT FACT #:DATABASE812))
  (DOLIST
      (STRATUM
       '((((HOSTILE ?U) (WARLORD ?U)))
         (((SAFE ?U) (UNIVERSE ?U) (NOT (HOSTILE ?U)))))
       #:DATABASE812)
    (SEMI-NAIVE-EVALUATE STRATUM #:DATABASE812)))
T

* (defparameter *travel*
    (rules
      (universe home)
      (universe oz)
      (universe barsoom)
      (door home oz)
      (door home barsoom)
      (warlord barsoom)
      (<- (hostile ?u) (warlord ?u))
      (<- (safe ?u) (universe ?u) (not (hostile ?u)))
      (<- (visit ?u) (door home ?u) (safe ?u))))
*TRAVEL*

* (query '(safe ?u) *travel*)
((SAFE HOME) (SAFE OZ))

* (query '(visit ?u) *travel*)
((VISIT OZ))
```

The expansion holds the facts and the strata as quoted lists, computed once, when the macro expanded; at run time, only the evaluation remains.  The program then answers queries like any database: home and Oz are safe, and Oz is the only universe the travellers can visit through a door from home.

Doing the stratifying at macroexpansion time is more than a saving of time.  It means that a program whose negation can't be stratified is refused when it's compiled, as `stratify`'s error happens during expansion, which the next exercise makes deliberate, together with the other checks a program in the language needs.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-15-rules-language/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-17-checking-rules/">Next &raquo;</a><li>
</ul>
