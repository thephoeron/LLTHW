<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Around Advice</li>
</ol>

## Exercise 2.22.3

# Around Advice


An `:around` method runs instead of the rest of the generic function, and calls `call-next-method` to run it, if and when it chooses.  That makes it the most powerful advice: it can time the call, by noting the time before and after; guard it, by refusing to call the rest when a condition fails; retry it; or cache it, by returning a remembered result instead of calling at all.  It can also change the arguments the rest is called with, by passing them to `call-next-method`, and change the result, by returning something else.

Power has a price: an `:around` method that forgets to call `call-next-method` silently replaces the whole function.  That's the first thing to check when an advised function stops doing its job.

### In the REPL

```lisp
(load "drill.lisp")

(defparameter *rico* (make-instance 'trooper :name "Rico" :ammunition 2))

(defmethod fire :around ((trooper trooper) target)
  (if (plusp (ammunition trooper))
      (call-next-method)
      (format nil "~A is out of ammunition." (name trooper))))

(list (fire *rico* "the bugs") (fire *rico* "the bugs") (fire *rico* "the bugs"))

(defvar *calls* 0
  "How many times an advance was actually ordered.")

(defmethod advance :around ((trooper trooper) metres)
  (incf *calls*)
  (call-next-method trooper (min metres 100)))

(advance *rico* 500)

(defmethod take-cover :around ((trooper trooper))
  (string-upcase (call-next-method)))

(take-cover *rico*)

(list *calls* (ammunition *rico*))
```

### What You Should See

```lisp
* (load "drill.lisp")
T

* (defparameter *rico* (make-instance 'trooper :name "Rico" :ammunition 2))
*RICO*

* (defmethod fire :around ((trooper trooper) target)
    (if (plusp (ammunition trooper))
        (call-next-method)
        (format nil "~A is out of ammunition." (name trooper))))
#<STANDARD-METHOD FIRE :AROUND (TROOPER T) {120C89D3E3}>

* (list (fire *rico* "the bugs") (fire *rico* "the bugs") (fire *rico* "the bugs"))
("Rico fires at the bugs." "Rico fires at the bugs."
 "Rico is out of ammunition.")

* (defvar *calls* 0
    "How many times an advance was actually ordered.")
*CALLS*

* (defmethod advance :around ((trooper trooper) metres)
    (incf *calls*)
    (call-next-method trooper (min metres 100)))
#<STANDARD-METHOD ADVANCE :AROUND (TROOPER T) {120C93D8E3}>

* (advance *rico* 500)
"Rico advances 100 metres."

* (defmethod take-cover :around ((trooper trooper))
    (string-upcase (call-next-method)))
#<STANDARD-METHOD TAKE-COVER :AROUND (TROOPER) {120CA19763}>

* (take-cover *rico*)
"RICO TAKES COVER."

* (list *calls* (ammunition *rico*))
(1 0)
```

The guard let Rico fire twice, and refused the third time, without the primary method ever knowing ammunition could run out.  The advice on `advance` changed an argument, capping an advance of 500 metres at 100; the advice on `take-cover` changed the result, shouting it.

Changing arguments and results is where advice stops being invisible.  A reader of `advance`'s primary method would expect an order of 500 metres to produce 500, and nothing in `drill.lisp` says otherwise; only the advice does, somewhere else.  Aspects are best kept to concerns that don't change what the advised code means, such as logging, timing and guarding, and kept away from ones that do.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-02-advice-methods/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-04-own-file/">Next &raquo;</a><li>
</ul>
