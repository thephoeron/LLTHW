<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-21-00-regex/">Regular Expressions and Pattern Matching</a></li>
  <li class="active">The LispWorks Parser Generator</li>
</ol>

## Extra Credit Exercise 1.21.20

# The LispWorks Parser Generator

<div class="alert alert-info">
  <p><strong>Note:</strong> LispWorks is a commercial Common Lisp implementation, and this exercise only works there.  It was written for LispWorks 8.1.</p>
</div>

`esrap` works its way through a text as it goes, trying one rule after another.  There's an older way to build a parser, which you'll find in the textbooks on compilers: a *parser generator* studies your grammar ahead of time, and writes a function that knows, at every step, exactly what to do next.  LispWorks comes with one, called `defparser`, in its `parsergen` module.  It makes parsers of a kind called LALR, the same kind that the Unix tool `yacc` makes.

A parser like this doesn't read characters.  It reads *tokens*, such as "a number" or "a plus sign", and it's your job to write the *lexer* that supplies them.  Here's the calculator from Exercise 1.21.17 again.

### In the File

Create `lw-calculator.lisp`:

```lisp
(require "parsergen")

(defpackage :lw-calculator
  (:use :cl)
  (:export #:calculate #:parse-text))

(in-package :lw-calculator)

(parsergen:defparser expression-parser
  ((start expression) $1)
  ((expression expression :plus term) (list '+ $1 $3))
  ((expression expression :minus term) (list '- $1 $3))
  ((expression term) $1)
  ((term term :times factor) (list '* $1 $3))
  ((term term :divide factor) (list '/ $1 $3))
  ((term factor) $1)
  ((factor :number) $1)
  ((factor :open expression :close) $2))

(defparameter *operators*
  '((#\+ . :plus) (#\- . :minus) (#\* . :times) (#\/ . :divide)
    (#\( . :open) (#\) . :close)))

(defun make-lexer (text)
  "Return a function that returns the next token in TEXT, and its value."
  (let ((position 0))
    (lambda ()
      (setf position
            (or (position #\Space text :start position :test #'char/=)
                (length text)))
      (if (= position (length text))
          :eoi
          (let* ((char (char text position))
                 (operator (cdr (assoc char *operators*))))
            (cond (operator
                   (incf position)
                   (values operator char))
                  ((digit-char-p char)
                   (multiple-value-bind (number end)
                       (parse-integer text :start position
                                           :junk-allowed t)
                     (setf position end)
                     (values :number number)))
                  (t (error "I don't know what ~S means." char))))))))

(defun parse-text (text)
  (expression-parser (make-lexer text)))

(defun calculate (text)
  (eval (parse-text text)))
```

### In the REPL

```lisp
(load "lw-calculator.lisp")

(lw-calculator:parse-text "2 + 3 * 4")

(lw-calculator:parse-text "(2 + 3) * 4")

(lw-calculator:parse-text "10 - 2 - 3")

(lw-calculator:calculate "((1 + 2) * (3 + 4)) / 2")

(lw-calculator:calculate "2 & 3")
```

### What You Should See

```lisp
* (load "lw-calculator.lisp")
... pre processing grammar... creating state table... defining actions ...... done.
Terminal symbols:  :CLOSE, :DIVIDE, :MINUS, :NUMBER, :OPEN, :PLUS,
  :TIMES
#P"C:/Users/you/lisp/lw-calculator.lisp"

* (lw-calculator:parse-text "2 + 3 * 4")
(+ 2 (* 3 4))
NIL
NIL

* (lw-calculator:parse-text "(2 + 3) * 4")
(* (+ 2 3) 4)
NIL
NIL

* (lw-calculator:parse-text "10 - 2 - 3")
(- (- 10 2) 3)
NIL
NIL

* (lw-calculator:calculate "((1 + 2) * (3 + 4)) / 2")
21/2

* (lw-calculator:calculate "2 & 3")
;; Error (SIMPLE-ERROR): I don't know what #\& means.
```

This is from LispWorks 8.1.2, on Windows.  The first time you load the file, you'll also see a long list of the files that LispWorks loads to get `defparser` ready, which has been left out here.  After that comes the parser generator at work.  It goes through your grammar, builds a table of what to do next in every situation, and tells you which tokens it expects the lexer to supply.

The parser returns three values.  The first is the one you want.  The second is `NIL` if there was nothing wrong with the text, and `T` if there was.  The third is `NIL` unless you ask for it: it's a tree that shows which rules matched what.

The first rule names the whole grammar.  In each of the others, the list at the front says that its first symbol can be made of the rest, and the form after it says what value to return, with `$1`, `$2` and so on standing for the values of the parts.  Keywords such as `:plus` are tokens, and the lexer supplies them.

`make-lexer` returns a closure, which remembers how far it's got in the text.  Each time the parser calls it, it returns two values, the next token and its value, or `:eoi` when it comes to the end of the input.

Compare the grammar with the one you wrote for `esrap`.  This time, an `expression` can begin with another `expression`.  That's called *left recursion*, and it says directly what `build-form` had to work out: that `10 - 2 - 3` means `(10 - 2) - 3`.  An LALR parser is happy with a rule like that.  A plain PEG parser isn't, because it would call the same rule again and again, without ever reading a character.  `esrap` has a special trick to get around that, but many others don't.

`defparser` can also do something about mistakes in the text.  Before it gives up, it tries to repair them, by adding, changing or leaving out a token, and it lets you write rules of your own for going on after an error.  The LispWorks manual's chapter on the parser generator has the details.

So which should you use?  If you only have a small language to read, or you need your code to run in every Lisp, `esrap` is simpler, and needs no lexer.  If you're writing a compiler, in LispWorks, for a language with a published grammar, `defparser` will feel like home.

<ul class="pager">
  <li class="previous"><a href="/book/1-21-19-interpol/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-22-00-simple-web-app/">Next &raquo;</a><li>
</ul>
