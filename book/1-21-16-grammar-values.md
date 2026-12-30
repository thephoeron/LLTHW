<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Grammars That Return Values</li>
</ol>

## Exercise 1.21.16

# Grammars That Return Values

Lists of characters aren't much use to anyone.  What you want from `$18.50` is a number.  Each rule can say what to do with the text that it matched, before it's handed on to the rule that asked for it.

### In the REPL

```lisp
(ql:quickload "esrap" :silent t)

(defpackage :invoice
  (:use :cl :esrap))

(in-package :invoice)

(defrule number (+ (character-ranges (#\0 #\9)))
  (:text t)
  (:function parse-integer))

(parse 'number "350")

(defrule price (and "$" number (? (and "." number)))
  (:destructure (sign dollars &optional cents)
    (declare (ignore sign))
    (+ (* 100 dollars) (if cents (second cents) 0))))

(parse 'price "$18.50")

(defrule word (+ (or (character-ranges (#\a #\z) (#\A #\Z)) "'"))
  (:text t))

(defrule name (and word (* (and " " word)))
  (:text t))

(defrule line (and number " " name " at " price (? #\Newline))
  (:destructure (count space name at price &optional newline)
    (declare (ignore space at newline))
    (list :item name :count count :price price)))

(parse 'line "3 motors at $18.50")

(defrule name (and word (* (and (! " at ") " " word)))
  (:text t))

(parse 'line "3 motors at $18.50")

(defrule invoice (+ line)
  (:lambda (lines)
    (list :lines lines
          :total (loop for line in lines
                       sum (* (getf line :count) (getf line :price))))))

(parse 'invoice "3 motors at $18.50
12 rubber wheels at $2
1 cat's bed at $7.25")

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "esrap" :silent t)
("esrap")

* (defpackage :invoice
    (:use :cl :esrap))
#<PACKAGE "INVOICE">

* (in-package :invoice)
#<PACKAGE "INVOICE">

* (defrule number (+ (character-ranges (#\0 #\9)))
    (:text t)
    (:function parse-integer))
NUMBER

* (parse 'number "350")
350
NIL
T

* (defrule price (and "$" number (? (and "." number)))
    (:destructure (sign dollars &optional cents)
      (declare (ignore sign))
      (+ (* 100 dollars) (if cents (second cents) 0))))
PRICE

* (parse 'price "$18.50")
1850
NIL
T

* (defrule word (+ (or (character-ranges (#\a #\z) (#\A #\Z)) "'"))
    (:text t))
WORD

* (defrule name (and word (* (and " " word)))
    (:text t))
NAME

* (defrule line (and number " " name " at " price (? #\Newline))
    (:destructure (count space name at price &optional newline)
      (declare (ignore space at newline))
      (list :item name :count count :price price)))
LINE

* (parse 'line "3 motors at $18.50")
;; Error (PARSE-ERROR): At 3 motors at $18.50 ^ (Line 1, Column 12, Position 12) In context WORD: While parsing WORD. Expected: the character ' (APOSTROPHE) or a character in [a-z] or [A-Z]

* (defrule name (and word (* (and (! " at ") " " word)))
    (:text t))
NAME

* (parse 'line "3 motors at $18.50")
(:ITEM "motors" :COUNT 3 :PRICE 1850)
NIL
T

* (defrule invoice (+ line)
    (:lambda (lines)
      (list :lines lines
            :total (loop for line in lines
                         sum (* (getf line :count) (getf line :price))))))
INVOICE

* (parse 'invoice "3 motors at $18.50
12 rubber wheels at $2
1 cat's bed at $7.25")
(:LINES
 ((:ITEM "motors" :COUNT 3 :PRICE 1850)
  (:ITEM "rubber wheels" :COUNT 12 :PRICE 200)
  (:ITEM "cat's bed" :COUNT 1 :PRICE 725))
 :TOTAL 8675)
NIL
T

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

The options after a rule's pattern are applied in order, to whatever it matched:

* `(:text t)` joins all the pieces into one string.
* `(:function f)` calls a function with the result.
* `(:lambda (x) ...)` does the same with code that you write on the spot.
* `(:destructure (a b c) ...)` takes a list apart first, with a lambda list like the one in `destructuring-bind`.

So `number` returns an integer, and `price`, which uses `number`, can do arithmetic with it.  By the time you get to `invoice`, the rules underneath have turned all the text into plists, and all that's left to do is to add them up.  Every rule does one small job, and you can test each of them by itself, with `parse`, as you go.

The first attempt at `line` fails, and it's worth understanding why.  `name` is one or more words, and `at` is a word.  So `name` took "motors at", and there was nothing left for `" at "` to match.  A regex would have gone back and given up a word, but `*` in a PEG never gives anything back.  You have to say what you mean, and `(! " at ")` does that: it matches only if `" at "` does *not* come next, and it doesn't use up any text.

You also saw that you can define a rule again, on its own, and that every rule that uses it gets the new version at once.  You can grow a grammar at the REPL in the same way as any other Lisp program.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-15-esrap/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-17-recursive-grammars/">Next &raquo;</a><li>
</ul>
