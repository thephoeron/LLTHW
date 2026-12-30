<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Writing Your Own Matcher</li>
</ol>

## Extra Credit Exercise 1.21.18

# Writing Your Own Matcher

Where does the word *regular* come from?  In 1951, a mathematician named Stephen Kleene was studying a very simple model of the nerve cells in a brain, and wanted to describe the kinds of events that it could recognize.  He called them *regular events*.  His notation had only three ways to put patterns together: one after another, one or the other, and any number of times.  Everything else in this chapter was added later, for convenience.

With so little to deal with, you can write a matcher in a page of Lisp.  The idea is due to Janusz Brzozowski, and it's a lovely one.  Take a pattern and a character, and ask: if the text starts with that character, what does the *rest* of the text have to match?  The answer is another pattern, which he called the *derivative*.

### In the REPL

```lisp
(defun nullable-p (pattern)
  "Can PATTERN match an empty text?"
  (cond ((characterp pattern) nil)
        ((eq pattern :empty) t)
        ((eq pattern :never) nil)
        (t (ecase (first pattern)
             (:then (and (nullable-p (second pattern))
                         (nullable-p (third pattern))))
             (:either (or (nullable-p (second pattern))
                          (nullable-p (third pattern))))
             (:repeat t)))))

(defun then (a b)
  (cond ((or (eq a :never) (eq b :never)) :never)
        ((eq a :empty) b)
        ((eq b :empty) a)
        (t (list :then a b))))

(defun either (a b)
  (cond ((eq a :never) b)
        ((eq b :never) a)
        ((equal a b) a)
        (t (list :either a b))))

(defun derivative (pattern char)
  "What must follow CHAR, if a text that matches PATTERN starts with it?"
  (cond ((characterp pattern) (if (char= pattern char) :empty :never))
        ((symbolp pattern) :never)
        (t (destructuring-bind (kind a &optional b) pattern
             (ecase kind
               (:then (either (then (derivative a char) b)
                              (if (nullable-p a)
                                  (derivative b char)
                                  :never)))
               (:either (either (derivative a char) (derivative b char)))
               (:repeat (then (derivative a char) pattern)))))))

(defun matches-p (pattern text)
  (nullable-p (reduce #'derivative text :initial-value pattern)))

(derivative '(:then #\c (:then #\a #\t)) #\c)

(derivative '(:then #\c (:then #\a #\t)) #\d)

(defparameter *purr* '(:then #\p (:then #\u (:then #\r (:repeat #\r)))))

(mapcar (lambda (text) (matches-p *purr* text))
        '("pur" "purrrr" "pu" "purrs"))

(defparameter *runaway*
  (let ((one-or-more '(:then #\a (:repeat #\a))))
    `(:then ,one-or-more (:repeat ,one-or-more))))

(matches-p *runaway* (make-string 1000 :initial-element #\a))

(matches-p *runaway*
           (concatenate 'string (make-string 1000 :initial-element #\a) "!"))
```

### What You Should See

```lisp
* (defun nullable-p (pattern)
    "Can PATTERN match an empty text?"
    (cond ((characterp pattern) nil)
          ((eq pattern :empty) t)
          ((eq pattern :never) nil)
          (t (ecase (first pattern)
               (:then (and (nullable-p (second pattern))
                           (nullable-p (third pattern))))
               (:either (or (nullable-p (second pattern))
                            (nullable-p (third pattern))))
               (:repeat t)))))
NULLABLE-P

* (defun then (a b)
    (cond ((or (eq a :never) (eq b :never)) :never)
          ((eq a :empty) b)
          ((eq b :empty) a)
          (t (list :then a b))))
THEN

* (defun either (a b)
    (cond ((eq a :never) b)
          ((eq b :never) a)
          ((equal a b) a)
          (t (list :either a b))))
EITHER

* (defun derivative (pattern char)
    "What must follow CHAR, if a text that matches PATTERN starts with it?"
    (cond ((characterp pattern) (if (char= pattern char) :empty :never))
          ((symbolp pattern) :never)
          (t (destructuring-bind (kind a &optional b) pattern
               (ecase kind
                 (:then (either (then (derivative a char) b)
                                (if (nullable-p a)
                                    (derivative b char)
                                    :never)))
                 (:either (either (derivative a char) (derivative b char)))
                 (:repeat (then (derivative a char) pattern)))))))
DERIVATIVE

* (defun matches-p (pattern text)
    (nullable-p (reduce #'derivative text :initial-value pattern)))
MATCHES-P

* (derivative '(:then #\c (:then #\a #\t)) #\c)
(:THEN #\a #\t)

* (derivative '(:then #\c (:then #\a #\t)) #\d)
:NEVER

* (defparameter *purr* '(:then #\p (:then #\u (:then #\r (:repeat #\r)))))
*PURR*

* (mapcar (lambda (text) (matches-p *purr* text))
          '("pur" "purrrr" "pu" "purrs"))
(T T NIL NIL)

* (defparameter *runaway*
    (let ((one-or-more '(:then #\a (:repeat #\a))))
      `(:then ,one-or-more (:repeat ,one-or-more))))
*RUNAWAY*

* (matches-p *runaway* (make-string 1000 :initial-element #\a))
T

* (matches-p *runaway*
             (concatenate 'string (make-string 1000 :initial-element #\a) "!"))
NIL
```

Take the pattern for "cat", and give it the character `c`.  What's left to match is "at", and that's what `derivative` returned.  Give it a `d`, and the answer is `:NEVER`, because no text that starts with `d` can match.  So to match a whole text, take the derivative for its first character, and then the derivative of *that* for the second, and so on to the end.  If the pattern you're left with can match an empty text, then the whole text matched.  That's all that `matches-p` does, and `reduce`, from Exercise 1.16.15, is made for it.

`then` and `either` build new patterns, and tidy up as they go, by leaving out anything that's empty, impossible or repeated.  Without them, the patterns would still be right, but they'd grow longer with every character.

Now look at `*runaway*`.  It's `(a+)+`, the runaway regex from Exercise 1.21.11.  On a text this long, `cl-ppcre` would never have finished.  Your matcher gave its answer straight away.  That's because `cl-ppcre` follows one possibility at a time, and goes back when it fails.  Yours follows all of them at once, so it reads each character exactly once, and never goes back.  Fast matchers of this kind really exist.  What they give up is registers, or at least the easy way of having them, and that's why most libraries, `cl-ppcre` included, don't work like this.

If you'd like to go on, add `:any`, for any character, and character classes, and then a function that turns a parse tree from `ppcre:parse-string` into one of your patterns.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-17-recursive-grammars/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-19-interpol/">Next &raquo;</a><li>
</ul>
