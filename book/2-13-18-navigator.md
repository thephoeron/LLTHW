<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-logic-programming/">Logic Programming</a></li>
  <li class="active">Gay Deceiver's Navigator</li>
</ol>

## Exercise 2.13.18

# Gay Deceiver's Navigator


Gay Deceiver can jump between universes, but not every jump is safe, and the travellers want answers to practical questions before they go: where can we get to from home without passing through a hostile universe, which universes can we reach but never get back from, and which are out of reach altogether?  Each question is a rule or two, and recursion, negation and stratification all play a part.  The whole program is one `rules` form.

### In the REPL

```lisp
(load "logic.lisp")

(load "rules.lisp")

(defparameter *navigator*
  (rules
    (universe home) (universe oz) (universe lilliput) (universe barsoom) (universe wonderland)
    (universe pellucidar)
    (door home oz) (door oz home) (door oz lilliput) (door lilliput oz)
    (door oz barsoom) (door barsoom wonderland) (door wonderland home)
    (door lilliput pellucidar)
    (warlord barsoom)
    (<- (hostile ?u) (warlord ?u))
    (<- (safe ?u) (universe ?u) (not (hostile ?u)))
    (<- (route ?a ?b) (door ?a ?b) (safe ?b))
    (<- (route ?a ?c) (route ?a ?b) (door ?b ?c) (safe ?c))
    (<- (stranded ?u) (route home ?u) (not (route ?u home)))
    (<- (out-of-reach ?u) (universe ?u) (not (route home ?u)) (not (hostile ?u)))))

(query '(route home ?u) *navigator*)

(query '(stranded ?u) *navigator*)

(query '(out-of-reach ?u) *navigator*)

(query '(hostile ?u) *navigator*)
```

### What You Should See

```lisp
* (load "logic.lisp")
T

* (load "rules.lisp")
T

* (defparameter *navigator*
    (rules
      (universe home) (universe oz) (universe lilliput) (universe barsoom) (universe wonderland)
      (universe pellucidar)
      (door home oz) (door oz home) (door oz lilliput) (door lilliput oz)
      (door oz barsoom) (door barsoom wonderland) (door wonderland home)
      (door lilliput pellucidar)
      (warlord barsoom)
      (<- (hostile ?u) (warlord ?u))
      (<- (safe ?u) (universe ?u) (not (hostile ?u)))
      (<- (route ?a ?b) (door ?a ?b) (safe ?b))
      (<- (route ?a ?c) (route ?a ?b) (door ?b ?c) (safe ?c))
      (<- (stranded ?u) (route home ?u) (not (route ?u home)))
      (<- (out-of-reach ?u) (universe ?u) (not (route home ?u)) (not (hostile ?u)))))
*NAVIGATOR*

* (query '(route home ?u) *navigator*)
((ROUTE HOME HOME) (ROUTE HOME LILLIPUT) (ROUTE HOME OZ)
 (ROUTE HOME PELLUCIDAR))

* (query '(stranded ?u) *navigator*)
((STRANDED PELLUCIDAR))

* (query '(out-of-reach ?u) *navigator*)
((OUT-OF-REACH WONDERLAND))

* (query '(hostile ?u) *navigator*)
((HOSTILE BARSOOM))
```

From home, avoiding Barsoom, the travellers can reach Oz, Lilliput and Pellucidar, and home itself, by way of Oz.  Pellucidar is a trap: its door leads in from Lilliput, and none leads out, so it's the one universe where they'd be stranded.  Wonderland is out of reach, because its only door in is from Barsoom; it's safe, but the only way to it isn't.

The program is fifteen facts and six rules, and it answers questions that would each take a graph search to answer by hand, with the negations evaluated in the right order without being asked.  Adding a door, or a warlord, changes every answer that depends on it, and nothing else needs to change, which is the paradigm's promise: state what's true, and let the engine work out the consequences.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-17-checking-rules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-19-costs/">Next &raquo;</a><li>
</ul>
