<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Better Random Numbers</li>
</ol>

## Extra Credit Exercise 1.26.21

# Better Random Numbers

The `random` function in the Standard, which you used in Chapter 1.6, is suitable for most purposes, but there are two things you can't count on it for.  One is getting the same sequence of numbers again on another implementation, and the other is getting numbers that are unpredictable enough to protect a secret.  These are opposite requirements, so there is a separate library for each.

### In the REPL

```lisp
(ql:quickload '("ironclad" "random-state") :silent t)

(defun roll (count seed)
  "Roll COUNT dice, always the same way for the same SEED."
  (let ((generator (random-state:make-generator :mersenne-twister-32 seed)))
    (loop repeat count
          collect (random-state:random-int generator 1 6))))

(roll 10 1939)

(roll 10 1939)

(roll 10 1940)

(defun secret-word (octets)
  "Return a secret made of that many random OCTETS, in hexadecimal."
  (ironclad:byte-array-to-hex-string (ironclad:random-data octets)))

(secret-word 16)

(secret-word 16)

(ironclad:strong-random 6)
```

### What You Should See

```lisp
* (ql:quickload '("ironclad" "random-state") :silent t)
("ironclad" "random-state")

* (defun roll (count seed)
    "Roll COUNT dice, always the same way for the same SEED."
    (let ((generator (random-state:make-generator :mersenne-twister-32 seed)))
      (loop repeat count
            collect (random-state:random-int generator 1 6))))
ROLL

* (roll 10 1939)
(6 2 2 4 4 5 2 3 4 6)

* (roll 10 1939)
(6 2 2 4 4 5 2 3 4 6)

* (roll 10 1940)
(1 1 2 2 3 5 5 5 5 1)

* (defun secret-word (octets)
    "Return a secret made of that many random OCTETS, in hexadecimal."
    (ironclad:byte-array-to-hex-string (ironclad:random-data octets)))
SECRET-WORD

* (secret-word 16)
"7fb8f7d8df3e3144d2410f8058280798"

* (secret-word 16)
"079576bc4b3e29d5f77b232fbb2271d6"

* (ironclad:strong-random 6)
5
```

Most random number generators don't produce numbers that are truly random.  They start from a number called the *seed*, and calculate each result from the one before it, in such a way that the sequence only looks random.  With `random-state`, you can choose the seed yourself, and get the same sequence every time, on any implementation.  This is especially useful for tests that use random data, such as the ones in Extra Credit Exercise 1.20.17, because you can repeat a failed test with exactly the same data while you look for the cause.

For a password, a salt, or an encryption key, a sequence that can be repeated is a weakness, since anyone who guesses the seed can calculate your secret from it.  With `random-data` from `ironclad`, you get random octets from your operating system, which collects them from sources that can't be predicted, and there is no seed for you to choose.  `strong-random` gets its numbers from the same place, but takes a limit as its argument, as `random` does.  Your own results for these examples will be different every time.

There is no way to tell the two kinds of numbers apart by looking at them, and you won't get an error for using the wrong one, so it's worth deciding which kind you need before writing any code that depends on it.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-20-web/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-00-logic-and-more-math/">Next &raquo;</a><li>
</ul>
