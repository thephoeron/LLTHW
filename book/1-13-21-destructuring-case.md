<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-conditionals/">Conditionals</a></li>
  <li class="active">DESTRUCTURING-CASE</li>
</ol>

## Extra Credit Exercise 1.13.21

# DESTRUCTURING-CASE

Programs often represent a command as a list: a keyword that says what to do, followed by its arguments, like `(:give "badge" "Gail")`.  To handle a command like that, you have to check the keyword, and then take the rest of the list apart.  Alexandria's `destructuring-case` does both at once.  Its key form must evaluate to a cons.  It chooses a clause by the car of the cons, as `case` would, and then binds the cdr to the clause's lambda list, as `destructuring-bind` would.

### In the REPL

```lisp
(ql:quickload "alexandria" :silent t)

(in-package :new-men)

(defun run-command (command)
  (alex:destructuring-case command
    ((:go direction)
     (format nil "You go ~a." direction))
    ((:give item person)
     (format nil "You give the ~a to ~a." item person))
    ((:look &optional thing)
     (if thing
         (format nil "You look at the ~a." thing)
         "You look around."))
    ((t &rest args)
     (format nil "Unknown command with ~d argument~:p." (length args)))))

(run-command '(:go "north"))

(run-command '(:give "badge" "Gail"))

(run-command '(:look))

(run-command '(:look "badge"))

(run-command '(:dance "wildly"))

(alex:destructuring-ecase '(:jump)
  ((:go direction) direction))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "alexandria" :silent t)
("alexandria")

* (in-package :new-men)
#<PACKAGE "NEW-MEN">

* (defun run-command (command)
    (alex:destructuring-case command
      ((:go direction)
       (format nil "You go ~a." direction))
      ((:give item person)
       (format nil "You give the ~a to ~a." item person))
      ((:look &optional thing)
       (if thing
           (format nil "You look at the ~a." thing)
           "You look around."))
      ((t &rest args)
       (format nil "Unknown command with ~d argument~:p." (length args)))))
RUN-COMMAND

* (run-command '(:go "north"))
"You go north."

* (run-command '(:give "badge" "Gail"))
"You give the badge to Gail."

* (run-command '(:look))
"You look around."

* (run-command '(:look "badge"))
"You look at the badge."

* (run-command '(:dance "wildly"))
"Unknown command with 1 argument."

* (alex:destructuring-ecase '(:jump)
    ((:go direction) direction))
;; Error (TYPE-ERROR): :JUMP fell through ECASE expression. Wanted one of (:GO).

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

Each clause starts with a list: the key to match, followed by a lambda list for the arguments.  `(:go "north")` matches `:go`, and its cdr, `("north")`, is bound to `(direction)`.  `(:give "badge" "Gail")` binds two arguments.  `:look` uses `&optional`, so it works with or without something to look at.  The final clause has `t` as its key, which matches any command, and `&rest`, which collects whatever arguments came with it.  These are the same lambda lists you learned in Chapter 1.9, and Exercise 1.9.15 showed you that `destructuring-bind` uses them, too.

So `run-command` is a whole command dispatcher in a dozen lines: one clause per command, each with its arguments already named and ready to use.  You'll write a command-defining macro of your own in Exercise 1.15.7; compare the two when you get there.

`destructuring-ecase` and `destructuring-ccase` are the versions built on `ecase` and `ccase`.  `destructuring-ecase` has no catch-all clause, so a command it doesn't recognize signals a `type-error`, with the same message `ecase` gives.  And if a command matches a clause but has the wrong number of arguments, the `destructuring-bind` inside signals an error, too, so a typo in a command never passes silently.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-20-if-let/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-00-hash-tables/">Next &raquo;</a><li>
</ul>
