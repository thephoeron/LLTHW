<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-hash-tables/">Hash Tables</a></li>
  <li class="active">Extra Credit: How Hash Tables Work: Writing Your Own</li>
</ol>

## Extra Credit Exercise 1.14.14

# How Hash Tables Work: Writing Your Own

A hash table can seem like magic: how can it know where a key is without looking for it?  The best way to find out is to build one, and you already have everything you need.

Start with a vector, from Chapter 1.7, since a vector can reach any of its elements in one step.  Each element is a *bucket*, and each bucket holds a short alist, from Chapter 1.5.  All that's missing is a way to turn a key into the index of a bucket.  That's the job of a *hash function*, and Common Lisp gives you one: `sxhash` takes any object and returns a whole number, its *hash code*, and guarantees that two objects that are `equal` get the same one.

### In the REPL

```lisp
(defun make-buckets (size)
  (make-array size :initial-element '()))

(defun bucket-index (key buckets)
  (mod (sxhash key) (length buckets)))

(defun find-pair (key buckets)
  (assoc key (aref buckets (bucket-index key buckets)) :test #'equal))

(defun get-value (key buckets)
  (let ((pair (find-pair key buckets)))
    (if pair
        (values (cdr pair) t)
        (values nil nil))))

(defun put-value (key value buckets)
  (let ((pair (find-pair key buckets)))
    (if pair
        (setf (cdr pair) value)
        (push (cons key value) (aref buckets (bucket-index key buckets))))
    value))

(defparameter *planets* (make-buckets 4))

(put-value "Venus" 2 *planets*)

(put-value "Earth" 3 *planets*)

(put-value "Mars" 4 *planets*)

(put-value "Jupiter" 5 *planets*)

(put-value "Saturn" 6 *planets*)

*planets*

(get-value "Mars" *planets*)

(get-value "Pluto" *planets*)

(put-value "Mars" :red *planets*)

(get-value "Mars" *planets*)

(= (sxhash "Mars") (sxhash (copy-seq "Mars")))
```

### What You Should See

```lisp
* (defun make-buckets (size)
    (make-array size :initial-element '()))
MAKE-BUCKETS

* (defun bucket-index (key buckets)
    (mod (sxhash key) (length buckets)))
BUCKET-INDEX

* (defun find-pair (key buckets)
    (assoc key (aref buckets (bucket-index key buckets)) :test #'equal))
FIND-PAIR

* (defun get-value (key buckets)
    (let ((pair (find-pair key buckets)))
      (if pair
          (values (cdr pair) t)
          (values nil nil))))
GET-VALUE

* (defun put-value (key value buckets)
    (let ((pair (find-pair key buckets)))
      (if pair
          (setf (cdr pair) value)
          (push (cons key value) (aref buckets (bucket-index key buckets))))
      value))
PUT-VALUE

* (defparameter *planets* (make-buckets 4))
*PLANETS*

* (put-value "Venus" 2 *planets*)
2

* (put-value "Earth" 3 *planets*)
3

* (put-value "Mars" 4 *planets*)
4

* (put-value "Jupiter" 5 *planets*)
5

* (put-value "Saturn" 6 *planets*)
6

* *planets*
#((("Mars" . 4)) NIL (("Saturn" . 6) ("Jupiter" . 5) ("Venus" . 2))
  (("Earth" . 3)))

* (get-value "Mars" *planets*)
4
T

* (get-value "Pluto" *planets*)
NIL
NIL

* (put-value "Mars" :red *planets*)
:RED

* (get-value "Mars" *planets*)
:RED
T

* (= (sxhash "Mars") (sxhash (copy-seq "Mars")))
T
```

`bucket-index` is the whole trick.  It takes the key's hash code, and uses `mod` to bring it down to a number from 0 to 3, so that it's always the index of one of the four buckets.  Storing `"Mars"` puts it in some bucket.  Looking for `"Mars"` later does the same arithmetic on the same characters, gets the same number, and goes straight to the same bucket.  Only that one short alist has to be searched.

Hash codes differ from one implementation to another, so your planets may land in different buckets.  But with five planets and four buckets, at least two of them must share, wherever you run this.  That's called a *collision*.  It's normal, and it's why each bucket holds an alist rather than a single value: `assoc` sorts out which entry is which.

`get-value` uses `values` to return two values, just as `gethash` does.  And now you can see why changing a key is so dangerous.  If you modify a string after storing it, its hash code will almost certainly change, and a lookup may go to a bucket where the entry isn't.

Your table has one real weakness.  With four buckets and four thousand planets, each alist would be a thousand entries long, and you'd be back to searching lists.  A real hash table watches how full it is, and when it gets crowded, it makes a larger vector and moves every entry to its new bucket.  That's called *rehashing*.  Try adding it to yours: write a function that takes your buckets, makes twice as many, and stores every entry again.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-13-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-15-alexandria/">Next &raquo;</a><li>
</ul>
