<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-26-00-tree-shaker/">Extra Credit: Write a Tree-Shaker</a></li>
  <li class="active">More Code-Walking</li>
</ol>

## Exercise 2.26.5

# More Code-Walking


A walk over compiled code finds every function called by name in the code it walks.  A Lisp program can reach a function in other ways, and a tree-shaker that doesn't know about them removes functions the program still needs.  A function named at run time, by `intern` or `find-symbol` on a string, and called with `funcall`, never appears in any code.  A generic function's methods aren't callees of the code that calls it: the code calls the generic function, and the generic function chooses its methods at run time, from its own data.  The printer calls `print-object`, the reader calls reader macros from the readtable, and a stream calls the functions stored in its structure; none of those are callees of the code that prints, reads or writes.

Each of these is a kind of *indirection*, and a whole-program tree-shaker has to treat every one as a root, or keep everything in the packages it might reach.  This chapter's shaker takes the second way: it keeps whole packages the application names, and only prunes the libraries'.

### In the REPL

```lisp
(require :sb-introspect)

(load "shaker.lisp")

(defun shout (text)
  "Return TEXT in capitals."
  (string-upcase text))

(defun by-name (name text)
  "Call the function whose name is the string NAME on TEXT."
  (funcall (find-symbol (string-upcase name)) text))

(defgeneric describe-load (load)
  (:documentation "Describe a load for the catapult."))

(defmethod describe-load ((load integer))
  (format nil "~D tonnes" load))

(defun manifest (load)
  "Describe LOAD."
  (describe-load load))

(let ((live (shaker:reachable-functions (list #'by-name #'manifest))))
  (list (by-name "shout" "luna")
        (and (gethash #'shout live) t)
        (manifest 30)
        (and (gethash #'describe-load live) t)
        (and (gethash (sb-mop:method-function (first (sb-mop:generic-function-methods #'describe-load))) live) t)))
```

### What You Should See

```lisp
* (require :sb-introspect)
NIL

* (load "shaker.lisp")
T

* (defun shout (text)
    "Return TEXT in capitals."
    (string-upcase text))
SHOUT

* (defun by-name (name text)
    "Call the function whose name is the string NAME on TEXT."
    (funcall (find-symbol (string-upcase name)) text))
BY-NAME

* (defgeneric describe-load (load)
    (:documentation "Describe a load for the catapult."))
#<STANDARD-GENERIC-FUNCTION DESCRIBE-LOAD (0)>

* (defmethod describe-load ((load integer))
    (format nil "~D tonnes" load))
#<STANDARD-METHOD DESCRIBE-LOAD (INTEGER) {120A9F1C93}>

* (defun manifest (load)
    "Describe LOAD."
    (describe-load load))
MANIFEST

* (let ((live (shaker:reachable-functions (list #'by-name #'manifest))))
    (list (by-name "shout" "luna")
          (and (gethash #'shout live) t)
          (manifest 30)
          (and (gethash #'describe-load live) t)
          (and (gethash (sb-mop:method-function (first (sb-mop:generic-function-methods #'describe-load))) live) t)))
("LUNA" NIL "30 tonnes" T NIL)
```

`by-name` called `shout`, and the walk from `by-name` never found it, since its name was a string until the program ran.  `manifest` reached the generic function `describe-load`, which the walk found, and not its method, which is where the work is done; pruning the method's function would leave `manifest` calling a generic function with no applicable method.

None of these mistakes would show when the shaker runs, or when the image is saved: only when the shaken application reaches the function it lost, perhaps on an input nobody tested.  That's the main reason the open-source Lisps don't shake trees by default, and why the commercial ones that do give you ways to say what to keep, as Exercise 2.26.14 shows.

<ul class="pager">
  <li class="previous"><a href="/book/2-26-04-walking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-26-06-pruning/">Next &raquo;</a><li>
</ul>
