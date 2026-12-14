<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-04-00-lists/">Lists and List Operations</a></li>
  <li class="active">More Quoting</li>
</ol>

## Extra Credit Exercise 1.4.20

# More Quoting

Sometimes you want a list that is *mostly* fixed, with a few parts filled in when the code runs.  The *backquote*, `` ` ``, works like an ordinary quote, except that anything inside it preceded by a comma, `,`, is evaluated and its value inserted in its place.  A comma followed by an at-sign, `,@`, evaluates an expression that returns a list and splices its *elements* in instead.

You will use backquote most often when you write macros, much later in this book, which is why this is an Extra Credit exercise.  But it is a list-building tool first and foremost, and you can use it anywhere.

### In the REPL

```lisp
`(1 2 3)

(defparameter *n* 5)

`(1 ,*n* 3)

`(1 *n* 3)

(defparameter *more* (list 6 7))

`(1 ,*more* 8)

`(1 ,@*more* 8)

`(the answer is ,(* 6 7))
```

### What You Should See

```lisp
* `(1 2 3)
(1 2 3)

* (defparameter *n* 5)
*N*

* `(1 ,*n* 3)
(1 5 3)

* `(1 *n* 3)
(1 *N* 3)

* (defparameter *more* (list 6 7))
*MORE*

* `(1 ,*more* 8)
(1 (6 7) 8)

* `(1 ,@*more* 8)
(1 6 7 8)

* `(the answer is ,(* 6 7))
(THE ANSWER IS 42)
```

With no commas, `` `(1 2 3) `` is the same as `'(1 2 3)`.  With a comma, `` `(1 ,*n* 3) `` evaluates `*n*` and puts its value, `5`, in the list.  Leave out the comma, and the symbol `*n*` goes into the list unevaluated, just as it would with an ordinary quote.

The next two forms show the difference between `,` and `,@`.  A plain comma inserts the value of `*more*` as a single element, giving you a nested list, much like `cons` did in Exercise 1.4.2; `,@` splices its elements into the surrounding list, much like `append`.

The last form shows that you can put any expression after a comma, not just a variable.

<ul class="pager">
  <li class="previous"><a href="/book/1-04-19-quoting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-05-00-lookups-trees/">Next &raquo;</a><li>
</ul>
