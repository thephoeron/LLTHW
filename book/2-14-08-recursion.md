<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-14-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Recursive Rules</li>
</ol>

## Exercise 2.14.8

# Recursive Rules


A rule that uses its own predicate in its body is *recursive*, and recursion is where Datalog's power lies: the `reach` rules of Exercise 2.14.5 find paths of any length from two lines.  Recursive rules in Datalog always finish, which is a strong guarantee.  A Datalog fact can only contain constants that appear somewhere in the facts or rules, and there are finitely many facts that can be built from finitely many constants and predicates, so evaluation must run out of new facts eventually.

Here, the doors between universes form a graph with a cycle, which is where a naive recursive function would loop for ever.

### In the REPL

```lisp
(load "logic.lisp")

(defparameter *database* (make-database))

(dolist (fact '((door home oz) (door oz lilliput) (door lilliput home)
                (door lilliput wonderland) (door barsoom home)))
  (add-fact fact *database*))

(defparameter *rules*
  '(((reach ?a ?b) (door ?a ?b))
    ((reach ?a ?c) (reach ?a ?b) (door ?b ?c))
    ((round-trip ?u) (reach ?u ?u))
    ((one-way ?a ?b) (reach ?a ?b) (not (reach ?b ?a)))))

(evaluate *rules* *database*)

(query '(reach home ?where) *database*)

(query '(round-trip ?u) *database*)

(query '(one-way ?a ?b) *database*)

(length (facts-of 'reach *database*))
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (defparameter *database* (make-database))
*DATABASE*

* (dolist (fact '((door home oz) (door oz lilliput) (door lilliput home)
                  (door lilliput wonderland) (door barsoom home)))
    (add-fact fact *database*))
NIL

* (defparameter *rules*
    '(((reach ?a ?b) (door ?a ?b))
      ((reach ?a ?c) (reach ?a ?b) (door ?b ?c))
      ((round-trip ?u) (reach ?u ?u))
      ((one-way ?a ?b) (reach ?a ?b) (not (reach ?b ?a)))))
*RULES*

* (evaluate *rules* *database*)
#<HASH-TABLE :TEST EQL :COUNT 4 {12038C12F3}>

* (query '(reach home ?where) *database*)
((REACH HOME HOME) (REACH HOME LILLIPUT) (REACH HOME OZ)
 (REACH HOME WONDERLAND))

* (query '(round-trip ?u) *database*)
((ROUND-TRIP HOME) (ROUND-TRIP LILLIPUT) (ROUND-TRIP OZ))

* (query '(one-way ?a ?b) *database*)
((ONE-WAY BARSOOM HOME) (ONE-WAY BARSOOM LILLIPUT) (ONE-WAY BARSOOM OZ)
 (ONE-WAY BARSOOM WONDERLAND) (ONE-WAY HOME WONDERLAND)
 (ONE-WAY LILLIPUT WONDERLAND) (ONE-WAY OZ WONDERLAND))

* (length (facts-of 'reach *database*))
16
```

From home, the travellers can reach every universe on the cycle, home included, and Wonderland, but not Barsoom, whose door only leads out.  The universes on the cycle each have a round trip, and the one-way pairs are the trips with no way back.  Evaluation stopped by itself, with sixteen `reach` facts, even though the cycle means paths of any length exist, because Datalog collects facts, not paths, and there are only so many pairs of universes.

That guarantee is also Datalog's limit: it can't build new things, only relate the ones it has.  It can say that Wonderland is reachable, but not return the path, a list of universes, because a list is a new kind of value, built from others, which plain Datalog doesn't have.  The next exercise shows why, and what the next step needs.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-07-stratification/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-09-beyond-datalog/">Next &raquo;</a><li>
</ul>
