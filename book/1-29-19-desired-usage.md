<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Write Your Own DSL: Writing Out How You Would <em>Like</em> the DSL to Work</li>
</ol>

## Exercise 1.29.19

# Write Your Own DSL: Writing Out How You Would *Like* the DSL to Work

Now write the programs you want to be able to write in your language, as if it already existed.  It doesn't, so none of them will run yet---and that's the point.  You get to choose the syntax while nothing is holding you back, and every example you write is a promise the implementation will have to keep.

For the rota, the program to write is the card itself, as a definition that gives the rota a name:

```lisp
(defrota front
  (turns anne dorcas miriam)
  (skip saturday sunday)
  (swap thursday miriam))
```

What should that do?  The natural answer, in Lisp, is to define a function called `front` that takes a day and returns whoever is on duty, or `nil` if nobody is.  So the next thing to write down is what `front` should return for every day of the week, worked out by hand from the decisions you made in the last exercise.  Write them as a list of *checks*: each one a form to evaluate, paired with the answer it should give.  Save them in a file called `rota-checks.lisp`.

### In the File

```lisp
(defparameter *front-checks*
  '(((front 'monday) . anne)
    ((front 'tuesday) . dorcas)
    ((front 'wednesday) . miriam)
    ((front 'thursday) . miriam)
    ((front 'friday) . dorcas)
    ((front 'saturday) . nil)
    ((front 'sunday) . nil)))
```

### In the REPL

```lisp
(load "rota-checks.lisp")

(length *front-checks*)

(first *front-checks*)

(front 'monday)
```

### What You Should See

```lisp
* (load "rota-checks.lisp")
T

* (length *front-checks*)
7

* (first *front-checks*)
((FRONT 'MONDAY) . ANNE)

* (front 'monday)
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP-USER::FRONT is undefined.
```

The checks load, because they're only quoted data, but the first one can't run yet: there's no `front`, and calling it signals an `undefined-function` error.  SBCL also prints a style warning about the undefined function before the error, which you can ignore; other Lisps may not.  That's the state every DSL should start in.  When you've written the implementation, you'll run every check, and each one that fails will tell you exactly which promise you broke.

Look at how the checks encode the decisions from Exercise 1.29.18.  Thursday is Miriam's because of the swap, but Friday is still Dorcas's: the swap moved nobody else.  The turns run Anne, Dorcas, Miriam from Monday, so without the swap Thursday would have been Anne's again; and Saturday and Sunday are `nil`, because skipped days belong to nobody.  If you'd made the other decisions, these answers would be different, which is exactly why they're worth writing down before the code.  The check for Wednesday is one you might be tempted to leave out, because it's not interesting; keep it, because an implementation that gets the dull cases wrong is just as broken.

### Your Own DSL

Write two or three complete programs in your DSL, the way you'd like to write them, in a file in your `dsl` folder.  Decide what each one should do when it's evaluated---define a function, define a variable, return a value---and write a list of checks for it in the same form as `*front-checks*`: a form to evaluate, and the answer it should give.  Include at least one check for an ordinary case, one for an edge case, and one for each decision about meaning you wrote down in the last exercise.  Then load the file, and make sure the checks are there and that none of them can run yet.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-18-natural-expression/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-20-implementing/">Next &raquo;</a><li>
</ul>
