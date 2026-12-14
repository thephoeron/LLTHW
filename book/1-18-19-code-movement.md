<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-18-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Problems with Code Movement</li>
</ol>

## Exercise 1.18.19

# Problems with Code Movement

Iterate lets you write clauses anywhere in its body, but some of them don't stay where you wrote them.  You've seen it already: `initially` runs before the iteration begins, wherever you write it, and `finally` after it ends.  The same is true of the variables of `with` and of every `into`, which Iterate binds around the whole `iter`, and of the initial values of `reducing` and `accumulate`, which it evaluates once, before the first iteration.  Most of the time, that's exactly what you want.  But code that's moved out of its place no longer sees what was around it, and Iterate's manual has a chapter on the trouble that can cause.

### In the REPL

```lisp
(iter (for i from 1 to 3)
      (let ((x 3))
        (initially (setq x 4))))

(iter (for i from 1 to 3)
      (let ((x 3))
        (collect i into x)))

(iter (with x = 3)
      (for n in '(1 2 3))
      (setq x 1)
      (reducing n by #'+ initial-value x))
```

### What You Should See

```lisp
* (iter (for i from 1 to 3)
        (let ((x 3))
          (initially (setq x 4))))
;; Error (SIMPLE-ERROR): Iterate, in (INITIALLY (SETQ X 4)): The variable X is bound in a context internal to the Iterate form. This part of the clause will be moved outside the body of the loop, so it must not contain anything that depends on the body.

* (iter (for i from 1 to 3)
        (let ((x 3))
          (collect i into x)))
;; Error (SIMPLE-ERROR): Iterate, in (COLLECT I INTO X): The variable X, which Iterate would like to bind, already has a binding in a context internal to the iterate form. Give the variable another name.

* (iter (with x = 3)
        (for n in '(1 2 3))
        (setq x 1)
        (reducing n by #'+ initial-value x))
9
```

In the first form, the `initially` sits inside a `let` that binds `x`, so it looks as if it sets that `x` to 4.  But `initially` moves its code out of the loop body, to before the iteration starts---and out of the `let`, too, where `x` means something else entirely.  Iterate notices that the code it's moving uses a variable bound inside the body, and signals an error rather than quietly setting the wrong `x`.

The second form has the same problem the other way around.  `collect ... into x` makes Iterate bind `x` around the whole `iter`, but the `let` inside the body binds its own `x`, which would hide the one `collect` is using.  Iterate catches that too.  The cure for both is the same: don't give a variable inside the body the same name as one that a clause binds or uses outside it.

The third form is the one Iterate *can't* catch.  `reducing` evaluates its `initial-value`, `x`, once, before the first iteration, when `x` is still 3.  The `setq` in the body changes `x` to 1 on every iteration, but by then it's too late; the reduction started from 3, and the result is 3 + 1 + 2 + 3, which is 9.  If you read the code from top to bottom, you might expect it to start from 1 and give 7.  Iterate doesn't follow how values flow through your code, so it can only check where a variable is *bound*, not where it's changed.

The manual lists every clause whose code is moved.  Besides the ones in this exercise, they're `after-each`, `else`, `finally` and `finally-protected`; the variables of `next`; the `initially` and `then` forms of `for ... initially ... then ...` and `for ... previous`; and the `on-failure` value of `finding ... such-that`.  When one of those clauses refers to a variable, ask yourself where the code will actually run.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-18-named-blocks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-18-20-types-declarations/">Next &raquo;</a><li>
</ul>
