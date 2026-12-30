<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Agents That Reason</li>
</ol>

## Exercise 2.15.15

# Agents That Reason


An agent's beliefs are more useful when it can draw conclusions from them.  Chapter 2.14's rules do exactly that, and an agent can carry a set of them, and apply them to its beliefs after every perception, so that it believes the consequences of what it sees, not just what it sees.  `conclude` applies rules, in the same form as Chapter 2.14's, a head and body patterns, to an agent's beliefs until they produce nothing new, which is naive evaluation, enough for the small belief bases agents have.

Add to the end of `agents.lisp`:

```lisp
(defun conclude (agent rules)
  "Apply RULES, each a head and body patterns, to AGENT's beliefs until they derive nothing new; return the new beliefs."
  (loop with derived = '()
        for new = (loop for (head . body) in rules
                        nconc (loop for bindings in (holds agent body)
                                    for fact = (instantiate head bindings)
                                    unless (believes-p agent fact)
                                      collect (believe agent fact)))
        while new
        do (setf derived (append derived new))
        finally (return derived)))
```

### In the REPL

```lisp
(load "agents.lisp")

(defparameter *rules*
  '(((family ?a ?b) (parent ?a ?b))
    ((family ?a ?b) (parent ?b ?a))
    ((family ?a ?c) (family ?a ?b) (family ?b ?c))
    ((welcome-warmly ?who) (guest ?who) (family lazarus ?who))))

(defparameter *mary* (make-instance 'agent :name "Mary"))

(perceive-facts *mary* '((parent lazarus zaccur) (parent zaccur justin) (guest justin) (guest ford)) '())

(conclude *mary* *rules*)

(holds *mary* '((welcome-warmly ?who)))

(length (holds *mary* '((family ?a ?b))))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defparameter *rules*
    '(((family ?a ?b) (parent ?a ?b))
      ((family ?a ?b) (parent ?b ?a))
      ((family ?a ?c) (family ?a ?b) (family ?b ?c))
      ((welcome-warmly ?who) (guest ?who) (family lazarus ?who))))
*RULES*

* (defparameter *mary* (make-instance 'agent :name "Mary"))
*MARY*

* (perceive-facts *mary* '((parent lazarus zaccur) (parent zaccur justin) (guest justin) (guest ford)) '())
NIL

* (conclude *mary* *rules*)
((FAMILY ZACCUR JUSTIN) (FAMILY LAZARUS ZACCUR) (FAMILY JUSTIN ZACCUR)
 (FAMILY ZACCUR LAZARUS) (FAMILY JUSTIN JUSTIN) (FAMILY JUSTIN LAZARUS)
 (FAMILY ZACCUR ZACCUR) (FAMILY LAZARUS JUSTIN) (FAMILY LAZARUS LAZARUS)
 (WELCOME-WARMLY JUSTIN))

* (holds *mary* '((welcome-warmly ?who)))
(((?WHO . JUSTIN)))

* (length (holds *mary* '((family ?a ?b))))
9
```

From two facts about parents, Mary concluded who's family to whom, both ways and through other family, and then that Justin, a guest who is Lazarus's descendant, should be welcomed warmly, while Ford, who isn't family, gets the ordinary welcome.  Her new beliefs include some odd ones, such as each person being family to themselves, through a path there and back; the rules don't exclude it, and for this question it doesn't matter.

Rules give an agent a way to turn perception into understanding, and they're the classic connection between agents and logic programming: an agent's plans can test derived beliefs in their contexts, as easily as perceived ones.  Some agent languages, such as AgentSpeak, the language of Jason, are built on exactly this mix of BDI and logic programming.  The chapter's own language, in the next exercise, describes the BDI side.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-14-blackboards/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-16-agent-language/">Next &raquo;</a><li>
</ul>
