<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-02-00-imperative/">Imperative Programming</a></li>
  <li class="active">Destructive Operations</li>
</ol>

## Exercise 2.2.4

# Destructive Operations


Most of the list functions you used in Part One build new lists and leave their arguments alone.  Each of them has a *destructive* counterpart, which is allowed to reuse the conses of its arguments to build its result: `nconc` for `append`, `nreverse` for `reverse`, `delete` for `remove`, and `sort`, which has no non-destructive version at all.  They're faster and they make less garbage, because they don't allocate new conses, and that's the whole reason to use them.

They come with two rules.  First, always use the value they return, because the list you passed in may no longer be the list you want.  Second, only use them on lists you own: lists your own code made, which nobody else holds, as you saw with shared structure in Exercise 1.4.18 and again in Exercise 2.1.4.

### In the REPL

```lisp
(let ((a (list 1 2)) (b (list 3 4)))
  (list (nconc a b) a))

(let ((list (list 1 2 3 4)))
  (let ((reversed (nreverse list)))
    (list reversed list)))

(let ((list (list 1 2 3 4)))
  (setf list (nreverse list))
  list)

(defun numbers-below (n)
  "Return a fresh list of the numbers from 0 below N."
  (let ((result '()))
    (dotimes (i n)
      (push i result))
    (nreverse result)))

(numbers-below 5)

(let ((list (list 5 3 8 1 4)))
  (sort list #'<)
  list)

(let ((list (list 5 3 8 1 4)))
  (setf list (sort list #'<))
  list)
```

### What You Should See

```lisp
* (let ((a (list 1 2)) (b (list 3 4)))
    (list (nconc a b) a))
((1 2 3 4) (1 2 3 4))

* (let ((list (list 1 2 3 4)))
    (let ((reversed (nreverse list)))
      (list reversed list)))
((4 3 2 1) (1))

* (let ((list (list 1 2 3 4)))
    (setf list (nreverse list))
    list)
(4 3 2 1)

* (defun numbers-below (n)
    "Return a fresh list of the numbers from 0 below N."
    (let ((result '()))
      (dotimes (i n)
        (push i result))
      (nreverse result)))
NUMBERS-BELOW

* (numbers-below 5)
(0 1 2 3 4)

* (let ((list (list 5 3 8 1 4)))
    (sort list #'<)
    list)
(3 4 5 8)

* (let ((list (list 5 3 8 1 4)))
    (setf list (sort list #'<))
    list)
(1 3 4 5 8)
```

`nconc` joins `b` onto the end of `a` by changing the last `cdr` of `a`, so `a` itself now holds all four numbers.  `nreverse` turns the list round by changing every `cdr`, and the variable `list` still points to the cons that held 1, which is now the last cons, so it holds only `(1)`.  That's why the next example assigns the result back to the variable, and why it comes out right.

`numbers-below` is the classic safe use.  It builds its list backwards with `push`, which is the cheap direction, and then reverses it once with `nreverse`.  The list is brand new, and nobody else has ever seen it, so destroying it costs nothing, and the function as a whole is still one that you can call without worrying.  This is the pattern behind most destructive code in Lisp: build something private, finish it destructively, and hand back the result.

The last two examples show the first rule with `sort`.  On SBCL, the variable that held the list is left pointing into the middle of the sorted conses, so it seems to have lost its 1.  What's left there is up to the implementation, so the only safe thing to do with a sorted list is to use the value `sort` returns.  The same holds for `delete`, `nconc` with an empty first argument, and every other destructive function.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-03-swapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-05-order/">Next &raquo;</a><li>
</ul>
