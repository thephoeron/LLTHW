<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Swapping and Shifting</li>
</ol>

## Exercise 2.2.3

# Swapping and Shifting


You met `rotatef` and `shiftf` in Exercise 1.8.17, as ways to assign in parallel.  In the imperative frame, they're how you move values between places.  `rotatef` takes several places and rotates their values one step to the left, so with two places, it swaps them, without the temporary variable you'd need in most languages.  `shiftf` shifts each value one place to the left, puts a new value in the last place, and returns the value that fell off the front, like a shift register.

Here they are on a few variables, and then on a queue of three orders at the counter of a lunch room, where `shiftf` serves the order at the front and moves the others up.

### In the REPL

```lisp
(let ((a 1) (b 2))
  (rotatef a b)
  (list a b))

(let ((a 1) (b 2) (c 3))
  (rotatef a b c)
  (list a b c))

(defparameter *queue* (vector 'soup 'bread 'tea))

(shiftf (aref *queue* 0) (aref *queue* 1) (aref *queue* 2) 'pie)

*queue*

(shiftf (aref *queue* 0) (aref *queue* 1) (aref *queue* 2) nil)

*queue*

(let ((list (list 1 2 3 4)))
  (rotatef (first list) (fourth list))
  list)
```

### What You Should See

```lisp
* (let ((a 1) (b 2))
    (rotatef a b)
    (list a b))
(2 1)

* (let ((a 1) (b 2) (c 3))
    (rotatef a b c)
    (list a b c))
(2 3 1)

* (defparameter *queue* (vector 'soup 'bread 'tea))
*QUEUE*

* (shiftf (aref *queue* 0) (aref *queue* 1) (aref *queue* 2) 'pie)
SOUP

* *queue*
#(BREAD TEA PIE)

* (shiftf (aref *queue* 0) (aref *queue* 1) (aref *queue* 2) nil)
BREAD

* *queue*
#(TEA PIE NIL)

* (let ((list (list 1 2 3 4)))
    (rotatef (first list) (fourth list))
    list)
(4 2 3 1)
```

`rotatef` with two places swaps them, and with three, it moves each value one place to the left, with the first value going round to the end.  `shiftf` does the same without going round: the first value comes out as the result, every value moves left, and the last argument, which is a value rather than a place, goes in at the end.  So the first call serves the soup and puts the pie in at the back, and the second serves the bread with nothing new to add, which leaves `NIL` in the last place.

Both macros work on any places, not just variables: the last example swaps the first and fourth elements of a list where they stand.  Like `incf`, they evaluate each place's parts once, and read every value before they write any, which is what makes a swap correct.  Written out by hand, a three-way rotation takes a temporary variable and four assignments in exactly the right order, and getting the order wrong loses a value.  `rotatef` says what you mean in one command.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-02-places/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-04-destructive/">Next &raquo;</a><li>
</ul>
