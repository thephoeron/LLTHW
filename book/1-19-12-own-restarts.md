<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-19-00-conditions/">Conditions and Error Handling</a></li>
  <li class="active">Offering Restarts of Your Own</li>
</ol>

## Exercise 1.19.12

# Offering Restarts of Your Own

You've chosen restarts by hand, and you've chosen them from code.  Now you'll make some.  `restart-case` is laid out like `handler-case`: a form, and then some clauses.  The clauses aren't for conditions, though.  Each one is a way to carry on, with a name, and nothing happens in it unless somebody chooses it.

You'll be in the debugger again for this one, so the transcript shows all of it.

### In the REPL

```lisp
(defun light-fire (match)
  (restart-case (if (eq match :dry)
                    :burning
                    (error "The match is ~(~A~)." match))
    (use-another-match (new-match)
      :report "Try again with another match."
      :interactive (lambda ()
                     (format *query-io* "Which match? ")
                     (finish-output *query-io*)
                     (list (read *query-io*)))
      (light-fire new-match))
    (eat-cold-food ()
      :report "Give up on the fire."
      :cold-supper)))

(light-fire :dry)

(light-fire :wet)
> use-another-match
> :dry

(light-fire :wet)
> eat-cold-food

(handler-bind ((error (lambda (condition)
                        (declare (ignore condition))
                        (invoke-restart 'use-another-match :dry))))
  (light-fire :wet))

(with-simple-restart (skip-lesson "Skip this lesson.")
  (error "Nobody brought a map."))
> skip-lesson
```

### What You Should See

```lisp
* (defun light-fire (match)
    (restart-case (if (eq match :dry)
                      :burning
                      (error "The match is ~(~A~)." match))
      (use-another-match (new-match)
        :report "Try again with another match."
        :interactive (lambda ()
                       (format *query-io* "Which match? ")
                       (finish-output *query-io*)
                       (list (read *query-io*)))
        (light-fire new-match))
      (eat-cold-food ()
        :report "Give up on the fire."
        :cold-supper)))
LIGHT-FIRE

* (light-fire :dry)
:BURNING

* (light-fire :wet)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=689 "main thread" RUNNING {1200038003}>:
  The match is wet.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [USE-ANOTHER-MATCH] Try again with another match.
  1: [EAT-COLD-FOOD    ] Give up on the fire.
  2: [ABORT            ] Exit debugger, returning to top level.

(LIGHT-FIRE :WET)
   source: (ERROR "The match is ~(~A~)." MATCH)
0] use-another-match
Which match? :dry
:BURNING

* (light-fire :wet)

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=689 "main thread" RUNNING {1200038003}>:
  The match is wet.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [USE-ANOTHER-MATCH] Try again with another match.
  1: [EAT-COLD-FOOD    ] Give up on the fire.
  2: [ABORT            ] Exit debugger, returning to top level.

(LIGHT-FIRE :WET)
   source: (ERROR "The match is ~(~A~)." MATCH)
0] eat-cold-food
:COLD-SUPPER

* (handler-bind ((error (lambda (condition)
                          (declare (ignore condition))
                          (invoke-restart 'use-another-match :dry))))
    (light-fire :wet))
:BURNING

* (with-simple-restart (skip-lesson "Skip this lesson.")
    (error "Nobody brought a map."))

debugger invoked on a SIMPLE-ERROR in thread
#<THREAD tid=689 "main thread" RUNNING {1200038003}>:
  Nobody brought a map.

Type HELP for debugger help, or (SB-EXT:EXIT) to exit from SBCL.

restarts (invokable by number or by possibly-abbreviated name):
  0: [SKIP-LESSON] Skip this lesson.
  1: [ABORT      ] Exit debugger, returning to top level.

("top level form") [toplevel]
   source: 'ERROR
0] skip-lesson
NIL
T
```

With a dry match, nothing goes wrong, and the clauses are never used.  With a wet one, your own restarts appear in the debugger, above `ABORT`, with the descriptions you gave them in `:report`.

A restart can take arguments.  `use-another-match` needs a new match, and there are two ways for it to get one.  A handler passes it to `invoke-restart`, as the `handler-bind` form does.  A person can't do that, so `:interactive` gives a function that asks them, and returns a list of the arguments.  With both in place, the same restart works for a program and for whoever is sitting at the keyboard.

`eat-cold-food` takes no arguments, so it doesn't need `:interactive`.  Whichever restart is chosen, the form in `restart-case` is abandoned, and the value of the clause is returned in its place.

`with-simple-restart` is a shortcut for the most common kind of restart, one that gives up on a form and moves on.  It returns `NIL` when it's chosen, and a second value of `T`, so that you can tell that it was.

Name your restarts for what they do, and not for what went wrong.  Whoever has to choose one is looking for a way out.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-11-choosing-restarts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-13-three-jobs/">Next &raquo;</a><li>
</ul>
