<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Three Structures</li>
</ol>

## Exercise 2.3.1

# Three Structures


In March 1968, the *Communications of the ACM* printed a short letter from Edsger Dijkstra under the title "Go To Statement Considered Harmful."  His argument was about reading programs, not running them.  To understand what's true at some point in a program, you need to know how you got there, and a label that any line can jump to could have been reached from anywhere.  The more jumps, the more histories you have to keep in your head.

Two years earlier, in the same journal (volume 9, number 5), Corrado Böhm and Giuseppe Jacopini had proved that the jumps weren't needed.  Any program drawn as a flowchart can be rebuilt from three structures: a *sequence* of steps, one after another; a *selection* of one of two steps, depending on a test; and an *iteration*, which repeats a step while a test holds.  Each of the three has one way in and one way out, so they fit inside each other like boxes, and a whole program is one box.

Here is the same small computation twice: the sum of the odd numbers below 10, once with `tagbody` and `go` from the last chapter, and once with the three structures.

### In the REPL

```lisp
(let ((n 0) (sum 0))
  (tagbody
   top
     (when (>= n 10) (go done))
     (when (evenp n) (go next))
     (incf sum n)
   next
     (incf n)
     (go top)
   done)
  sum)

(let ((sum 0))
  (dotimes (n 10)
    (if (oddp n)
        (incf sum n)))
  sum)
```

### What You Should See

```lisp
* (let ((n 0) (sum 0))
    (tagbody
     top
       (when (>= n 10) (go done))
       (when (evenp n) (go next))
       (incf sum n)
     next
       (incf n)
       (go top)
     done)
    sum)
25

* (let ((sum 0))
    (dotimes (n 10)
      (if (oddp n)
          (incf sum n)))
    sum)
25
```

Both give 25.  In the first, there are three tags and four jumps, and to know what's true at `next`, you have to look at both of the places that lead there.  In the second, there's a sequence, a `let` with two steps in its body; an iteration, `dotimes`; and a selection, `if`, inside the iteration.  To know what's true inside the `if`, you only have to read outwards: `n` is one of the numbers below 10, and it's odd.

That's the whole idea of *structured programming*: control flow built only from structures you can read from the outside in.  It isn't a ban on jumps for its own sake.  It's a way of keeping the number of things you have to remember about a piece of code small, so that you can understand each piece on its own, and trust the pieces you've already understood.  The rest of this chapter looks at the structures Common Lisp gives you, and at the few jumps the structured frame keeps, each with a name and a direction.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-00-structured/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-02-sequence/">Next &raquo;</a><li>
</ul>
