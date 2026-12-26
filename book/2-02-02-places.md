<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Places</li>
</ol>

## Exercise 2.2.2

# Places


`setf` doesn't only assign to variables.  Its first argument can be any *place*: a form that names a location where a value is stored, such as `(car list)`, `(aref vector 3)`, `(gethash key table)` or `(getf plist :name)`.  The rule is simple: if a form reads a value, `(setf form value)` writes one there instead.  You've used places since Exercise 1.8.12, one kind at a time.  In the imperative frame, they're the main tool.

The modify macros, `incf`, `decf`, `push` and `pop`, work on any place too, and they all follow a rule that matters when the place has parts with side effects: each part of the place is evaluated exactly once.

### In the REPL

```lisp
(defparameter *stores* (vector 10 20 30))

(defparameter *crew* (list :name "Mannie" :shift 2))

(defparameter *rations* (make-hash-table))


(setf (aref *stores* 1) 25)

(setf (getf *crew* :shift) 3)

(setf (gethash 'water *rations*) 40)

(incf (gethash 'water *rations*) 5)

(push 'arm (getf *crew* :tools))

(list *stores* *crew* (gethash 'water *rations*))

(let ((index 0))
  (incf (aref *stores* (incf index)) 100)
  (list index *stores*))
```

### What You Should See

```lisp
* (defparameter *stores* (vector 10 20 30))
*STORES*

* (defparameter *crew* (list :name "Mannie" :shift 2))
*CREW*

* (defparameter *rations* (make-hash-table))
*RATIONS*

* (setf (aref *stores* 1) 25)
25

* (setf (getf *crew* :shift) 3)
3

* (setf (gethash 'water *rations*) 40)
40

* (incf (gethash 'water *rations*) 5)
45

* (push 'arm (getf *crew* :tools))
(ARM)

* (list *stores* *crew* (gethash 'water *rations*))
(#(10 25 30) (:TOOLS (ARM) :NAME "Mannie" :SHIFT 3) 45)

* (let ((index 0))
    (incf (aref *stores* (incf index)) 100)
    (list index *stores*))
(1 #(10 125 30))
```

Each `setf` reads like the reader it replaces: `(aref *stores* 1)` reads the second element, so `(setf (aref *stores* 1) 25)` writes it.  `push` works on `(getf *crew* :tools)` even though the property list has no `:tools` yet, because `getf` as a place adds the property when it's missing, and `incf` on a hash table adds 5 to the 40 that's there.  The slots of an object, and the readers of a structure, are places too, and you'll meet them in Chapter 2.5.

The last example is the once-only rule at work.  `(incf (aref *stores* (incf index)) 100)` has to read the element and then write it back, so a naive expansion would evaluate `(incf index)` twice, and read one element and write the next.  The modify macros evaluate the index once, keep it, and use it for both the read and the write, so `index` ends up 1, and only the element at index 1 changes, from 25 to 125.  That's why you can use `incf` and `push` on any place without worrying about how they're expanded: `setf`, and the macros built on it, take care of the order for you.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-01-commands/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-03-swapping/">Next &raquo;</a><li>
</ul>
