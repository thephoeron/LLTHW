<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-05-00-lookups-trees/">Look-up Lists and Trees</a></li>
  <li class="active">Acyclic Graphs</li>
</ol>

## Exercise 1.5.16

# Acyclic Graphs

A *directed acyclic graph*, or DAG, is a directed graph with no cycles.  DAGs turn up whenever things depend on other things: the steps of a recipe, the order you should take courses in, or the order a program's files need to be loaded in---which is exactly what ASDF does with Lisp systems, as you'll see in Chapter 1.12.

In this exercise, each step of a recipe lists the steps that must be done before it.  `task-order` returns all the steps needed for a task, prerequisites first.  `visit` keeps two lists as it goes: `done`, the steps already put in order, so that no step is repeated; and `path`, the steps it is in the middle of visiting, so that it can detect a cycle and signal an error instead of searching forever.  This exercise uses `neighbours` from Exercise 1.5.14, so if you're starting a fresh session, define it again first.

```mermaid
flowchart BT
    gather["gather"] --> measure["measure"] --> mix["mix"] --> bake["bake"] --> serve["serve"]
    gather --> preheat["preheat"] --> bake
```

### In the REPL

```lisp
(defparameter *recipe*
  (copy-tree '((serve bake)
               (bake mix preheat)
               (mix measure)
               (measure gather)
               (preheat gather)
               (gather))))

(defun visit (task graph done path)
  (if (member task path)
      (error "~A depends on itself." task)
      (if (member task done)
          done
          (cons task (visit-all (neighbours task graph) graph done (cons task path))))))

(defun visit-all (tasks graph done path)
  (if (null tasks)
      done
      (visit-all (rest tasks) graph (visit (first tasks) graph done path) path)))

(defun task-order (task graph)
  (reverse (visit task graph nil nil)))

(task-order 'serve *recipe*)

(task-order 'preheat *recipe*)

(push 'serve (cdr (assoc 'gather *recipe*)))

(task-order 'serve *recipe*)
```

### What You Should See

```lisp
* (defparameter *recipe*
    (copy-tree '((serve bake)
                 (bake mix preheat)
                 (mix measure)
                 (measure gather)
                 (preheat gather)
                 (gather))))
*RECIPE*

* (defun visit (task graph done path)
    (if (member task path)
        (error "~A depends on itself." task)
        (if (member task done)
            done
            (cons task (visit-all (neighbours task graph) graph done (cons task path))))))
; in: DEFUN VISIT
;     (VISIT-ALL (NEIGHBOURS TASK GRAPH) GRAPH DONE (CONS TASK PATH))
; 
; caught STYLE-WARNING:
;   undefined function: COMMON-LISP-USER::VISIT-ALL
; 
; compilation unit finished
;   Undefined function:
;     VISIT-ALL
;   caught 1 STYLE-WARNING condition
VISIT

* (defun visit-all (tasks graph done path)
    (if (null tasks)
        done
        (visit-all (rest tasks) graph (visit (first tasks) graph done path) path)))
VISIT-ALL

* (defun task-order (task graph)
    (reverse (visit task graph nil nil)))
TASK-ORDER

* (task-order 'serve *recipe*)
(GATHER MEASURE MIX PREHEAT BAKE SERVE)

* (task-order 'preheat *recipe*)
(GATHER PREHEAT)

* (push 'serve (cdr (assoc 'gather *recipe*)))
(SERVE)

* (task-order 'serve *recipe*)
;; Error (SIMPLE-ERROR): SERVE depends on itself.
```

To serve, you need to bake; to bake, you need to mix and to preheat; and both of those depend on gathering your ingredients.  `task-order` returns `(GATHER MEASURE MIX PREHEAT BAKE SERVE)`: every step after the steps it depends on, and `gather` only once, even though two different steps need it.  That's the `done` list at work.  Asking for just `preheat` returns only the steps it needs.

Then the `push` makes `gather` depend on `serve`, which creates a cycle---you can't serve before you've gathered your ingredients.  This time, `visit` finds `serve` in its `path`, the list of steps it's in the middle of visiting, and signals an error that explains the problem, instead of exhausting the stack like `find-path` did in the last exercise.  Detecting the mistake and saying so clearly is far kinder to whoever has to fix it.

<ul class="pager">
  <li class="previous"><a href="/book/1-05-15-paths/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-17-tries/">Next &raquo;</a><li>
</ul>
