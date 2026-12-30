<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Serapeum</li>
</ol>

## Extra Credit Exercise 1.26.19

# Serapeum

*Serapeum* is a companion to Alexandria, named after the temple that housed a second, smaller library in the ancient city.  As a Lisp library, it's more than twice the size of Alexandria, and much less conservative about what it includes.  You may have used some of its functions for hash tables already, in Extra Credit Exercise 1.14.16.

### In the REPL

```lisp
(ql:quickload '("alexandria" "serapeum") :silent t)

(defun count-exports (package)
  "Return how many symbols PACKAGE exports."
  (let ((count 0))
    (do-external-symbols (symbol package count)
      (incf count))))

(count-exports :alexandria)

(count-exports :serapeum)

(serapeum:words "He seeks order, not truth.")

(serapeum:batches '(1935 1936 1937 1938 1939) 2)

(serapeum:assort '("Baird" "Pinero" "Bidwell" "Rogers" "Pratt")
                 :key (lambda (name) (char name 0)))

(serapeum:runs '(1 1 2 3 3 3))

(serapeum:partition #'evenp '(1935 1936 1937 1938 1939))

(serapeum:deltas '(1901 1912 1939))

(serapeum:string-replace-all "1939" "Died 1939, buried 1939" "1952")

(serapeum:~> "  1939 "
             (string-trim " " _)
             (parse-integer _)
             (- 1901))
```

### What You Should See

```lisp
* (ql:quickload '("alexandria" "serapeum") :silent t)
("alexandria" "serapeum")

* (defun count-exports (package)
    "Return how many symbols PACKAGE exports."
    (let ((count 0))
      (do-external-symbols (symbol package count)
        (incf count))))
COUNT-EXPORTS

* (count-exports :alexandria)
207

* (count-exports :serapeum)
502

* (serapeum:words "He seeks order, not truth.")
("He" "seeks" "order" "not" "truth")

* (serapeum:batches '(1935 1936 1937 1938 1939) 2)
((1935 1936) (1937 1938) (1939))

* (serapeum:assort '("Baird" "Pinero" "Bidwell" "Rogers" "Pratt")
                   :key (lambda (name) (char name 0)))
(("Baird" "Bidwell") ("Pinero" "Pratt") ("Rogers"))

* (serapeum:runs '(1 1 2 3 3 3))
((1 1) (2) (3 3 3))

* (serapeum:partition #'evenp '(1935 1936 1937 1938 1939))
(1936 1938)
(1935 1937 1939)

* (serapeum:deltas '(1901 1912 1939))
(1901 11 27)

* (serapeum:string-replace-all "1939" "Died 1939, buried 1939" "1952")
"Died 1952, buried 1952"

* (serapeum:~> "  1939 "
               (string-trim " " _)
               (parse-integer _)
               (- 1901))
38
```

Many of these functions give you a different way to divide up a sequence.  With `batches`, you get pieces of the same length, and whatever is left over at the end.  `assort` groups together all of the elements with the same key, while `runs` only groups elements that are next to each other.  `partition` returns two lists as separate values, one with the elements that pass a test, and one with the elements that don't.  `deltas` works on a list of numbers, and returns the first of them, followed by the difference between each number and the one before it.

`~>` is a *threading macro*, which passes a value through a series of forms from top to bottom.  You can use `_` to mark where the value goes in each form, and if you leave it out, the value becomes the first argument.  This saves you from having to read deeply nested expressions from the inside out, although some Lispers prefer to use `let*`, and give each step a name.

With over five hundred exported symbols, there is a lot in Serapeum to learn, and you also load more than twenty other systems along with it, where Alexandria loads none.  This makes little difference in a program of your own.  When you publish a library, however, everything it depends on has to be installed by everyone who uses it, and you may find that writing a short function yourself is the better option.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-18-manifest/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-20-web/">Next &raquo;</a><li>
</ul>
