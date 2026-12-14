<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Combining Lambda-List Keywords</li>
</ol>

## Exercise 1.9.14

# Combining Lambda-List Keywords

A lambda list can use several of these keywords at once, but only in this order: required parameters, then `&optional`, then `&rest`, then `&key` with any `&allow-other-keys`, and finally `&aux`.  `&rest` and `&key` together are common and useful: the keyword arguments are matched to the keyword parameters as usual, and the rest parameter gets all of them as a list.  `&optional` and `&key` together are allowed too, but they're a trap.

### In the REPL

```lisp
(defun call (player &optional (round 1) &rest options &key level suit)
  (list player round options level suit))

(call "Duke" 2 :level 3 :suit :hearts)

(call "Duke" :level 3)

(defun trap (player &optional partner &key level)
  (list player partner level))

(trap "Hugh" "Barbara" :level 2)

(trap "Hugh" :level 2)

(defun backwards (&key level &optional partner)
  (list level partner))
```

### What You Should See

```lisp
* (defun call (player &optional (round 1) &rest options &key level suit)
    (list player round options level suit))
CALL

* (call "Duke" 2 :level 3 :suit :hearts)
("Duke" 2 (:LEVEL 3 :SUIT :HEARTS) 3 :HEARTS)

* (call "Duke" :level 3)
;; Error (PROGRAM-ERROR): odd number of &KEY arguments

* (defun trap (player &optional partner &key level)
    (list player partner level))
TRAP

* (trap "Hugh" "Barbara" :level 2)
("Hugh" "Barbara" 2)

* (trap "Hugh" :level 2)
;; Error (PROGRAM-ERROR): odd number of &KEY arguments

* (defun backwards (&key level &optional partner)
    (list level partner))
;; Error (PROGRAM-ERROR): misplaced &OPTIONAL in lambda list: (&KEY LEVEL &OPTIONAL PARTNER)
```

`call` binds `"Duke"` to `player` and 2 to `round`.  The remaining arguments then go both to `options`, as a single list, and to the keyword parameters `level` and `suit`.  With the whole list in hand, a function can pass its keyword arguments on to another function with `apply`.  But leave out the round, and the keyword `:level` becomes the value of the optional parameter `round`, which leaves the 3 on its own for the keyword parameters, and the call fails on an odd number of keyword arguments.

`trap` shows the same problem at its simplest.  With a partner, it works; without one, `:level` is taken for the partner, and the call fails.  Optional arguments are matched by position before any keywords are looked at, so a caller can never skip an optional argument to get to the keywords.  SBCL warns about this when you define `call` and `trap`, with a style warning that `&OPTIONAL` and `&KEY` were found in the same lambda list.  If you need both, make the optional parameter a keyword parameter instead.

The last form puts `&optional` after `&key`, which the Standard doesn't allow at all.  SBCL refuses to compile it, printing a compiler note before the error.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-13-aux-variables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-15-lambda-lists-everywhere/">Next &raquo;</a><li>
</ul>
