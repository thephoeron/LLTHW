<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-03-00-getting-input/">Getting Input From Users</a></li>
  <li class="active">Custom Prompts</li>
</ol>

## Exercise 1.3.15

# Custom Prompts

A prompt that accepts anything isn't much use when you need a particular kind of answer.  A better prompt checks the answer, explains what it wants if the answer isn't right, and asks again.

`prompt-for-number` below asks for a whole number in a range.  It uses `parse-integer` with `:junk-allowed t`, so that an answer which isn't a number gives you `NIL` instead of an error, and if the answer isn't acceptable, it calls itself to ask again.  If you're continuing from the last exercise, you've already defined `prompt`; otherwise, define it again first.

The first time you call `prompt-for-number`, answer `seven`, then `11`, then `7`.  The second time, answer `7 waldoes`.

### In the REPL

```lisp
(defun prompt (message)
  (format *query-io* "~A " message)
  (finish-output *query-io*)
  (let ((answer (read-line *query-io*)))
    answer))

(defun prompt-for-number (message low high)
  (let* ((answer (prompt message))
         (number (parse-integer answer :junk-allowed t)))
    (if (and number (<= low number high))
        number
        (progn
          (format *query-io* "Please enter a whole number from ~A to ~A.~%" low high)
          (prompt-for-number message low high)))))

(prompt-for-number "Pick a number from 1 to 10:" 1 10)

(prompt-for-number "Pick a number from 1 to 10:" 1 10)
```

### What You Should See

```lisp
* (defun prompt (message)
    (format *query-io* "~A " message)
    (finish-output *query-io*)
    (let ((answer (read-line *query-io*)))
      answer))
PROMPT

* (defun prompt-for-number (message low high)
    (let* ((answer (prompt message))
           (number (parse-integer answer :junk-allowed t)))
      (if (and number (<= low number high))
          number
          (progn
            (format *query-io* "Please enter a whole number from ~A to ~A.~%" low high)
            (prompt-for-number message low high)))))
PROMPT-FOR-NUMBER

* (prompt-for-number "Pick a number from 1 to 10:" 1 10)
Pick a number from 1 to 10: seven
Please enter a whole number from 1 to 10.
Pick a number from 1 to 10: 11
Please enter a whole number from 1 to 10.
Pick a number from 1 to 10: 7
7

* (prompt-for-number "Pick a number from 1 to 10:" 1 10)
Pick a number from 1 to 10: 7 waldoes
7
```

The first call shows the prompt doing its job.  `seven` isn't a number that `parse-integer` can read, and `11` is out of range, so each time it explains what it wants and asks again.  When you finally type `7`, it returns the number.

The second call is a counterexample to the way `prompt-for-number` is written.  `"7 waldoes"` was accepted as `7`, because `:junk-allowed t` reads as much of a number as it can and quietly ignores the rest.  Depending on your program, that might be fine, or it might be a bug.  Being too forgiving with user input can be just as much of a problem as being too strict---and in the next exercise, you'll see another way to handle it.

<ul class="pager">
  <li class="previous"><a href="/book/1-03-14-simple-prompts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-03-16-handling-input/">Next &raquo;</a><li>
</ul>
