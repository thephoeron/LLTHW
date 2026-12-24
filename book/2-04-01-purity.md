<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-04-00-pure-functional/">Pure Functional Programming</a></li>
  <li class="active">What Purity Means</li>
</ol>

## Exercise 2.4.1

# What Purity Means


You met pure functions in Exercise 1.10.3: a function whose result depends only on its arguments.  The pure frame adds the other half of the definition.  A pure function has no *side effects*: nothing it does can be seen from outside it, except the value it returns.  It doesn't assign to a variable that outlives the call, change its arguments or anything they point to, print, read input, write files, or depend on the clock or a random number.

Everything else is fair.  A pure function can bind local variables, call other pure functions, build new lists and return them, and even, as you'll see in Exercise 2.4.12, change something private that nobody else can see.  The test is from the outside: given the same arguments, the same value, and no other trace.

### In the REPL

```lisp
(defun average (numbers)
  "Return the mean of NUMBERS.  Pure."
  (/ (reduce #'+ numbers) (length numbers)))

(defvar *total* 0
  "A running total, changed by RECORD.")

(defun record (amount)
  "Add AMOUNT to *TOTAL*, and return the new total.  Impure: it assigns."
  (incf *total* amount))

(defun shout (text)
  "Print TEXT in capitals, and return it.  Impure: it prints."
  (print (string-upcase text)))

(defun roll ()
  "Return a random number from 1 to 6.  Impure: it changes *RANDOM-STATE*."
  (1+ (random 6)))

(list (average '(1 2 3 4)) (average '(1 2 3 4)))

(list (record 5) (record 5))

(shout "waiting is")

(defun sorted (list)
  "Return a sorted copy of LIST, leaving LIST as it was.  Pure."
  (sort (copy-list list) #'<))

(let ((numbers (list 3 1 2)))
  (list (sorted numbers) numbers))
```

### What You Should See

```lisp
* (defun average (numbers)
    "Return the mean of NUMBERS.  Pure."
    (/ (reduce #'+ numbers) (length numbers)))
AVERAGE

* (defvar *total* 0
    "A running total, changed by RECORD.")
*TOTAL*

* (defun record (amount)
    "Add AMOUNT to *TOTAL*, and return the new total.  Impure: it assigns."
    (incf *total* amount))
RECORD

* (defun shout (text)
    "Print TEXT in capitals, and return it.  Impure: it prints."
    (print (string-upcase text)))
SHOUT

* (defun roll ()
    "Return a random number from 1 to 6.  Impure: it changes *RANDOM-STATE*."
    (1+ (random 6)))
ROLL

* (list (average '(1 2 3 4)) (average '(1 2 3 4)))
(5/2 5/2)

* (list (record 5) (record 5))
(5 10)

* (shout "waiting is")

"WAITING IS"
"WAITING IS"

* (defun sorted (list)
    "Return a sorted copy of LIST, leaving LIST as it was.  Pure."
    (sort (copy-list list) #'<))
SORTED

* (let ((numbers (list 3 1 2)))
    (list (sorted numbers) numbers))
((1 2 3) (3 1 2))
```

`average` gives the same answer each time; `record` gives two different answers to the same argument, because it reads and changes `*total*`.  `shout` returns the same string each time, but its result isn't all it does: the line on the screen is a side effect, and calling it twice prints twice.  `roll` is impure for a subtler reason: `random` changes `*random-state*`, the hidden state of the generator, which is why two calls can differ.

`sorted` is pure even though it calls `sort`, which is destructive, because the only thing `sort` destroys is a fresh copy that nobody else has seen.  `numbers` is unchanged afterwards.  That's the pattern from Exercise 2.2.4 seen from the other side: purity is a promise about what a function does to the world outside it, not a ban on every assignment inside it.

Most of the standard functions you know are pure: `+`, `length`, `append`, `mapcar`, `reverse`, `remove`, `subseq`, `assoc`, `string-upcase`.  The impure ones are the ones Chapter 2.2 was about, `setf`, `incf`, `push`, `nconc`, `sort`, `delete`, and everything that does input and output.

<ul class="pager">
  <li class="previous"><a href="/book/2-04-00-pure-functional/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-02-transparency/">Next &raquo;</a><li>
</ul>
