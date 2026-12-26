<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">ASSERT</li>
</ol>

## Exercise 1.19.3

# ASSERT

Every function makes assumptions about the values it's given.  When one of them is wrong, the worst thing the function can do is carry on, because the trouble will turn up later, somewhere else, and you'll have to work your way back to where it started.  `assert` puts an assumption into your code.  It takes a form that ought to be true, and signals an error if it isn't.

### In the REPL

```lisp
(defun share-water (litres people)
  (/ litres people))

(share-water 6 3)

(share-water 6 -2)

(defun share-water (litres people)
  (assert (plusp people))
  (/ litres people))

(share-water 6 3)

(share-water 6 -2)

(defun share-water (litres people)
  (assert (and (integerp people) (plusp people)) ()
          "Can't share water among ~S people; expected a positive integer."
          people)
  (/ litres people))

(share-water 6 -2)

(share-water 6 5/2)
```

### What You Should See

```lisp
* (defun share-water (litres people)
    (/ litres people))
SHARE-WATER

* (share-water 6 3)
2

* (share-water 6 -2)
-3

* (defun share-water (litres people)
    (assert (plusp people))
    (/ litres people))
WARNING: redefining READER635::SHARE-WATER in DEFUN
SHARE-WATER

* (share-water 6 3)
2

* (share-water 6 -2)
;; Error (SIMPLE-ERROR): The assertion (PLUSP PEOPLE) failed with PEOPLE = -2.

* (defun share-water (litres people)
    (assert (and (integerp people) (plusp people)) ()
            "Can't share water among ~S people; expected a positive integer."
            people)
    (/ litres people))
WARNING: redefining READER635::SHARE-WATER in DEFUN
SHARE-WATER

* (share-water 6 -2)
;; Error (SIMPLE-ERROR): Can't share water among -2 people; expected a positive integer.

* (share-water 6 5/2)
;; Error (SIMPLE-ERROR): Can't share water among 5/2 people; expected a positive integer.
```

The first version of `share-water` is happy to share 6 litres among -2 people, and gives each of them -3 litres.  Nothing complains.  If that number went on into a larger plan for the week, you'd have no idea where it came from.

The second version stops as soon as the assumption fails, in the function where it was made.  SBCL's message shows you the form that wasn't true, and the values it was working with; another Lisp may word it differently.

The third version writes its own message.  After the test comes a list of *places*, which is empty here, and which you'll fill in in the next exercise.  Then come a control string and its arguments.  A good message says what was wrong and what was expected, because the person who reads it may never have seen your code.  Printing the value with `~S` rather than `~A` helps, too: if someone passes the string `"3"`, they'll see the quotation marks.

When the test is true, `assert` returns `NIL`, and nothing else happens.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-02-signalling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-04-assert-places/">Next &raquo;</a><li>
</ul>
