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

This exercise uses a small graph of routes between Earth and the colonies on the Moon and Ganymede:

```mermaid
flowchart LR
    earth["Earth"] --> supra_new_york["Supra-New-York"]
    earth --> luna["Luna"]
    supra_new_york --> ganymede["Ganymede"]
    luna --> luna_city["Luna City"]
```

The graph is built with `copy-tree`, so that it can be changed safely in the next exercise.

### In the REPL

```lisp
(defparameter *routes*
  (copy-tree '((earth supra-new-york luna)
               (supra-new-york ganymede)
               (luna luna-city)
               (luna-city)
               (ganymede))))

(defun neighbours (node graph)
  (cdr (assoc node graph)))

(neighbours 'earth *routes*)

(neighbours 'ganymede *routes*)

(neighbours 'callisto *routes*)

(assoc 'ganymede *routes*)

(assoc 'callisto *routes*)

(member 'luna (neighbours 'earth *routes*))

(member 'earth (neighbours 'luna *routes*))
```

### What You Should See

```lisp
* (defparameter *routes*
    (copy-tree '((earth supra-new-york luna)
                 (supra-new-york ganymede)
                 (luna luna-city)
                 (luna-city)
                 (ganymede))))
*ROUTES*

* (defun neighbours (node graph)
    (cdr (assoc node graph)))
NEIGHBOURS

* (neighbours 'earth *routes*)
(SUPRA-NEW-YORK LUNA)

* (neighbours 'ganymede *routes*)
NIL

* (neighbours 'callisto *routes*)
NIL

* (assoc 'ganymede *routes*)
(GANYMEDE)

* (assoc 'callisto *routes*)
NIL

* (member 'luna (neighbours 'earth *routes*))
(LUNA)

* (member 'earth (neighbours 'luna *routes*))
NIL
```

Each entry in `*routes*` is a proper list like `(EARTH SUPRA-NEW-YORK LUNA)`, so `neighbours` takes the `cdr` of the entry `assoc` finds: everywhere you can travel to directly from Earth.

`neighbours` returns `NIL` for both Ganymede and Callisto, but for different reasons: Ganymede is in the graph and has no routes out, while Callisto isn't in the graph at all.  As you saw in Exercise 1.5.5, `assoc` tells them apart, returning the entry `(GANYMEDE)` for one and `NIL` for the other.

`member` checks for a direct route.  There's one from Earth to Luna, but not the other way: in a directed graph, a connection from A to B says nothing about a connection from B to A.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-13-trees-as-code/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-15-paths/">Next &raquo;</a><li>
</ul>
