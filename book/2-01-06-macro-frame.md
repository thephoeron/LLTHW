<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">A Paradigm as a Macro</li>
</ol>

## Exercise 2.1.6

# A Paradigm as a Macro


The second tool is a macro that checks the code it's given before it expands, as `defrule` checked each rule for safety in Exercise 1.29.12.  A package controls names; a macro can look at the shape of the code, and refuse it with an error that says exactly what's wrong, before the code ever runs.

`with-no-assignment` takes a body, walks through it looking for forms that start with an operator that assigns or destroys, and signals an error at macroexpansion time if it finds one.  Otherwise it expands into a plain `progn`, so code that passes costs nothing at run time.

### In the REPL

```lisp
(defparameter *assigning-operators*
  '(setf setq incf decf push pop sort nconc rplaca rplacd)
  "The operators that a block of code in a functional frame may not use.")

(defun assignments-in (form)
  "Return the forms in FORM that start with an assigning operator."
  (cond ((atom form) '())
        ((member (first form) *assigning-operators*) (list form))
        (t (loop for part in form
                 append (assignments-in part)))))

(defmacro with-no-assignment (&body body)
  "Run BODY, after checking that it never assigns or destroys anything."
  (let ((found (assignments-in body)))
    (when found
      (error "Assignment in a block that forbids it: ~S" (first found)))
    `(progn ,@body)))

(with-no-assignment
  (let ((prices '(3 1/2 2)))
    (reduce #'min prices)))

(with-no-assignment
  (let ((prices (list 3 1/2 2)))
    (first (sort prices #'<))))

(with-no-assignment
  (let ((instructions '(setf x 1)))
    (length instructions)))

(defmacro bump (place)
  "Add 1 to PLACE."
  `(incf ,place))

(with-no-assignment
  (let ((count 0))
    (bump count)
    count))
```

### What You Should See

```lisp
* (defparameter *assigning-operators*
    '(setf setq incf decf push pop sort nconc rplaca rplacd)
    "The operators that a block of code in a functional frame may not use.")
*ASSIGNING-OPERATORS*

* (defun assignments-in (form)
    "Return the forms in FORM that start with an assigning operator."
    (cond ((atom form) '())
          ((member (first form) *assigning-operators*) (list form))
          (t (loop for part in form
                   append (assignments-in part)))))
ASSIGNMENTS-IN

* (defmacro with-no-assignment (&body body)
    "Run BODY, after checking that it never assigns or destroys anything."
    (let ((found (assignments-in body)))
      (when found
        (error "Assignment in a block that forbids it: ~S" (first found)))
      `(progn ,@body)))
WITH-NO-ASSIGNMENT

* (with-no-assignment
    (let ((prices '(3 1/2 2)))
      (reduce #'min prices)))
1/2

* (with-no-assignment
    (let ((prices (list 3 1/2 2)))
      (first (sort prices #'<))))
;; Error (SIMPLE-ERROR): Assignment in a block that forbids it: (SORT PRICES #'<)

* (with-no-assignment
    (let ((instructions '(setf x 1)))
      (length instructions)))
;; Error (SIMPLE-ERROR): Assignment in a block that forbids it: (SETF X 1)

* (defmacro bump (place)
    "Add 1 to PLACE."
    `(incf ,place))
BUMP

* (with-no-assignment
    (let ((count 0))
      (bump count)
      count))
1
```

The first block passes and runs, and the second is refused at expansion time, with the `sort` form in the message.  A package couldn't catch that one, because `sort` is a perfectly good name in `pure`; the macro catches it because it looks at what the code does, not what it's called.

The last two blocks show why walking code by hand is harder than it looks.  The third block has no assignment in it at all: `(setf x 1)` is quoted data, a list of three symbols, and the walker can't tell data from code, so it refuses it anyway.  The fourth block is the opposite mistake.  `bump` is a macro that expands into `incf`, but the walker only sees `(bump count)`, so it lets the assignment through, and the block returns 1.

To get both right, a walker has to understand every special form, so it knows which parts of a form are code and which are data, and it has to expand every macro before it looks.  That's a *code walker*, and writing a correct one is a real job, which Chapter 2.7 takes on.  For a frame you'll use yourself, a simple check like this one is still worth having, as long as you know what it can't see.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-05-package-frame/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-07-metaclass-frame/">Next &raquo;</a><li>
</ul>
