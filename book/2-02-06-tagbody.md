<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">TAGBODY</li>
</ol>

## Exercise 2.2.6

# TAGBODY


`tagbody` is the oldest control structure in Lisp, and the lowest.  Its body is a sequence of two kinds of thing: *tags*, which are symbols or integers standing on their own, and *statements*, which are lists, evaluated one after another for their effects.  A tag marks a place in the sequence, so that a `go` can jump to it, which is the next exercise.  Without a `go`, `tagbody` just runs its statements in order, like `progn`, except for one thing: it always returns `NIL`, because a statement in a `tagbody` is there only for what it does.

Here's a `tagbody` with tags of both kinds, and no jumps yet.

### In the REPL

```lisp
(tagbody
 start
   (format t "~&Mike wakes up.~%")
 10
   (format t "~&Line 10.~%")
 20
   (format t "~&Line 20.~%")
 end)

(let ((log '()))
  (tagbody
     (push 'first log)
   middle
     (push 'second log)
     (push 'third log))
  (reverse log))

(tagbody 42)

(tagbody
   (+ 1 2))
```

### What You Should See

```lisp
* (tagbody
   start
     (format t "~&Mike wakes up.~%")
   10
     (format t "~&Line 10.~%")
   20
     (format t "~&Line 20.~%")
   end)
Mike wakes up.
Line 10.
Line 20.
NIL

* (let ((log '()))
    (tagbody
       (push 'first log)
     middle
       (push 'second log)
       (push 'third log))
    (reverse log))
(FIRST SECOND THIRD)

* (tagbody 42)
NIL

* (tagbody
     (+ 1 2))
NIL
```

The tags `start`, `10`, `20` and `end` do nothing when the statements run past them; they only mark the places.  The integers are tags, not numbers to evaluate, which is why the old numbered lines of BASIC and FORTRAN map onto `tagbody` so directly, and the integer tags are the ones you'll use later in this chapter for Mike's BASIC.

The second example shows the usual way to get a result out of a `tagbody`: wrap it in something that keeps the state, here a `let`, and return that state after the `tagbody` is done.  The last two examples show that a lone `42` is a tag, not a statement, so it does nothing, and that `(+ 1 2)` is evaluated, but its value is thrown away.

Any element of the body that's a symbol or an integer is a tag, and anything that's a list is a statement, so a stray atom in a `tagbody`, a string or a variable you meant to return, is either a tag or an error, never a value.  You'll rarely write `tagbody` directly, but every loop in Common Lisp is built on it, and knowing what it does is what lets you read their expansions.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-05-order/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-07-go/">Next &raquo;</a><li>
</ul>
