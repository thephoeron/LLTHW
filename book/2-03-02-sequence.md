<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-03-00-structured/">Structured Programming</a></li>
  <li class="active">Sequence</li>
</ol>

## Exercise 2.3.2

# Sequence


The simplest structure is the sequence: steps that run one after another, in the order they're written.  In Common Lisp, a sequence is a *body*, and almost every operator that takes code has one: `progn`, `let`, `let*`, `defun`, `lambda`, `when`, `unless`, `dolist`, and the clauses of `cond`.  A body evaluates its forms in order and returns the values of the last one, so a sequence has one way in, at the first form, and one way out, with the last form's value.

That makes a body a single step from the outside, whatever it does inside.  You can wrap one in a function, move it, or test it on its own, and nothing outside it changes, because nothing outside can jump into the middle of it.

### In the REPL

```lisp
(defun check-fuel (fuel)
  "Report whether FUEL, in tonnes, is enough for a jump, and return T if it is."
  (format t "~&Fuel: ~D tonnes.~%" fuel)
  (let ((enough (>= fuel 40)))
    (format t "~&Fuel ~:[too low~;enough~].~%" enough)
    enough))

(check-fuel 55)

(check-fuel 12)

(let* ((fuel 55)
       (reserve (floor fuel 5))
       (usable (- fuel reserve)))
  (list fuel reserve usable))

(funcall (lambda ()
           (print 'one)
           (print 'two)
           'three))
```

### What You Should See

```lisp
* (defun check-fuel (fuel)
    "Report whether FUEL, in tonnes, is enough for a jump, and return T if it is."
    (format t "~&Fuel: ~D tonnes.~%" fuel)
    (let ((enough (>= fuel 40)))
      (format t "~&Fuel ~:[too low~;enough~].~%" enough)
      enough))
CHECK-FUEL

* (check-fuel 55)
Fuel: 55 tonnes.
Fuel enough.
T

* (check-fuel 12)
Fuel: 12 tonnes.
Fuel too low.
NIL

* (let* ((fuel 55)
         (reserve (floor fuel 5))
         (usable (- fuel reserve)))
    (list fuel reserve usable))
(55 11 44)

* (funcall (lambda ()
             (print 'one)
             (print 'two)
             'three))

ONE
TWO
THREE
```

`check-fuel` is a sequence of two steps, a `format` and a `let`, and the `let` is a sequence of two more.  Read from the outside, it's one step, "check the fuel", with one value, and that's how the next exercises use it.  Read from the inside, each step happens after the one before it, so by the time the second `format` runs, `enough` has its value.

The `let*` shows the other side of a sequence: each binding can use the ones before it, because they happen in order, as you saw in Exercise 2.2.5.  A sequence never needs a label, because there's only one place to go next, and that's the property the other two structures keep: whatever happens inside them, they come back to the next step of the sequence they're in.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-01-three-structures/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-03-selection/">Next &raquo;</a><li>
</ul>
