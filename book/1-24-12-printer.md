<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Modifying the Lisp Printer</li>
</ol>

## Exercise 1.24.12

# Modifying the Lisp Printer

The printer asks a family of special variables how to do its job.  You've met a few of them already, such as `*print-circle*`, in Exercise 1.4.17, and `*print-pretty*`, in Exercise 1.18.25.  Since they're special, you can bind them with `let`, and change how everything inside is printed, however deep it is.

This is what you need when you're looking inside something big.

### In the REPL

```lisp
(defparameter *cabins*
  (loop for number from 1 to 500
        collect (list :cabin number (list :berths (list :upper :lower)))))

(let ((*print-length* 3))
  (prin1-to-string *cabins*))

(let ((*print-length* 3) (*print-level* 2))
  (prin1-to-string *cabins*))

(let ((*print-case* :downcase))
  (prin1-to-string '(peewee kip "Oscar")))

(let ((*print-base* 16))
  (prin1-to-string '(255 cabin 10)))

(let ((*print-base* 16) (*print-radix* t))
  (prin1-to-string '(255 cabin 10)))

(write-to-string '(peewee 255) :case :downcase :base 2 :radix t)

(read-from-string (let ((*print-length* 3))
                    (prin1-to-string *cabins*)))
```

### What You Should See

```lisp
* (defparameter *cabins*
    (loop for number from 1 to 500
          collect (list :cabin number (list :berths (list :upper :lower)))))
*CABINS*

* (let ((*print-length* 3))
    (prin1-to-string *cabins*))
"((:CABIN 1 (:BERTHS (:UPPER :LOWER))) (:CABIN 2 (:BERTHS (:UPPER :LOWER)))
 (:CABIN 3 (:BERTHS (:UPPER :LOWER))) ...)"

* (let ((*print-length* 3) (*print-level* 2))
    (prin1-to-string *cabins*))
"((:CABIN 1 #) (:CABIN 2 #) (:CABIN 3 #) ...)"

* (let ((*print-case* :downcase))
    (prin1-to-string '(peewee kip "Oscar")))
"(peewee kip \"Oscar\")"

* (let ((*print-base* 16))
    (prin1-to-string '(255 cabin 10)))
"(FF CABIN A)"

* (let ((*print-base* 16) (*print-radix* t))
    (prin1-to-string '(255 cabin 10)))
"(#xFF CABIN #xA)"

* (write-to-string '(peewee 255) :case :downcase :base 2 :radix t)
"(peewee #b11111111)"

* (read-from-string (let ((*print-length* 3))
                      (prin1-to-string *cabins*)))
;; Error (READER-ERROR): too many dots
```

`*print-length*` is the most elements that the printer shows from any one list, and `*print-level*` is how deep it goes.  It writes `...` for what it left out in the first case, and `#` in the second.  Between them, they'll make anything fit on your screen.  It's a good idea to set both at the REPL, before you go looking around in a program with a lot of data.  Otherwise, one careless variable name can keep your terminal busy for a minute or two.

`*print-case*` changes how symbols are printed, but not strings.  `*print-base*` changes integers.  In base 16, 255 is `FF`, and that could just as well be a symbol.  `*print-radix*` puts a mark in front, so that nobody can mistake it, and the reader can read it back.

`write` and `write-to-string` take all of these as keyword arguments, if you only need them once.

The last form is the counterexample.  A shortened list can't be read back.  The Standard makes sure of that, because three dots in a row aren't a legal symbol.  Bind these variables when you're printing for yourself.  Never set them for the whole program, or one day, they'll quietly cut the end off something that you meant to keep.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-11-unreadable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-13-for-the-reader/">Next &raquo;</a><li>
</ul>
