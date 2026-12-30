<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Write Your Own DSL: Implementing the DSL</li>
</ol>

## Exercise 1.29.20

# Write Your Own DSL: Implementing the DSL

Now, at last, the implementation, in the same order as Datalog's: the functions first, the macro last.  The rota needs one function that does all the real work, `rota-table`, which takes the statements of a rota and returns an association list from each working day to the person on duty.  It checks every statement as it goes, because a DSL that quietly misreads a program is worse than one that refuses it.  `defrota` only calls `rota-table` and wraps the result in a `defun`.  And `run-checks` runs your checks, returning a list of every one that failed.

Save this in a file called `rota.lisp`.

### In the File

```lisp
(defparameter *days*
  '(monday tuesday wednesday thursday friday saturday sunday))

(defun check-day (day clause)
  (unless (member day *days*)
    (error "~S in ~S is not a day of the week." day clause)))

(defun rota-table (clauses)
  (let ((turns '())
        (skipped '())
        (swaps '()))
    (dolist (clause clauses)
      (case (first clause)
        (turns (setf turns (rest clause)))
        (skip (dolist (day (rest clause))
                (check-day day clause)
                (push day skipped)))
        (swap (check-day (second clause) clause)
              (push (cons (second clause) (third clause)) swaps))
        (t (error "Unknown rota clause: ~S" clause))))
    (when (null turns)
      (error "A rota needs a TURNS clause."))
    (dolist (swap swaps)
      (when (member (car swap) skipped)
        (error "~S is skipped, so nobody can be swapped onto it." (car swap))))
    (loop for day in (remove-if (lambda (day) (member day skipped)) *days*)
          for i from 0
          collect (cons day (or (cdr (assoc day swaps))
                                (nth (mod i (length turns)) turns))))))

(defmacro defrota (name &body clauses)
  `(defun ,name (day)
     (cdr (assoc day ',(rota-table clauses)))))

(defun run-checks (checks)
  (loop for (form . expected) in checks
        for actual = (eval form)
        unless (eql actual expected)
          collect (list form :expected expected :got actual)))
```

### In the REPL

```lisp
(load "rota.lisp")

(load "rota-checks.lisp")

(rota-table '((turns john betty mrs-stuart)
              (skip saturday sunday)
              (swap thursday mrs-stuart)))

(defrota watch
  (turns john betty mrs-stuart)
  (skip saturday sunday)
  (swap thursday mrs-stuart))

(run-checks *watch-checks*)

(run-checks '(((watch 'friday) . mrs-stuart)))

(macroexpand-1 '(defrota oops
                 (turns john)
                 (swap funday john)))

(macroexpand-1 '(defrota oops
                 (turns john betty)
                 (skip sunday)
                 (swap sunday betty)))

(macroexpand-1 '(defrota oops
                 (skip sunday)))
```

### What You Should See

```lisp
* (load "rota.lisp")
T

* (load "rota-checks.lisp")
T

* (rota-table '((turns john betty mrs-stuart)
                (skip saturday sunday)
                (swap thursday mrs-stuart)))
((MONDAY . JOHN) (TUESDAY . BETTY) (WEDNESDAY . MRS-STUART)
 (THURSDAY . MRS-STUART) (FRIDAY . BETTY))

* (defrota watch
    (turns john betty mrs-stuart)
    (skip saturday sunday)
    (swap thursday mrs-stuart))
WATCH

* (run-checks *watch-checks*)
NIL

* (run-checks '(((watch 'friday) . mrs-stuart)))
(((WATCH 'FRIDAY) :EXPECTED MRS-STUART :GOT BETTY))

* (macroexpand-1 '(defrota oops
                   (turns john)
                   (swap funday john)))
;; Error (SIMPLE-ERROR): FUNDAY in (SWAP FUNDAY JOHN) is not a day of the week.

* (macroexpand-1 '(defrota oops
                   (turns john betty)
                   (skip sunday)
                   (swap sunday betty)))
;; Error (SIMPLE-ERROR): SUNDAY is skipped, so nobody can be swapped onto it.

* (macroexpand-1 '(defrota oops
                   (skip sunday)))
;; Error (SIMPLE-ERROR): A rota needs a TURNS clause.
```

Test `rota-table` on its own first, as the third form does, before the macro is even involved; that's the same habit that let you test `match` and `naive-eval` at the REPL before `?-` existed.  The table it returns is the whole meaning of the rota: five working days, the turns going round without counting the weekend, and Thursday swapped to Mrs. Stuart without moving Friday.  `defrota` puts that table in a `defun`, so `watch` only looks a day up; all the work was done once, when the macro expanded.

Then the checks.  `run-checks` evaluates each form with `eval`, from Exercise 1.3.2, and compares the result with the answer you wrote down, and an empty list means every promise from Exercise 1.29.19 has been kept.  The next form shows what a failure looks like, with a deliberately wrong check: you get the form, the answer you expected, and the answer you got.

The last three forms are malformed rotas, and each is refused when the macro expands, with a message in the rota's own vocabulary: a day that doesn't exist, a swap onto a skipped day, and a rota with nobody to take the turns.  The second is a decision about meaning, like Datalog's safety rules---nothing in the syntax stops you writing it, but it can't mean anything sensible, so the language refuses it.  Notice that the check for it comes after all the statements have been read, so it works whichever order the statements are written in.

### Your Own DSL

Implement your DSL.  Write the function that does the real work first, and test it at the REPL on the examples from Exercise 1.29.18 until its results are what you worked out by hand.  Make it check every statement and refuse anything malformed, with an error message that uses your domain's vocabulary.  Then write the macro, keep it small, and read its expansion with `macroexpand-1`.  Finally, load your checks from Exercise 1.29.19 and run them, and keep going until `run-checks` returns an empty list.  When it does, you've written a Domain-Specific Language.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-19-desired-usage/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-00-review/">Next &raquo;</a><li>
</ul>
