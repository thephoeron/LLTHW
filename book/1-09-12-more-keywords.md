<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">More Keywords: Names and Other Keys</li>
</ol>

## Exercise 1.9.12

# More Keywords: Names and Other Keys

A keyword parameter's keyword is normally its variable's name as a keyword, but you can choose a different one by writing `((:keyword variable) default)`.  And a function can accept keywords it doesn't know about, in two ways: by putting `&allow-other-keys` at the end of its keyword parameters, or, for a single call, when the caller passes `:allow-other-keys t` along with the other arguments.

### In the REPL

```lisp
(defun seat (&key ((:at position) :north))
  position)

(seat :at :south)

(seat)

(defun seat-loosely (&key (at :north) &allow-other-keys)
  at)

(seat-loosely :at :east :partner "Barbara")

(seat :at :west :partner "Barbara" :allow-other-keys t)

(seat :at :west :partner "Barbara")
```

### What You Should See

```lisp
* (defun seat (&key ((:at position) :north))
    position)
SEAT

* (seat :at :south)
:SOUTH

* (seat)
:NORTH

* (defun seat-loosely (&key (at :north) &allow-other-keys)
    at)
SEAT-LOOSELY

* (seat-loosely :at :east :partner "Barbara")
:EAST

* (seat :at :west :partner "Barbara" :allow-other-keys t)
:WEST

* (seat :at :west :partner "Barbara")
;; Error (PROGRAM-ERROR): Unknown &KEY argument: :PARTNER
```

`seat` takes a keyword argument called `:at`, but inside the function, its value is in the variable `position`---a clearer name for the body, while `:at` reads better where the function is called.

`seat-loosely` ends its keyword parameters with `&allow-other-keys`, so it accepts `:partner` and simply ignores it.  A caller can give `seat` the same permission for a single call by passing `:allow-other-keys t`.  Without either one, `:partner` is an unknown keyword, and the call fails just as `:suit` did in the last exercise.  Allowing other keys is useful when a function passes its keyword arguments on to another function that understands more of them, a pattern you'll see again in Exercise 1.9.14.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-11-keyword-parameters/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-13-aux-variables/">Next &raquo;</a><li>
</ul>
