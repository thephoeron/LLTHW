<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">Mutual Recursion by Delegation: A Parser That Waits</li>
</ol>

## Exercise 2.10.18

# Mutual Recursion by Delegation: A Parser That Waits

In Exercise 1.11.7, two functions were mutually recursive because each called the other.  Two coroutines can be mutually recursive in the same way, with each of them delegating to the other, and a parser for nested lists is a natural place to see it.  A list is made of items, and an item is either a number or another list.

The grammars of Exercise 1.21.17 need the whole of their input before they can start.  Input doesn't always come that way.  It arrives over a network in pieces, cut in places that mean nothing to your parser, and you may get the first half of a number now and the rest of it a second later.  These coroutines take one character at a time, by yielding whenever they want another, so they can wait anywhere.

Create a file named `parser.lisp`:

```lisp
;;;; parser.lisp -- A parser for nested lists of numbers that can wait for its input

(load "coroutines.lisp")

(defun parse-item (character)
  "Return a coroutine that takes characters, starting with CHARACTER, and finishes
with a number or a list, and the character after it."
  (coroutine ()
    (cond ((eql character #\()
           (let* ((items (yield-from (parse-items))))
             (list items (yield))))
          (t (let ((number 0))
               (loop
                 (unless (and character (digit-char-p character))
                   (return (list number character)))
                 (setq number (+ (* 10 number) (digit-char-p character)))
                 (setq character (yield))))))))

(defun parse-items ()
  "Return a coroutine that takes characters up to a closing parenthesis, and
finishes with a list of the items before it."
  (coroutine ()
    (let ((items '()) (character (yield)))
      (loop
        (cond ((eql character #\)) (return (reverse items)))
              ((eql character #\Space) (setq character (yield)))
              (t (let* ((parsed (yield-from (parse-item character))))
                   (setq items (cons (first parsed) items))
                   (setq character (second parsed)))))))))

(defun make-parser ()
  "Return a coroutine that's ready for the characters after an opening parenthesis."
  (let ((parser (parse-items)))
    (resume parser)
    parser))

(defun feed (parser text)
  "Resume PARSER with each character of TEXT.  Return the list it finishes with,
or :MORE if it's still waiting."
  (loop for character across text
        for result = (resume parser character)
        when (done-p parser) return result
        finally (return :more)))
```

### In the REPL

```lisp
(load "parser.lisp")

(feed (make-parser) "1 (2 3) 45)")

(let ((parser (make-parser)))
  (list (feed parser "1 (2")
        (feed parser "2 (3 (4")
        (feed parser "")
        (feed parser "4)) 5")
        (feed parser "5) 6)")))

(let ((one (make-parser)) (two (make-parser)))
  (list (feed one "1 (2") (feed two "((10)") (feed one " 3))") (feed two " 20))")))

(let ((parser (make-parser))
      (deep (concatenate 'string (make-string 200 :initial-element #\()
                         "7" (make-string 201 :initial-element #\)))))
  (loop for list = (feed parser deep) then (first list)
        while (consp list)
        count t))
```

### What You Should See

```lisp
* (load "parser.lisp")
T

* (feed (make-parser) "1 (2 3) 45)")
(1 (2 3) 45)

* (let ((parser (make-parser)))
    (list (feed parser "1 (2")
          (feed parser "2 (3 (4")
          (feed parser "")
          (feed parser "4)) 5")
          (feed parser "5) 6)")))
(:MORE :MORE :MORE :MORE (1 (22 (3 (44)) 55) 6))

* (let ((one (make-parser)) (two (make-parser)))
    (list (feed one "1 (2") (feed two "((10)") (feed one " 3))") (feed two " 20))")))
(:MORE :MORE (1 (2 3)) (((10) 20)))

* (let ((parser (make-parser))
        (deep (concatenate 'string (make-string 200 :initial-element #\()
                           "7" (make-string 201 :initial-element #\)))))
    (loop for list = (feed parser deep) then (first list)
          while (consp list)
          count t))
201
```

`parse-items` delegates to `parse-item` for anything that isn't a space or a closing parenthesis, and `parse-item` delegates back to `parse-items` when it sees an opening one.  Each does it with a `yield-from`, where a function would have a call.  SBCL warns you about it when you load the file, because `parse-item` mentions `parse-items` before it's defined, which mutual recursion can't avoid.  Nothing is passed along to say how deep the parser is, or what's waiting to be closed, because that's what the chain of suspended coroutines remembers.

In the second form, the text is cut in the middle of 22, and again in the middle of 44 and of 55, with four lists open at the deepest point.  `feed` returns `:more`, and the parser picks up at the next digit when the next piece arrives, whether that's now or tomorrow.  An empty piece changes nothing.  You can have as many of these in progress as you like, as the third form does with two, which is how a server with a single thread can read from hundreds of slow connections at once.

The last list is nested 201 deep, and every character on its way to the innermost coroutine passes through all of the ones around it.  It works, and it's also a cost that you will measure in Exercise 2.10.21.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-17-same-fringe/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-19-symmetric/">Next &raquo;</a><li>
</ul>
