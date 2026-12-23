<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">When Regular Expressions Go Wrong</li>
</ol>

## Exercise 1.21.11

# When Regular Expressions Go Wrong

A regex is a sharp tool, and there are three good ways to cut yourself with it: one that takes forever, one that can't do what you're asking of it, and one that says yes when it should have said no.

### In the REPL

```lisp
(ql:quickload '("cl-ppcre" "fiveam") :silent t)

(defun seconds-to-fail (regex length)
  (let ((text (concatenate 'string
                           (make-string length :initial-element #\a) "!"))
        (start (get-internal-real-time)))
    (ppcre:scan regex text)
    (float (/ (- (get-internal-real-time) start)
              internal-time-units-per-second))))

(loop for length from 18 to 24 by 2
      collect (seconds-to-fail "^(a+)+$" length))

(loop for length from 18 to 24 by 2
      collect (seconds-to-fail "^a+$" length))

(ppcre:scan-to-strings "\\([^()]*\\)" "wire (red (or blue)) here")

(ppcre:scan-to-strings "\\(.*\\)" "wire (red) and tape (blue)")

(defun part-number-p (text)
  (and (ppcre:scan "[A-Z]{2}-\\d{4}" text) t))

(5am:test part-numbers
  (5am:is-true (part-number-p "HG-1970"))
  (5am:is-false (part-number-p "hg-1970"))
  (5am:is-false (part-number-p "HG-197"))
  (5am:is-false (part-number-p "HG-19700"))
  (5am:is-false (part-number-p "HG-1970; drop everything")))

(5am:run! 'part-numbers)

(defun part-number-p (text)
  (and (ppcre:scan "\\A[A-Z]{2}-\\d{4}\\z" text) t))

(5am:run! 'part-numbers)
```

### What You Should See

```lisp
* (ql:quickload '("cl-ppcre" "fiveam") :silent t)
("cl-ppcre" "fiveam")

* (defun seconds-to-fail (regex length)
    (let ((text (concatenate 'string
                             (make-string length :initial-element #\a) "!"))
          (start (get-internal-real-time)))
      (ppcre:scan regex text)
      (float (/ (- (get-internal-real-time) start)
                internal-time-units-per-second))))
SECONDS-TO-FAIL

* (loop for length from 18 to 24 by 2
        collect (seconds-to-fail "^(a+)+$" length))
(0.008 0.023999 0.096 0.38)

* (loop for length from 18 to 24 by 2
        collect (seconds-to-fail "^a+$" length))
(0.0 0.0 0.0 0.0)

* (ppcre:scan-to-strings "\\([^()]*\\)" "wire (red (or blue)) here")
"(or blue)"
#()

* (ppcre:scan-to-strings "\\(.*\\)" "wire (red) and tape (blue)")
"(red) and tape (blue)"
#()

* (defun part-number-p (text)
    (and (ppcre:scan "[A-Z]{2}-\\d{4}" text) t))
PART-NUMBER-P

* (5am:test part-numbers
    (5am:is-true (part-number-p "HG-1970"))
    (5am:is-false (part-number-p "hg-1970"))
    (5am:is-false (part-number-p "HG-197"))
    (5am:is-false (part-number-p "HG-19700"))
    (5am:is-false (part-number-p "HG-1970; drop everything")))
PART-NUMBERS

* (5am:run! 'part-numbers)

Running test PART-NUMBERS ...ff
 Did 5 checks.
    Pass: 3 (60%)
    Skip: 0 ( 0%)
    Fail: 2 (40%)

 Failure Details:
 --------------------------------
 PART-NUMBERS []:
      (PART-NUMBER-P "HG-19700") returned the value T, which is true
 --------------------------------
 --------------------------------
 PART-NUMBERS []:
      (PART-NUMBER-P "HG-1970; drop everything") returned the value T, which is true
 --------------------------------

NIL
(#<IT.BESE.FIVEAM::TEST-FAILURE {120364E0C3}>
 #<IT.BESE.FIVEAM::TEST-FAILURE {120364CDD3}>)
NIL

* (defun part-number-p (text)
    (and (ppcre:scan "\\A[A-Z]{2}-\\d{4}\\z" text) t))
PART-NUMBER-P

* (5am:run! 'part-numbers)

Running test PART-NUMBERS .....
 Did 5 checks.
    Pass: 5 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

*The one that takes forever.*  `^(a+)+$` looks harmless, but there are a great many ways to divide a row of `a`s into groups, and when the match fails, `cl-ppcre` goes back and tries every one of them before it gives up.  Each extra letter doubles the time.  Two more letters make it four times as long, and with 40 letters, you'd be waiting for hours.  The second regex accepts exactly the same strings, and fails at once.  Be suspicious of a quantifier inside a group that has a quantifier of its own.  Somebody who knows about this can bring a program to its knees with one short line of text, so never let strangers supply the regex.

*The one that can't.*  Nested parentheses are beyond a regular expression.  The first try finds only the innermost pair.  The second goes too far, and takes in the words between two separate pairs.  To match them properly, you have to count how many are open, and a regular expression, in the original sense of the word, has no way of counting without a limit.  Some engines have added features that can do it, but the result is hardly ever something you'd want to read.  In Exercise 1.21.17, you'll use a better tool.

*The one that says yes.*  `part-number-p` seems to work.  It says yes to a good part number, and that's where many people stop testing.  Three of these five tests check what it should *refuse*, and two of them fail, because nothing ties the regex to the ends of the string.  The new version uses `\A` and `\z`, which are stricter than `^` and `$`: they only ever match the very beginning and the very end, and never just before a newline.  When you're checking input that you didn't write, those are the ones you want.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-10-scanners/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-12-trivia/">Next &raquo;</a><li>
</ul>
