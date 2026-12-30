<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Unreadable Objects</li>
</ol>

## Exercise 1.24.11

# Unreadable Objects

In Exercise 1.18.9, you saw what a function or a hash table looks like when it's printed: `#<FUNCTION CAR>`, or something like it.  Those angle brackets are a warning.  Most of what Lisp prints, it can also read.  Things in `#<...>`, it can't.

### In the REPL

```lisp
(prin1-to-string '(peewee 11 "Mars" #\M 1/3))

(read-from-string (prin1-to-string '(peewee 11 "Mars" #\M 1/3)))

(prin1-to-string #'car)

(read-from-string (prin1-to-string #'car))

(princ-to-string "Mars")

(read-from-string (princ-to-string "Mars"))

(let* ((original (list 'peewee 'kip))
       (copy (read-from-string (prin1-to-string original))))
  (list (equal original copy) (eq original copy)))
```

### What You Should See

```lisp
* (prin1-to-string '(peewee 11 "Mars" #\M 1/3))
"(PEEWEE 11 \"Mars\" #\\M 1/3)"

* (read-from-string (prin1-to-string '(peewee 11 "Mars" #\M 1/3)))
(PEEWEE 11 "Mars" #\M 1/3)
26

* (prin1-to-string #'car)
"#<FUNCTION CAR>"

* (read-from-string (prin1-to-string #'car))
;; Error (READER-ERROR): illegal sharp macro character: #\<

* (princ-to-string "Mars")
"Mars"

* (read-from-string (princ-to-string "Mars"))
MARS
4

* (let* ((original (list 'peewee 'kip))
         (copy (read-from-string (prin1-to-string original))))
    (list (equal original copy) (eq original copy)))
(T NIL)
```

Going out through the printer, and back in through the reader, is called a *round trip*.  Numbers, characters, strings, symbols, and lists of them all make it home safely.

A function doesn't.  There's no way to write down a compiled function as text, so the printer gives you a description of it.  It puts `#<` in front, and the Standard says that the reader must signal an error whenever it sees that.  This is a kindness.  The other choice would be to read something back that looks like your function, and isn't.  Hash tables, streams and packages are the same, and so are conditions.

`princ` is another way to lose something.  It leaves off the quotation marks, because it's for people, and so the string came back as a symbol, `MARS`.  There was no error to warn you this time.  When Lisp is going to read it, use `prin1`, as you learned in Chapter 1.2.

The last form shows what a round trip can't do, even when it works.  The copy is `equal` to the original, but it's a new list.  Anything that was holding on to the old one still has the old one.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-10-lisp-itself/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-12-printer/">Next &raquo;</a><li>
</ul>
