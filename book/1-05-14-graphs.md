<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Graphs</li>
</ol>

## Exercise 1.5.14

# Graphs

A tree only lets each node be reached from one parent.  A *graph* is more general: any node can be connected to any other.  A common way to represent a graph in Lisp is as an alist, where each entry's key is a node and the rest of the entry is the list of nodes it connects to, called its *neighbours*.  In a *directed* graph, each connection only goes one way, like travel routes from one place to another.

This exercise uses a small graph of routes between Earth and the settlements on Mars and the Moon:

```mermaid
flowchart LR
    earth["Earth"] --> goddard_city["Goddard City"]
    earth --> new_batavia["New Batavia"]
    goddard_city --> old_town["Old Town"]
    new_batavia --> lippershey_field["Lippershey Field"]
```

The graph is built with `copy-tree`, so that it can be changed safely in the next exercise.

### In the REPL

```lisp
(defparameter *routes*
  (copy-tree '((earth goddard-city new-batavia)
               (goddard-city old-town)
               (new-batavia lippershey-field)
               (lippershey-field)
               (old-town))))

(defun neighbours (node graph)
  (cdr (assoc node graph)))

(neighbours 'earth *routes*)

(neighbours 'old-town *routes*)

(neighbours 'new-paris *routes*)

(assoc 'old-town *routes*)

(assoc 'new-paris *routes*)

(member 'new-batavia (neighbours 'earth *routes*))

(member 'earth (neighbours 'new-batavia *routes*))
```

### What You Should See

```lisp
* (defparameter *routes*
    (copy-tree '((earth goddard-city new-batavia)
                 (goddard-city old-town)
                 (new-batavia lippershey-field)
                 (lippershey-field)
                 (old-town))))
*ROUTES*

* (defun neighbours (node graph)
    (cdr (assoc node graph)))
NEIGHBOURS

* (neighbours 'earth *routes*)
(GODDARD-CITY NEW-BATAVIA)

* (neighbours 'old-town *routes*)
NIL

* (neighbours 'new-paris *routes*)
NIL

* (assoc 'old-town *routes*)
(OLD-TOWN)

* (assoc 'new-paris *routes*)
NIL

* (member 'new-batavia (neighbours 'earth *routes*))
(NEW-BATAVIA)

* (member 'earth (neighbours 'new-batavia *routes*))
NIL
```

Each entry in `*routes*` is a proper list like `(EARTH GODDARD-CITY NEW-BATAVIA)`, so `neighbours` takes the `cdr` of the entry `assoc` finds: everywhere you can travel to directly from Earth.

`neighbours` returns `NIL` for both Old Town and New Paris, but for different reasons: Old Town is in the graph and has no routes out, while New Paris isn't in the graph at all.  As you saw in Exercise 1.5.5, `assoc` tells them apart, returning the entry `(OLD-TOWN)` for one and `NIL` for the other.

`member` checks for a direct route.  There's one from Earth to New Batavia, but not the other way: in a directed graph, a connection from A to B says nothing about a connection from B to A.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-13-trees-as-code/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-15-paths/">Next &raquo;</a><li>
</ul>
