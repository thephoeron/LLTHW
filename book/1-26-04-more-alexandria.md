<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Alexandria: Lists and Hash Tables</li>
</ol>

## Exercise 1.26.4

# Alexandria: Lists and Hash Tables

A large part of most programs consists of moving data from one structure to another, such as turning a property list into a hash table, or building a new list out of several old ones.  Alexandria has a function for nearly every combination, so you can replace a lot of loops that you would otherwise be writing by hand.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(defparameter *policy*
  (alexandria:plist-hash-table '(:name "Bidwell" :premium 40)))

(alexandria:hash-table-plist *policy*)

(alexandria:hash-table-keys *policy*)

(alexandria:ensure-gethash :claims *policy* 0)

(gethash :claims *policy*)

(alexandria:alist-plist '((:born . 1901) (:died . 1939)))

(alexandria:remove-from-plist '(:name "Baird" :secret "x" :age 40) :secret)

(alexandria:flatten '(1 (2 (3 nil) 4)))

(alexandria:iota 5 :start 1935)

(alexandria:map-product #'list '(:life :fire) '(1939 1940))

(alexandria:mappend #'cdr '((a 1 2) (b 3)))

(alexandria:hash-table-alist
 (alexandria:alist-hash-table '(("Pinero" . 1) ("PINERO" . 2))
                              :test 'equalp))
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (defparameter *policy*
    (alexandria:plist-hash-table '(:name "Bidwell" :premium 40)))
*POLICY*

* (alexandria:hash-table-plist *policy*)
(:PREMIUM 40 :NAME "Bidwell")

* (alexandria:hash-table-keys *policy*)
(:PREMIUM :NAME)

* (alexandria:ensure-gethash :claims *policy* 0)
0
NIL

* (gethash :claims *policy*)
0
T

* (alexandria:alist-plist '((:born . 1901) (:died . 1939)))
(:BORN 1901 :DIED 1939)

* (alexandria:remove-from-plist '(:name "Baird" :secret "x" :age 40) :secret)
(:NAME "Baird" :AGE 40)

* (alexandria:flatten '(1 (2 (3 nil) 4)))
(1 2 3 4)

* (alexandria:iota 5 :start 1935)
(1935 1936 1937 1938 1939)

* (alexandria:map-product #'list '(:life :fire) '(1939 1940))
((:LIFE 1939) (:LIFE 1940) (:FIRE 1939) (:FIRE 1940))

* (alexandria:mappend #'cdr '((a 1 2) (b 3)))
(1 2 3)

* (alexandria:hash-table-alist
   (alexandria:alist-hash-table '(("Pinero" . 1) ("PINERO" . 2))
                                :test 'equalp))
(("Pinero" . 1))
```

The conversion functions are named after the structure you start with, followed by the structure you get back, so `plist-hash-table` makes a hash table from a property list, and `hash-table-plist` makes a property list from a hash table.  Once you have seen a few of them, you can usually guess the name of the one you need.

With `ensure-gethash`, you can look up a key in a hash table, and have a default value stored under that key if it wasn't there already.  This is different from passing a default to `gethash`, as you did in Chapter 1.14, which returns the default but leaves the hash table as it was.

`map-product` calls a function with every possible combination of elements from the lists you give it.  `mappend` returns the same result as `mapcan`, but copies the lists as it joins them together, which makes it safe to use on quoted constants.

Two of these examples lose information along the way.  An empty list and `NIL` are the same object in Common Lisp, so when you `flatten` a list, any `NIL` inside it disappears.  In the last example, the two names are the same key under `equalp`, which ignores case, and the new hash table only has room for one of them---you don't get a warning about the other.  This can happen whenever the structure you are converting to is stricter than the one you started with.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-03-alexandria/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-05-alexandria-macros/">Next &raquo;</a><li>
</ul>
