<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">Regular Expressions as S-Expressions</li>
</ol>

## Exercise 1.21.9

# Regular Expressions as S-Expressions

A regex is a program, in a language with no spaces, no names and hardly any words, all in one string.  To a Lisper, that's a sad sight.  Inside `cl-ppcre`, though, every regex becomes a list before it's used, and you can skip the string, and write the list yourself.

### In the REPL

```lisp
(ql:quickload "cl-ppcre" :silent t)

(ppcre:parse-string "\\d{4}-\\d{2}")

(ppcre:parse-string "^(Mota Staff|Temple)?$")

(ppcre:scan-to-strings
 '(:sequence (:greedy-repetition 4 4 :digit-class) "-"
             (:greedy-repetition 2 2 :digit-class))
 "Signed on 1970-12-03.")

(defun digits (count)
  `(:greedy-repetition ,count ,count :digit-class))

(ppcre:define-parse-tree-synonym iso-date
  (:sequence (:register (:greedy-repetition 4 4 :digit-class)) "-"
             (:register (:greedy-repetition 2 2 :digit-class)) "-"
             (:register (:greedy-repetition 2 2 :digit-class))))

(defun product-regex (names)
  `(:sequence (:register (:alternation ,@names))
              " " iso-date))

(product-regex '("Mota Staff" "Temple (Mark II)"))

(ppcre:register-groups-bind (product year)
    ((product-regex '("Mota Staff" "Temple (Mark II)"))
     "Shipped: Temple (Mark II) 2001-01-15")
  (list product year))

(ppcre:scan (digits 4) "Mota Staff, 1970")
```

### What You Should See

```lisp
* (ql:quickload "cl-ppcre" :silent t)
("cl-ppcre")

* (ppcre:parse-string "\\d{4}-\\d{2}")
(:SEQUENCE (:GREEDY-REPETITION 4 4 :DIGIT-CLASS) #\-
 (:GREEDY-REPETITION 2 2 :DIGIT-CLASS))

* (ppcre:parse-string "^(Mota Staff|Temple)?$")
(:SEQUENCE :START-ANCHOR
 (:GREEDY-REPETITION 0 1 (:REGISTER (:ALTERNATION "Mota Staff" "Temple")))
 :END-ANCHOR)

* (ppcre:scan-to-strings
   '(:sequence (:greedy-repetition 4 4 :digit-class) "-"
               (:greedy-repetition 2 2 :digit-class))
   "Signed on 1970-12-03.")
"1970-12"
#()

* (defun digits (count)
    `(:greedy-repetition ,count ,count :digit-class))
DIGITS

* (ppcre:define-parse-tree-synonym iso-date
    (:sequence (:register (:greedy-repetition 4 4 :digit-class)) "-"
               (:register (:greedy-repetition 2 2 :digit-class)) "-"
               (:register (:greedy-repetition 2 2 :digit-class))))
(:SEQUENCE (:REGISTER (:GREEDY-REPETITION 4 4 :DIGIT-CLASS)) "-"
 (:REGISTER (:GREEDY-REPETITION 2 2 :DIGIT-CLASS)) "-"
 (:REGISTER (:GREEDY-REPETITION 2 2 :DIGIT-CLASS)))

* (defun product-regex (names)
    `(:sequence (:register (:alternation ,@names))
                " " iso-date))
PRODUCT-REGEX

* (product-regex '("Mota Staff" "Temple (Mark II)"))
(:SEQUENCE (:REGISTER (:ALTERNATION "Mota Staff" "Temple (Mark II)")) " "
 ISO-DATE)

* (ppcre:register-groups-bind (product year)
      ((product-regex '("Mota Staff" "Temple (Mark II)"))
       "Shipped: Temple (Mark II) 2001-01-15")
    (list product year))
("Temple (Mark II)" "2001")

* (ppcre:scan (digits 4) "Mota Staff, 1970")
12
16
#()
#()
```

`parse-string` shows you the list for any regex, which is called its *parse tree*.  It's a good way to find out what somebody else's regex really does.  Everything in `cl-ppcre` that accepts a regex as a string accepts a parse tree in its place.

It's longer, but it's Lisp, and that changes what you can do with it.  `digits` is a function that returns a piece of a regex, and `product-regex` uses backquote, from Exercise 1.11.15, to put a list of names into one.  `define-parse-tree-synonym` gives a piece a name, and you can use that name in any other parse tree.  Try doing that with strings.

Look at `Temple (Mark II)`.  In a string, those parentheses would have made a group, and you'd have needed `quote-meta-chars`.  In a parse tree, a string always means exactly what it says, so there's nothing to escape, and the problem that you fixed in Exercise 1.21.5 can't happen at all.  When a regex has to be built from parts, and above all from parts that come from someone else, build it out of lists.

For a short regex that never changes, the string is still easier to read.  Use whichever makes your code clearer.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-08-split-replace/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-10-scanners/">Next &raquo;</a><li>
</ul>
