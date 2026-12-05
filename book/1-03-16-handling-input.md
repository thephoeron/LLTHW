<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Handling Input From Custom Prompts</li>
</ol>

## Exercise 1.3.16

# Handling Input From Custom Prompts

Instead of making `parse-integer` forgiving, you can let it be strict, and *handle* the error it signals when the answer isn't a number.  `handler-case` evaluates a form, and if that form signals a condition of a type you name, it runs your handler code instead of entering the debugger.

This is the same machinery you explored in Exercises 1.3.3 through 1.3.5, seen from the other side: instead of choosing what to do about an error by hand, at the debugger, you decide in advance, in your code.  You will learn the whole of Common Lisp's condition system in Chapter 2.11.

When you call `ask-for-number`, answer `a dozen`, and then `12`.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(parse-integer "a dozen")

(defun ask-for-number (message)
  (handler-case (parse-integer (prompt message))
    (parse-error ()
      (format *query-io* "That isn't a whole number; please try again.~%")
      (ask-for-number message))))

(ask-for-number "How many waldoes?")

(defparameter *people* 0)

(handler-case (/ 12 *people*)
  (parse-error ()
    :caught))
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (parse-integer "a dozen")
;; Error (SB-INT:SIMPLE-PARSE-ERROR): junk in string "a dozen"

* (defun ask-for-number (message)
    (handler-case (parse-integer (prompt message))
      (parse-error ()
        (format *query-io* "That isn't a whole number; please try again.~%")
        (ask-for-number message))))
ASK-FOR-NUMBER

* (ask-for-number "How many waldoes?")
How many waldoes? a dozen
That isn't a whole number; please try again.
How many waldoes? 12
12
2

* (defparameter *people* 0)
*PEOPLE*

* (handler-case (/ 12 *people*)
    (parse-error ()
      :caught))
;; Error (DIVISION-BY-ZERO): arithmetic error DIVISION-BY-ZERO signalled Operation was (/ 12 0).
```

On its own, `(parse-integer "a dozen")` signals a `PARSE-ERROR`, which would take your user into the debugger---not what they want to see.  `ask-for-number` wraps the call in `handler-case`.  If `parse-integer` signals a `PARSE-ERROR`, the handler explains the problem and calls `ask-for-number` again; if it doesn't, `handler-case` simply returns whatever `parse-integer` returned.  That's why you see two values at the end: `12`, and the position where `parse-integer` stopped.

Did you notice what happened in the last form?  `handler-case` only handles the condition types you name.  Dividing by zero signals a `DIVISION-BY-ZERO` error, not a `PARSE-ERROR`, so the handler doesn't apply and you end up in the debugger after all.  This is exactly what you want: handle the problems you expect, and let the debugger help you with the ones you didn't.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-15-custom-prompts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-04-0-lists/">Next &raquo;</a><li>
</ul>
