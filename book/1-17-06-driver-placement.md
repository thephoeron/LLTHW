<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Drivers Stay Where You Put Them</li>
</ol>

## Exercise 1.17.6

# Drivers Stay Where You Put Them

In a `loop`, the order of the clauses is part of the grammar.  The Standard's syntax for `loop` puts all of the *variable clauses*, like `for` and `with`, first, and all of the *main clauses*, which include `while`, `until`, `repeat` and the accumulations, after them.  Iterate has no such rule.  A driver steps its variable at the point where you wrote it, each time the iteration reaches it, so you can put a driver after a test, and the order you choose can change the result.

### In the REPL

```lisp
(iter (for name in '(oscar star :stop rufo))
      (until (eq name :stop))
      (for count from 1)
      (finally (return count)))

(iter (for count from 1)
      (for name in '(oscar star :stop rufo))
      (until (eq name :stop))
      (finally (return count)))

(iter (for i from 1 to 3)
      (for name in '(oscar star rufo jocko))
      (finally (return name)))

(iter (for name in '(oscar star rufo jocko))
      (for i from 1 to 3)
      (finally (return name)))
```

### What You Should See

```lisp
* (iter (for name in '(oscar star :stop rufo))
        (until (eq name :stop))
        (for count from 1)
        (finally (return count)))
2

* (iter (for count from 1)
        (for name in '(oscar star :stop rufo))
        (until (eq name :stop))
        (finally (return count)))
3

* (iter (for i from 1 to 3)
        (for name in '(oscar star rufo jocko))
        (finally (return name)))
RUFO

* (iter (for name in '(oscar star rufo jocko))
        (for i from 1 to 3)
        (finally (return name)))
JOCKO
```

The first two forms count the names before a `:stop` marker.  In the first one, the counter comes after the `until` test, so it only steps on iterations that get past the test.  When `name` reaches `:stop`, the iteration ends before `count` steps, and `count` is 2, the number of names before the marker.  In the second one, the counter comes first, so it has already stepped to 3 when the test ends the iteration.  Neither answer is wrong, but only one of them is the answer you wanted, and the place you put the driver decides which.

The last two forms show the same thing from the other side.  Each driver also tests whether it has run out, at the point where it steps.  In the third form, `i` steps first; when it passes 3, the iteration ends before `name` steps again, so `name` is still `RUFO`.  In the fourth, `name` steps to `JOCKO` first, and then `i` runs out.

You can't write the first form as a conforming `loop`, because it puts a `for` clause after an `until` clause.  Some implementations accept it anyway---SBCL does, and gives the same answer as Iterate---but the Standard doesn't promise that, so a portable program can't rely on it.  In Iterate, it's an ordinary way to write an iteration.

There's one place you can't put a driver: inside another form, such as a `when`, where it might be skipped on some iterations.  Drivers have to appear at the top level of the `iter`, and Iterate signals an error if you try.  Its manual also warns that a driver's variable has no defined value until its clause has run for the first time, so don't use the variable in a clause that comes before its driver.  When you want a variable that only steps some of the time, you want a *generator*, which is the subject of the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-05-generalized-drivers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-07-generators/">Next &raquo;</a><li>
</ul>
