<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">Lambda Lists Everywhere</li>
</ol>

## Exercise 1.9.15

# Lambda Lists Everywhere

The lambda lists in this chapter are *ordinary lambda lists*, the kind `defun` and `lambda` use.  The Standard defines several other kinds, each a variation on the same theme, and you'll meet them all over Common Lisp.  `destructuring-bind` matches a *destructuring lambda list* against a list, binding variables to its parts, and its lambda list can nest.  `defmacro` uses a *macro lambda list*, which can also nest, and which adds `&body`, a synonym for `&rest` that tells programmers and editors that the rest of the form is a body.  And in the Common Lisp Object System, `defgeneric` takes a *generic function lambda list*, and `defmethod` a *specialized lambda list*, where a required parameter can name the class of argument that the method is for.

### In the REPL

```lisp
(destructuring-bind (player (suit . rank) &key (trump :none))
    '("Joseph" (:spades . :ace) :trump :hearts)
  (list player suit rank trump))

(destructuring-bind (player (suit . rank))
    '("Joseph" :spades)
  (list player suit rank))

(defmacro unless-passed (call &body body)
  (list 'if (list 'eq call :pass) nil (cons 'progn body)))

(macroexpand-1 '(unless-passed :hearts (print "bidding") 3))

(unless-passed :pass (print "bidding") 3)

(defgeneric describe-card (card))

(defmethod describe-card ((card string))
  (format nil "the ~A" card))

(defmethod describe-card ((card integer))
  (format nil "a card worth ~D points" card))

(describe-card "ace of spades")

(describe-card 4)
```

### What You Should See

```lisp
* (destructuring-bind (player (suit . rank) &key (trump :none))
      '("Joseph" (:spades . :ace) :trump :hearts)
    (list player suit rank trump))
("Joseph" :SPADES :ACE :HEARTS)

* (destructuring-bind (player (suit . rank))
      '("Joseph" :spades)
    (list player suit rank))
;; Error (ERROR): Error while parsing arguments to DESTRUCTURING-BIND: invalid number of elements in :SPADES to satisfy lambda list (SUIT . RANK): at least 1 expected, but got a non-list

* (defmacro unless-passed (call &body body)
    (list 'if (list 'eq call :pass) nil (cons 'progn body)))
UNLESS-PASSED

* (macroexpand-1 '(unless-passed :hearts (print "bidding") 3))
(IF (EQ :HEARTS :PASS)
    NIL
    (PROGN (PRINT "bidding") 3))
T

* (unless-passed :pass (print "bidding") 3)
NIL

* (defgeneric describe-card (card))
#<STANDARD-GENERIC-FUNCTION COMMON-LISP-USER::DESCRIBE-CARD (0)>

* (defmethod describe-card ((card string))
    (format nil "the ~A" card))
#<STANDARD-METHOD COMMON-LISP-USER::DESCRIBE-CARD (STRING) {12017BF733}>

* (defmethod describe-card ((card integer))
    (format nil "a card worth ~D points" card))
#<STANDARD-METHOD COMMON-LISP-USER::DESCRIBE-CARD (INTEGER) {120183C783}>

* (describe-card "ace of spades")
"the ace of spades"

* (describe-card 4)
"a card worth 4 points"
```

The first `destructuring-bind` takes its list apart: `player` matches `"Joseph"`, the nested `(suit . rank)` matches the dotted pair `(:spades . :ace)`, and `&key` picks out `:trump`.  An ordinary lambda list can't do that, because each of its required parameters is a single variable, but destructuring lambda lists can nest as deeply as your data does.  When the list doesn't fit the pattern---here, `:spades` is where a pair should be---the Standard says `destructuring-bind` should signal an error, and SBCL does, with a message that says exactly what it expected.

`unless-passed` is a macro whose lambda list takes a call and a `&body`.  A macro receives its arguments unevaluated and returns a new form in their place, which `macroexpand-1` shows you; here, the body runs only if the call wasn't a pass, so passing returns `NIL` without printing anything.  This macro builds its form with `list` and `cons`; Chapter 1.11 teaches a much easier way.

Finally, `describe-card` is a *generic function*, and each `defmethod` adds a method for one class of argument---SBCL prints each method with its address, which will be different for you: the specialized parameter `(card string)` means that method applies when `card` is a string.  Each call runs the method that fits its argument.  Chapter 2.3 covers the Object System in depth.  Wherever you meet a lambda list, though, the keywords and the rules for combining them are the ones you've learned in this chapter.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-14-combining-keywords/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-16-funcallable-objects/">Next &raquo;</a><li>
</ul>
