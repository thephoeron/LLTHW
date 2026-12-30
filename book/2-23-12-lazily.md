<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-23-00-reflective/">Reflective Programming</a></li>
  <li class="active">An Infinite Tower, Lazily</li>
</ol>

## Exercise 2.23.12

# An Infinite Tower, Lazily


An infinite tower can't be built, but it doesn't have to be.  At any moment, a program has reached only finitely many levels: the levels it's running at, and the ones its reflective procedures have climbed to.  Every level above those is still in its initial state, running nothing but its own interpreter, waiting, and every one of them is the same.  So a level only has to exist from the moment something reaches it, and when it's made, it can be made in the state it would have been in all along.

That's what `tower-level` has done since Exercise 2.23.5: asked for level *n*, it makes every missing level up to *n*, each with the primitives and nothing else, and remembers them.  The tower is infinite in the sense that matters, that no program can find its top, and finite in the sense that matters to the computer.  The 3-Lisp implementation relied on the same observation; Smith and Jim des Rivières described a *level-shifting processor* that ran only the levels in use, and Brown, Blond and Black, later reflective Lisps, made the lazy tower explicit in their definitions.

### In the REPL

```lisp
(load "tower.lisp")

(defun climbing (n)
  "Return an expression of the little Lisp that climbs N levels with reflective procedures, then
reports the level it reached."
  (if (zerop n)
      '(current-level)
      `((reflective (operands env k) ,(climbing (1- n))))))

(climbing 2)

(reset-tower)

(fill-pointer *levels*)

(run '(+ 1 2))

(fill-pointer *levels*)

(run (climbing 2))

(fill-pointer *levels*)

(run (climbing 5))

(fill-pointer *levels*)

(run '(current-level) 100)

(fill-pointer *levels*)
```

### What You Should See

```lisp
* (load "tower.lisp")
T

* (defun climbing (n)
    "Return an expression of the little Lisp that climbs N levels with reflective procedures, then
reports the level it reached."
    (if (zerop n)
        '(current-level)
        `((reflective (operands env k) ,(climbing (1- n))))))
CLIMBING

* (climbing 2)
((REFLECTIVE (OPERANDS ENV K) ((REFLECTIVE (OPERANDS ENV K) (CURRENT-LEVEL)))))

* (reset-tower)
#()

* (fill-pointer *levels*)
0

* (run '(+ 1 2))
3

* (fill-pointer *levels*)
1

* (run (climbing 2))
;; level 2: 2
2

* (fill-pointer *levels*)
3

* (run (climbing 5))
;; level 5: 5
5

* (fill-pointer *levels*)
6

* (run '(current-level) 100)
100

* (fill-pointer *levels*)
101
```

Running an ordinary program made only level 0.  Climbing two levels made levels 1 and 2, and climbing five made three more, each the moment the program reached it.  Asking for level 100 made all the levels up to it, which is the eager way, and shows what laziness saves: a program that never reflects never pays for any level above its own.

Each level reported its value through its own continuation, and only the top one reached reported anything, since each reflective body here returned instead of calling its continuation, so the levels below were abandoned on the way up.  A real reflective program climbs, does its work, and comes back down through the continuations it was given, and the levels it passed through stay made, with any state it left in their globals, for the next time.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-11-tower/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-13-language/">Next &raquo;</a><li>
</ul>
