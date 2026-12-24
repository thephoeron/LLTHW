<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">Immutable Data</li>
</ol>

## Exercise 2.4.4

# Immutable Data


The pure frame treats data as *values*: once a list, a string or a number is made, it's never changed.  To change something, you build a new one that differs where you want it to, and the old one stays as it was, for anyone who still has it.  Numbers and characters already work this way; the pure frame asks the same of lists, vectors and strings.

There's one place where Common Lisp makes this a rule, not a choice: a literal, such as a quoted list or a string in the source code, may not be changed at all.  The consequences are undefined (CLHS 3.7.1), because the compiler is allowed to share literals, put them in read-only memory, or merge two that look the same.

### In the REPL

```lisp
(defun with-item (list item)
  "Return a new list with ITEM added at the end of LIST."
  (append list (list item)))

(defun without-item (list item)
  "Return a new list with ITEM removed from LIST."
  (remove item list))

(defparameter *supplies* '(water air seeds))

(list (with-item *supplies* 'fuel) (without-item *supplies* 'air) *supplies*)

(defun shout-name (name)
  "Return NAME in capitals, as a new string."
  (string-upcase name))

(let ((name "jubal"))
  (list (shout-name name) name))

(defun private-sort (list)
  "Return a sorted copy of LIST, changing only a private copy."
  (sort (copy-list list) #'string<))

(list (private-sort '("pool" "kitchen" "study")) (copy-tree '((1 2) (3 4))))
```

### What You Should See

```lisp
* (defun with-item (list item)
    "Return a new list with ITEM added at the end of LIST."
    (append list (list item)))
WITH-ITEM

* (defun without-item (list item)
    "Return a new list with ITEM removed from LIST."
    (remove item list))
WITHOUT-ITEM

* (defparameter *supplies* '(water air seeds))
*SUPPLIES*

* (list (with-item *supplies* 'fuel) (without-item *supplies* 'air) *supplies*)
((WATER AIR SEEDS FUEL) (WATER SEEDS) (WATER AIR SEEDS))

* (defun shout-name (name)
    "Return NAME in capitals, as a new string."
    (string-upcase name))
SHOUT-NAME

* (let ((name "jubal"))
    (list (shout-name name) name))
("JUBAL" "jubal")

* (defun private-sort (list)
    "Return a sorted copy of LIST, changing only a private copy."
    (sort (copy-list list) #'string<))
PRIVATE-SORT

* (list (private-sort '("pool" "kitchen" "study")) (copy-tree '((1 2) (3 4))))
(("kitchen" "pool" "study") ((1 2) (3 4)))
```

`with-item` and `without-item` each return a new list, and `*supplies*` is the same three items afterwards.  `string-upcase` makes a new string too; `nstring-upcase`, its destructive twin, would change the string it was given, and in this example the string is a literal, so that would be undefined.

`private-sort` is the one exception the frame allows: when a pure function needs to change something to do its job, it changes a private copy, made with `copy-list`, `copy-seq` or `copy-tree`.  `copy-list` copies the top-level conses of a list, `copy-tree` copies every cons down to the leaves, and `copy-seq` copies any sequence, including vectors and strings.  The copy belongs to the function, so changing it can't be seen from outside, and the function stays pure.

Building new data looks wasteful at first, and sometimes it is, as Exercise 2.4.19 measures.  But a new list usually doesn't need to copy the whole of the old one, as the next exercise shows, and data that never changes can be shared freely between functions, closures and threads, without anyone having to ask who else is using it.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-03-equational/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-05-sharing/">Next &raquo;</a><li>
</ul>
