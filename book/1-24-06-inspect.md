<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">INSPECT, Revisited</li>
</ol>

## Exercise 1.24.6

# INSPECT, Revisited

`describe` tells you about an object, and stops.  `inspect` lets you walk around inside it.  In Exercise 1.8.2, you looked into a list of strings.  Here's something with more rooms: a hash table with a list in it, and a condition.

The commands are SBCL's.  In another Lisp, you'll have different ones, or even a window that you can click on.  Look in its manual, or try `?` or `:help` at the prompt.

### In the REPL

```lisp
(defvar *luggage* (make-hash-table))

(setf (gethash :poddy *luggage*) '(:bags 2 :contents (diary slippers)))

(setf (gethash :clark *luggage*) '(:bags 1 :contents (:unknown)))

(inspect *luggage*)
```

At the `>` prompt, type `4`, and then `3`, to get to what Poddy packed.  Then type `(length sb-ext:*inspected*)`, then `u` to go up again, and `q` to leave.  After that, inspect a condition, and type `q` when you've seen enough:

```lisp
(defun sols-each (people)
  (/ 687 people))

(inspect (nth-value 1 (ignore-errors (sols-each 0))))
```

### What You Should See

```lisp
* (defvar *luggage* (make-hash-table))
*LUGGAGE*

* (setf (gethash :poddy *luggage*) '(:bags 2 :contents (diary slippers)))
(:BAGS 2 :CONTENTS (DIARY SLIPPERS))

* (setf (gethash :clark *luggage*) '(:bags 1 :contents (:unknown)))
(:BAGS 1 :CONTENTS (:UNKNOWN))

* (inspect *luggage*)

The object is a STRUCTURE-OBJECT of type HASH-TABLE.
0. GETHASH-IMPL: #<FUNCTION SB-IMPL::GETHASH/EQL-HASH/FLAT>
1. PUTHASH-IMPL: #<FUNCTION SB-IMPL::PUTHASH/EQL-HASH/FLAT>
2. REMHASH-IMPL: #<FUNCTION SB-IMPL::REMHASH/EQL-HASH/FLAT>
3. %HASH-FUN-STATE: -1
4. PAIRS: #(2 0 :PODDY (:BAGS 2 :CONTENTS (DIARY SLIPPERS)) :CLARK
            (:BAGS 1 :CONTENTS (:UNKNOWN)) 0 0 0 0 0 0 0 0 0 0 0 0 0)
5. CACHE: -7
6. INDEX-VECTOR: #(0 0)
7. NEXT-VECTOR: #()
8. HASH-VECTOR: NIL
9. FLAGS: 16
10. %LOCK: NIL
11. TEST-FUN: #<FUNCTION EQL>
12. HASH-FUN: #<FUNCTION SB-IMPL::HASH/FLAT>
13. %COUNT: 2
14. NEXT-FREE-KV: 0
> 4

The object is a (VECTOR T) of length 19.
0. 2
1. 0
2. :PODDY
3. (:BAGS 2 :CONTENTS (DIARY SLIPPERS))
4. :CLARK
5. (:BAGS 1 :CONTENTS (:UNKNOWN))
6. 0
7. 0
8. 0
9. 0
> 3

The object is a proper list of length 4.
0. 0: :BAGS
1. 1: 2
2. 2: :CONTENTS
3. 3: (DIARY SLIPPERS)
> (length sb-ext:*inspected*)

4
> u

The object is a (VECTOR T) of length 19.
0. 2
1. 0
2. :PODDY
3. (:BAGS 2 :CONTENTS (DIARY SLIPPERS))
4. :CLARK
5. (:BAGS 1 :CONTENTS (:UNKNOWN))
6. 0
7. 0
8. 0
9. 0
> q

* (defun sols-each (people)
    (/ 687 people))
SOLS-EACH

* (inspect (nth-value 1 (ignore-errors (sols-each 0))))

The object is a CONDITION of type DIVISION-BY-ZERO.
0. OPERATION: /
1. OPERANDS: (687 0)
> q
```

The first thing that you see is how a hash table is built.  You asked for an object with two entries in it, and got fifteen slots that you've never heard of.  `inspect` doesn't care what's meant to be private.  Look for something that you know, such as `:PODDY`, and go that way.

Two steps later, you're holding the list.  At the `>` prompt, anything that isn't one of the inspector's own commands is evaluated, and `sb-ext:*inspected*` is the object that you're looking at.  So you don't only have to look.  You can count it, search it, or save it in a variable for later.

A condition is an object like any other.  In Exercise 1.19.7, you asked conditions what had happened, with a different function for each kind.  In the inspector, you can see everything that it knows, even if you've no idea which functions to ask it with.

You'll rarely know the way before you start.  Go in, look around, and go back up when you've taken a wrong turning.  You can't break anything by looking.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-05-describe/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-07-functions/">Next &raquo;</a><li>
</ul>
