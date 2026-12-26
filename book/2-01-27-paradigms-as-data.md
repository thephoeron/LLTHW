<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Paradigms as Data</li>
</ol>

## Extra Credit Exercise 2.1.27

# Paradigms as Data


Van Roy draws the paradigms as a diagram, in which each one is reached from a simpler one by adding a single concept.  You can do something similar with this chapter's tour, and since this is Lisp, the diagram can be data that you query, rather than a picture.  Here is each paradigm from Exercises 2.1.9 to 2.1.24, with the paradigm it builds on and the concept it adds.  The choices are this chapter's, not Van Roy's: his diagram is much larger, and draws some of these lines differently.

### In the REPL

```lisp
(defparameter *paradigms*
  '((functional         nil          closures)
    (imperative         functional   named-state)
    (structured         imperative   structured-exits)
    (object-oriented    imperative   dispatch-on-classes)
    (concurrent         imperative   independence)
    (cooperative        imperative   suspension)
    (reactive           functional   dependencies)
    (dataflow           functional   fusion)
    (logic              functional   search)
    (constraint         logic        constraints)
    (probabilistic      functional   distributions)
    (agent-oriented     concurrent   goals)
    (metaprogramming    functional   code-as-data)
    (reflective         metaprogramming self-description)
    (aspect-oriented    reflective   advice))
  "Each paradigm in this chapter's tour, the one it builds on, and the
concept it adds.")

(defun concepts-of (paradigm)
  "Return every concept that PARADIGM is built from, simplest first."
  (let ((entry (assoc paradigm *paradigms*)))
    (when entry
      (append (concepts-of (second entry)) (list (third entry))))))

(defun built-on (paradigm)
  "Return every paradigm that builds on PARADIGM, directly or not."
  (loop for (name parent) in *paradigms*
        when (eq parent paradigm)
          append (cons name (built-on name))))

(concepts-of 'agent-oriented)

(concepts-of 'aspect-oriented)

(built-on 'imperative)

(remove-if-not (lambda (paradigm)
                 (member 'named-state (concepts-of paradigm)))
               (mapcar #'first *paradigms*))
```

### What You Should See

```lisp
* (defparameter *paradigms*
    '((functional         nil          closures)
      (imperative         functional   named-state)
      (structured         imperative   structured-exits)
      (object-oriented    imperative   dispatch-on-classes)
      (concurrent         imperative   independence)
      (cooperative        imperative   suspension)
      (reactive           functional   dependencies)
      (dataflow           functional   fusion)
      (logic              functional   search)
      (constraint         logic        constraints)
      (probabilistic      functional   distributions)
      (agent-oriented     concurrent   goals)
      (metaprogramming    functional   code-as-data)
      (reflective         metaprogramming self-description)
      (aspect-oriented    reflective   advice))
    "Each paradigm in this chapter's tour, the one it builds on, and the
concept it adds.")
*PARADIGMS*

* (defun concepts-of (paradigm)
    "Return every concept that PARADIGM is built from, simplest first."
    (let ((entry (assoc paradigm *paradigms*)))
      (when entry
        (append (concepts-of (second entry)) (list (third entry))))))
CONCEPTS-OF

* (defun built-on (paradigm)
    "Return every paradigm that builds on PARADIGM, directly or not."
    (loop for (name parent) in *paradigms*
          when (eq parent paradigm)
            append (cons name (built-on name))))
BUILT-ON

* (concepts-of 'agent-oriented)
(CLOSURES NAMED-STATE INDEPENDENCE GOALS)

* (concepts-of 'aspect-oriented)
(CLOSURES CODE-AS-DATA SELF-DESCRIPTION ADVICE)

* (built-on 'imperative)
(STRUCTURED OBJECT-ORIENTED CONCURRENT AGENT-ORIENTED COOPERATIVE)

* (remove-if-not (lambda (paradigm)
                   (member 'named-state (concepts-of paradigm)))
                 (mapcar #'first *paradigms*))
(IMPERATIVE STRUCTURED OBJECT-ORIENTED CONCURRENT COOPERATIVE AGENT-ORIENTED)
```

`concepts-of` follows the chain back to the root, so an agent-oriented program, on this map, is built from closures, named state, independence and goals.  `built-on` follows it the other way, and finds every paradigm in the tour that rests on the imperative one.  The last question is Van Roy's favourite: which paradigms need named state?  Exactly the ones on the imperative branch.  The functional branch, with logic, constraints, probability and the rest, gets by without it, which is why those paradigms can be described so simply, and why mixing state into them needs care.

The data is the interesting part.  Change one line, say to make the object-oriented frame build on the functional one, as some languages do, and every answer that depends on it changes with it.  That's a small taste of what Exercise 2.1.8 called a language for a domain: a description that the program can reason about, here a description of programs themselves.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-26-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-28-reader/">Next &raquo;</a><li>
</ul>
