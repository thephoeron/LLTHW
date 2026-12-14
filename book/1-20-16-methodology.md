<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Write Your Own DSL: Methodology</li>
</ol>

## Exercise 1.20.16

# Write Your Own DSL: Methodology

You've built one DSL from start to finish.  Before you build your own, it's worth naming the steps you followed, so you can follow them again on purpose:

1. *Choose a domain.*  Datalog's domain is drawing conclusions from facts.
2. *Find its natural expression.*  Facts, rules and queries, with variables that stand for anyone; you wrote the grammar down before any code.
3. *Write the programs you want to be able to write,* with the answers they should give.  The facts and rules of the nest, and the people who should be in Anne's nest.
4. *Implement it:* the functions first---matching, evaluation, queries---tested at the REPL one at a time, and the macros last, to give the functions a syntax.

There's one more thing to learn from Datalog, and it's the hardest part of the job.  The meaning of a language can force decisions that its syntax never shows.  Here's what happens if you write a rule with `not` in it, which your grammar doesn't allow.

### In the REPL

```lisp
(load "datalog.lisp")

(load "nest.lisp")

(in-package :nest)

(deffact (household duke))

(deffact (household jubal))

(defrule (in-nest ?x)
  (water-brother ?x ?y))

(defrule (outsider ?x)
  (household ?x)
  (not (in-nest ?x)))

(?- (in-nest ?who))

(?- (outsider ?who))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :nest)
#<PACKAGE "NEST">

* (deffact (household duke))
((HOUSEHOLD DUKE) (SHARED-WATER JUBAL ANNE) (SHARED-WATER MIKE JUBAL)
 (SHARED-WATER MIKE BEN) (SHARED-WATER MIKE JILL))

* (deffact (household jubal))
((HOUSEHOLD JUBAL) (HOUSEHOLD DUKE) (SHARED-WATER JUBAL ANNE)
 (SHARED-WATER MIKE JUBAL) (SHARED-WATER MIKE BEN) (SHARED-WATER MIKE JILL))

* (defrule (in-nest ?x)
    (water-brother ?x ?y))
(((IN-NEST ?X) (WATER-BROTHER ?X ?Y))
 ((NEST ?X ?Z) (NEST ?X ?Y) (WATER-BROTHER ?Y ?Z))
 ((NEST ?X ?Y) (WATER-BROTHER ?X ?Y))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?Y ?X))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?X ?Y)))

* (defrule (outsider ?x)
    (household ?x)
    (not (in-nest ?x)))
(((OUTSIDER ?X) (HOUSEHOLD ?X) (NOT (IN-NEST ?X)))
 ((IN-NEST ?X) (WATER-BROTHER ?X ?Y))
 ((NEST ?X ?Z) (NEST ?X ?Y) (WATER-BROTHER ?Y ?Z))
 ((NEST ?X ?Y) (WATER-BROTHER ?X ?Y))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?Y ?X))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?X ?Y)))

* (?- (in-nest ?who))
(((?WHO . JUBAL)) ((?WHO . MIKE)) ((?WHO . ANNE)) ((?WHO . BEN))
 ((?WHO . JILL)))

* (?- (outsider ?who))
NIL
```

Duke is in the household and in nobody's nest, so he's an outsider---but the query finds no outsiders at all, and no error was signalled.  Your Datalog read `(not (in-nest ?x))` as an ordinary atom, with a predicate called `not`, and since there are no `not` facts, the rule never fired.  `check-rule` checks that a rule is safe, but not that its body follows the grammar.  That's the first lesson: check every part of the grammar, because a DSL that quietly misreads a program is worse than one that refuses it.  If you did the Extra Credit exercises, your `datalog.lisp` understands `not` and your `nest.lisp` already has these facts and rules, so what you see here will be different.

The second lesson is in what `not` would have to mean.  "Duke is not in a nest" can only be decided once every `in-nest` fact that can be derived has been.  But your evaluator works in rounds, deriving facts as it goes, and a rule that asks "is this *not* a fact?" in an early round can get an answer that a later round would contradict---and the evaluator never takes a fact back.  So adding `not` isn't a matter of syntax at all.  It changes how the whole program has to be evaluated: the rules have to be run in layers, every predicate that's negated finished before any rule that negates it, and some programs---two predicates that each negate the other---have no sensible layering and have to be refused.  Extra Credit Exercises 1.20.14 and 1.20.15 build exactly that.

So add a fifth step to the list, between the third and the fourth: *test the meaning before the syntax.*  For each feature, ask what a program using it should mean in every case you can think of---especially the awkward ones---and only then decide how to write it and how to implement it.  The syntax is the easy part; Lisp's reader does most of it for you.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-15-stratified-evaluation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-17-choosing-a-domain/">Next &raquo;</a><li>
</ul>
