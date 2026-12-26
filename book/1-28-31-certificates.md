<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Proving That a Number Is Prime</li>
</ol>

## Extra Credit Exercise 1.28.31

# Proving That a Number Is Prime

Above the limit from Exercise 1.28.6, `primep` uses random bases, and its answer is only a probable prime.  For most purposes, that's more than good enough, but sometimes you want a proof, and preferably one that somebody else can check without having to trust your program.

In 1876, Édouard Lucas found the basis for one.  If some number `a` has an order of exactly `n` - 1 modulo `n`, then `n` is prime, because the order of any number modulo `n` divides the Carmichael function, which is never as large as `n` - 1 unless `n` is prime.  To show that the order is `n` - 1, you check that `a` to the power of `n` - 1 is 1, and that `a` to the power of (`n` - 1)/`q` isn't, for each prime factor `q` of `n` - 1.  That needs the factors of `n` - 1, and a proof that each of them is prime, which you can give in exactly the same way, all the way down to 2.  Vaughan Pratt pointed out in 1975 that the whole tree is small, and quick to check, which makes it a *certificate*.

### In the File

Create `certificates.lisp` in the `number-theory` folder:

```lisp
(in-package :number-theory)

(defun prime-certificate (n)
  "Return a certificate that N is prime, or NIL if it isn't.  A certificate
is N, a primitive root A, and the certificates of the prime factors of N - 1,
or just 2."
  (cond ((= n 2) 2)
        ((not (primep n)) nil)
        (t (let ((factors (remove-duplicates (factorize (1- n)))))
             (list n
                   (loop for a from 2
                         when (and (= 1 (power-mod a (1- n) n))
                                   (every (lambda (q)
                                            (/= 1 (power-mod a (/ (1- n) q) n)))
                                          factors))
                           return a)
                   (mapcar #'prime-certificate factors))))))

(defun check-certificate (certificate)
  "Return true if CERTIFICATE proves that its number is prime."
  (or (eql certificate 2)
      (destructuring-bind (n a certificates) certificate
        (let ((factors (mapcar (lambda (c) (if (eql c 2) 2 (first c)))
                               certificates))
              (rest (1- n)))
          (dolist (q factors)
            (loop while (zerop (mod rest q))
                  do (setf rest (/ rest q))))
          (and (= rest 1)
               (= 1 (power-mod a (1- n) n))
               (every (lambda (q) (/= 1 (power-mod a (/ (1- n) q) n))) factors)
               (every #'check-certificate certificates))))))
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(load (asdf:system-relative-pathname "number-theory" "certificates.lisp"))

(prime-certificate 1000000007)

(check-certificate (prime-certificate 1000000007))

(check-certificate '(1000000007 2 (2 (500000003 2 (2)))))

(prime-certificate 561)

(time (check-certificate (prime-certificate (next-prime (expt 10 30)))))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (load (asdf:system-relative-pathname "number-theory" "certificates.lisp"))
T

* (prime-certificate 1000000007)
(1000000007 5
 (2
  (500000003 2
   (2 (41 6 (2 (5 2 (2))))
    (148721 6 (2 (5 2 (2)) (11 2 (2 (5 2 (2)))) (13 2 (2 (3 2 (2))))))))))

* (check-certificate (prime-certificate 1000000007))
T

* (check-certificate '(1000000007 2 (2 (500000003 2 (2)))))
NIL

* (prime-certificate 561)
NIL

* (time (check-certificate (prime-certificate (next-prime (expt 10 30)))))
Evaluation took:
  0.044 seconds of real time
  0.043129 seconds of total run time (0.043129 user, 0.000000 system)
  97.73% CPU
  90,559,150 processor cycles
  47,925,024 bytes consed

T
```

`asdf:system-relative-pathname` finds `certificates.lisp` in the library's folder, wherever it is, so you don't need to know where Quicklisp put it.  The file isn't part of the system, so it's only loaded when you ask for it.

The certificate for 1000000007 says that 5 is a primitive root, and that 1000000006 is 2 times 500000003, which is prime because 2 is a primitive root for it, and so on down, through smaller and smaller primes, until every branch ends at 2.  Checking it needs nothing but `power-mod` and division, and anyone with any implementation of Lisp, or any other language, could do it in a few lines.

The forged certificate claims that 2 is a primitive root, when you saw in Exercise 1.28.12 that its order is only half of `n` - 1, and it also leaves out some of the factors of 500000002, so `check-certificate` rejects it on both counts.  561 has no certificate at all.

Finding a certificate needs the factors of `n` - 1, so for a prime of a hundred digits, you may be back to the hard problem of factorizing, although only for a number that has a good chance of being easy.  Modern methods, such as the elliptic curve primality proving of Atkin and Morain, avoid that, and can prove numbers of thousands of digits prime, while in 2002, Manindra Agrawal, Neeraj Kayal and Nitin Saxena found the first method that proves primality in polynomial time for every number, without any certificate or any unproven assumption.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-30-together/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-32-number-field-sieve/">Next &raquo;</a><li>
</ul>
