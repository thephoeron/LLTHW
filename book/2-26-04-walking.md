<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">Code-Walking</li>
</ol>

## Exercise 2.26.4

# Code-Walking


Compiled code refers to the functions it calls.  In SBCL, a call to a global function by name goes through an *fdefn*, a small object holding the name's current definition, and the code object for the calling function keeps a list of the fdefns, functions and other constants it uses.  `sb-introspect:find-function-callees`, from the contrib module `sb-introspect`, returns the functions a function's code refers to that way, which is enough to walk an application's code: start from its *roots*, the functions it starts in, and follow every callee, and every callee's callees, until there's nothing new.  It's a search of a graph whose edges are calls, which has to visit each function once, in whatever order; this one takes them from a list used as a stack, so it goes depth first.

`reachable-functions` does the walk, keeping every function it's seen in a hash table, which is both the answer and the record that stops it going round a cycle.

Add to the end of `shaker.lisp`:

```lisp
(defun reachable-functions (roots)
  "Return a hash table of every function reachable from ROOTS, a list of functions, by following
the functions each one's compiled code refers to."
  (let ((seen (make-hash-table :test 'eq))
        (queue (copy-list roots)))
    (loop while queue
          do (let ((function (pop queue)))
               (unless (gethash function seen)
                 (setf (gethash function seen) t)
                 (dolist (callee (ignore-errors (sb-introspect:find-function-callees function)))
                   (push callee queue)))))
    seen))
```

### In the REPL

```lisp
(require :sb-introspect)

(load "tally.lisp")

(load "shaker.lisp")

(mapcar #'sb-kernel:%fun-name (sb-introspect:find-function-callees #'tally:main))

(defparameter *live* (shaker:reachable-functions (list #'tally:main)))

(hash-table-count *live*)

(defun reached-p (name)
  "Return true if the function named NAME is in *LIVE*."
  (and (gethash (fdefinition name) *live*) t))

(mapcar #'reached-p '(tally:count-words ppcre:split ppcre:scan ppcre:create-scanner alexandria:flatten drakma:http-request))
```

### What You Should See

```lisp
* (require :sb-introspect)
("SB-INTROSPECT")

* (load "tally.lisp")
T

* (load "shaker.lisp")
T

* (mapcar #'sb-kernel:%fun-name (sb-introspect:find-function-callees #'tally:main))
(TALLY:COUNT-WORDS)

* (defparameter *live* (shaker:reachable-functions (list #'tally:main)))
*LIVE*

* (hash-table-count *live*)
90

* (defun reached-p (name)
    "Return true if the function named NAME is in *LIVE*."
    (and (gethash (fdefinition name) *live*) t))
REACHED-P

* (mapcar #'reached-p '(tally:count-words ppcre:split ppcre:scan ppcre:create-scanner alexandria:flatten drakma:http-request))
(T T T T NIL NIL)
```

`main`'s code refers to `count-words` and to the standard functions it calls; the walk from `main` reached about ninety functions in all, through `count-words` into `cl-ppcre`'s `split`, and from there to the scanners and parsers `split` uses to compile its regular expression.  `alexandria:flatten` and `drakma:http-request` weren't reached, since nothing in tally calls them, directly or through anything else.

The walk stops at SBCL's own functions only because they have no callees that `find-function-callees` can see, many of them being written in a lower level of SBCL; the tree-shaker never removes SBCL's functions anyway, so it doesn't need to look inside them.  The walk is only as good as what compiled code says about itself, which the next exercise tests.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-03-roots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-05-more-walking/">Next &raquo;</a><li>
</ul>
