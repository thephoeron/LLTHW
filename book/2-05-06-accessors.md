<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Readers, Writers and Accessors</li>
</ol>

## Exercise 2.5.6

# Readers, Writers and Accessors


`slot-value` works, but it ties the code that uses an object to the names of its slots, which are part of how the object is built, not of what it does.  CLOS's answer is to ask `defclass` for functions instead.  `:reader` defines a generic function that reads the slot; `:writer` defines one that sets it; and `:accessor` defines a reader that `setf` can also use to set it, which is what you'll want most of the time.  Because they're generic functions, you can add methods to them later, to compute a value or check one, and none of the code that calls them has to change.

`with-slots` and `with-accessors` bind names to slots or accessors for the length of a body, for code that uses several of them at once.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name
         :documentation "What the person is called.")
   (calling :initarg :calling :initform "none" :accessor calling
            :documentation "What the person does for a living.")
   (cash :initarg :cash :initform 0 :reader cash :writer set-cash
         :documentation "Money in the local currency."))
  (:documentation "Someone in one of Alec's worlds."))

(defparameter *alec* (make-instance 'person :name "Alec" :calling "deacon" :cash 40))

(list (name *alec*) (calling *alec*) (cash *alec*))

(setf (calling *alec*) "dishwasher")

(set-cash 3 *alec*)

(with-accessors ((who name) (job calling)) *alec*
  (format nil "~A works as a ~A." who job))

(with-slots (cash) *alec*
  (incf cash 10)
  cash)

(defmethod calling :around ((person person))
  (string-upcase (call-next-method)))

(calling *alec*)

(setf (name *alec*) "Alex")
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name :reader name
           :documentation "What the person is called.")
     (calling :initarg :calling :initform "none" :accessor calling
              :documentation "What the person does for a living.")
     (cash :initarg :cash :initform 0 :reader cash :writer set-cash
           :documentation "Money in the local currency."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defparameter *alec* (make-instance 'person :name "Alec" :calling "deacon" :cash 40))
*ALEC*

* (list (name *alec*) (calling *alec*) (cash *alec*))
("Alec" "deacon" 40)

* (setf (calling *alec*) "dishwasher")
"dishwasher"

* (set-cash 3 *alec*)
3

* (with-accessors ((who name) (job calling)) *alec*
    (format nil "~A works as a ~A." who job))
"Alec works as a dishwasher."

* (with-slots (cash) *alec*
    (incf cash 10)
    cash)
13

* (defmethod calling :around ((person person))
    (string-upcase (call-next-method)))
#<STANDARD-METHOD CALLING :AROUND (PERSON) {120D00DB63}>

* (calling *alec*)
"DISHWASHER"

* (setf (name *alec*) "Alex")
;; Error (UNDEFINED-FUNCTION): The function (COMMON-LISP:SETF COMMON-LISP-USER::NAME) is undefined.
```

`name` is read-only from outside, `calling` can be read and set, and `cash` has a reader and a separately named writer, which takes the new value first, as `set-cash` shows.  `with-accessors` gives the accessors short local names, and `with-slots` gives direct access to the slots, so that `incf` on `cash` inside it changes the slot itself.

The `:around` method is a preview of Exercise 2.5.13.  It adds behaviour to the `calling` reader, upper-casing whatever the slot holds, without touching the slot or any code that calls `calling`.  That's what readers and accessors buy you: a stable interface whose behaviour can grow.  Code that used `slot-value` would have skipped the method, and still seen the lower-case word.

The last form fails, because `name` was defined with `:reader` only, so there's no `(setf name)` function.  Choosing which slots get writers is choosing which parts of an object other code may change, which is about as close to "private" as CLOS gets, along with not exporting a name from your package.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-05-slots/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-07-inheritance/">Next &raquo;</a><li>
</ul>
