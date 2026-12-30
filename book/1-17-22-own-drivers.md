<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-17-00-iterate/">Revisiting Loops with Iterate</a></li>
  <li class="active">Writing Your Own Drivers</li>
</ol>

## Exercise 1.17.22

# Writing Your Own Drivers

A driver is a clause too, so you write one the same way, with `defmacro-driver`.  The difference is that a driver has to work two ways: as a `for` clause, which steps on every iteration, and as a `generate` clause, which steps only when you call `next`, as in Exercise 1.17.7.  `defmacro-driver` tells your macro which one it's being used as.  For the common case of a driver over something you can index by position, Iterate does all the work for you with `defclause-sequence`.

### In the REPL

```lisp
(defmacro-driver (for var in-pairs-of list)
  (let ((tail (gensym "TAIL"))
        (kwd (if generate 'generate 'for)))
    `(progn
       (with ,tail = ,list)
       (,kwd ,var next (if (null ,tail)
                           (terminate)
                           (prog1 (list (first ,tail) (second ,tail))
                             (setf ,tail (cddr ,tail))))))))

(iter (for (name role) in-pairs-of '(oscar hero star empress rufo squire))
      (collect (cons name role)))

(iter (for name in '(muri letva rufo))
      (generate pair in-pairs-of '(oscar hero star empress))
      (collect (cons name (next pair))))

(defclause-sequence in-symbol-name index-of-symbol-name
  :access-fn (lambda (symbol i) (char (symbol-name symbol) i))
  :size-fn (lambda (symbol) (length (symbol-name symbol)))
  :sequence-type 'symbol
  :element-type 'character)

(iter (for c in-symbol-name 'nevia)
      (collect c))

(iter (for i index-of-symbol-name 'nevia)
      (collect i))
```

### What You Should See

```lisp
* (defmacro-driver (for var in-pairs-of list)
    (let ((tail (gensym "TAIL"))
          (kwd (if generate 'generate 'for)))
      `(progn
         (with ,tail = ,list)
         (,kwd ,var next (if (null ,tail)
                             (terminate)
                             (prog1 (list (first ,tail) (second ,tail))
                               (setf ,tail (cddr ,tail))))))))
(FOR VAR IN-PAIRS-OF LIST)

* (iter (for (name role) in-pairs-of '(oscar hero star empress rufo squire))
        (collect (cons name role)))
((OSCAR . HERO) (STAR . EMPRESS) (RUFO . SQUIRE))

* (iter (for name in '(muri letva rufo))
        (generate pair in-pairs-of '(oscar hero star empress))
        (collect (cons name (next pair))))
((MURI OSCAR HERO) (LETVA STAR EMPRESS))

* (defclause-sequence in-symbol-name index-of-symbol-name
    :access-fn (lambda (symbol i) (char (symbol-name symbol) i))
    :size-fn (lambda (symbol) (length (symbol-name symbol)))
    :sequence-type 'symbol
    :element-type 'character)
(FOR ITERATE::VAR INDEX-OF-SYMBOL-NAME ITERATE::SEQ &OPTIONAL :FROM
 ITERATE::FROM :UPFROM ITERATE::UPFROM :DOWNFROM ITERATE::DOWNFROM :TO
 ITERATE::TO :DOWNTO ITERATE::DOWNTO :ABOVE ITERATE::ABOVE :BELOW
 ITERATE::BELOW :BY (ITERATE::BY 1) :WITH-INDEX ITERATE::WITH-INDEX)

* (iter (for c in-symbol-name 'nevia)
        (collect c))
(#\N #\E #\V #\I #\A)

* (iter (for i index-of-symbol-name 'nevia)
        (collect i))
(0 1 2 3 4)
```

`in-pairs-of` steps through a list two elements at a time, which is handy for a property list like the one in the second form.  Its expansion is built from clauses you already know.  `with` binds a hidden variable to the list; `gensym`, which you learned about in Exercise 1.11.18, gives it a name that can't clash with any of the user's.  Then `for ... next`, from Exercise 1.17.5, steps `var` to a list of the next two elements, and calls `terminate` when there are none left.  Both clauses are wrapped in a `progn`, which Iterate's manual counts as top level, so the driver inside it is allowed there.

`defmacro-driver` binds a variable named `generate` while your macro runs: it's true when the user wrote `generate` instead of `for`.  So the driver uses `kwd` to pass the same choice on to the `for ... next` inside it, and it works both ways, as the third form shows.  There, each of the three names in the first list gets the next pair only when it asks for one, and since there are only two pairs, the third call to `next` ends the iteration and Rufo is left out, just as he was in Exercise 1.17.7.  The second form also shows that you get destructuring for free, because `for ... next` does it: `(name role)` takes each pair apart.  A driver that ignored `generate` would still work with `for`, but not as a generator.

`defclause-sequence` defines two drivers at once, one for the elements and one for their positions, like `in-string` and `index-of-string` in Exercise 1.17.4.  The long value it returns describes the second driver it defined, with every keyword that driver accepts; you can ignore it.  You give it a function that gets the element at a position, `:access-fn`, and a function that returns the size, `:size-fn`; Iterate writes the rest, including support for `generate`.  A symbol isn't a sequence, but its name is a string, so here the two functions reach through `symbol-name` to step through the characters of a symbol.  `:sequence-type` and `:element-type` are evaluated, which is why they're quoted, and they're only used if you ask Iterate to declare its variables, as in Exercise 1.17.20.

<ul class="pager">
  <li class="previous"><a href="/book/1-17-21-own-clauses/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-17-23-iterate-style/">Next &raquo;</a><li>
</ul>
