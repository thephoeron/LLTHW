<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Persistence</li>
</ol>

## Exercise 2.12.1

# Persistence


The *Logic of Empire*'s labour company keeps a ledger: who signed a contract, when, and how much each labourer owes, which only ever seems to grow.  In a Lisp image, the ledger is a list of objects, and it lasts as long as the image does.  This exercise makes the point that the rest of the chapter answers: the image's data is gone when the image exits, and the only way to keep it is to write it somewhere outside, in a form that can be read back.

The REPL here starts a second Lisp with `uiop:run-program`, from Exercise 1.26.7, which stands for the program being run again tomorrow: it starts with nothing from this image.

### In the REPL

```lisp
(defparameter *ledger* (list (list "Humphrey Wingate" 0) (list "Sam Houston Jones" 120))
  "Each labourer's name and debt, in credits.")

(incf (second (first *ledger*)) 85)

*ledger*

(uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                        "--eval" "(print (boundp '*ledger*))")
                  :output :string)

(with-open-file (out "ledger.sexp" :direction :output :if-exists :supersede)
  (with-standard-io-syntax
    (print *ledger* out)))

(uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                        "--eval" "(print (with-open-file (in \"ledger.sexp\") (with-standard-io-syntax (read in))))")
                  :directory *default-pathname-defaults* :output :string)
```

### What You Should See

```lisp
* (defparameter *ledger* (list (list "Humphrey Wingate" 0) (list "Sam Houston Jones" 120))
    "Each labourer's name and debt, in credits.")
*LEDGER*

* (incf (second (first *ledger*)) 85)
85

* *ledger*
(("Humphrey Wingate" 85) ("Sam Houston Jones" 120))

* (uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                          "--eval" "(print (boundp '*ledger*))")
                    :output :string)
"
NIL "
NIL
0

* (with-open-file (out "ledger.sexp" :direction :output :if-exists :supersede)
    (with-standard-io-syntax
      (print *ledger* out)))
(("Humphrey Wingate" 85) ("Sam Houston Jones" 120))

* (uiop:run-program (list "sbcl" "--noinform" "--non-interactive"
                          "--eval" "(print (with-open-file (in \"ledger.sexp\") (with-standard-io-syntax (read in))))")
                    :directory *default-pathname-defaults* :output :string)
"
((\"Humphrey Wingate\" 85) (\"Sam Houston Jones\" 120)) "
NIL
0
```

The second Lisp knew nothing about `*ledger*`, even though this image had just changed it, because each image has its own memory, and a new one starts empty.  Once the ledger was printed to a file, another Lisp could read it back, with Wingate's new debt.  The file is the only thing the two images share.

That's the whole of persistence, and the rest of the chapter is about doing it well: deciding what has to be kept, writing it so it reads back correctly, checking it when it comes back, since a file can be changed by anyone, and choosing a form of storage that suits the data, from a text file to a database.  The two images here also show the paradigm's main idea: the data in memory is a working copy, and the stored version is the one that counts.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-00-data-persistence/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-02-validating/">Next &raquo;</a><li>
</ul>
