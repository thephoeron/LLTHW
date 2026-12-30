<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Sending a Secret</li>
</ol>

## Exercise 1.28.14

# Sending a Secret

In 1977, Ron Rivest, Adi Shamir and Leonard Adleman found a way for two people to communicate in secret without having to agree on a key beforehand, which is now known as *RSA*, after their initials.  Thorby wants to send a message to Baslim, which nobody else can read.  Baslim picks two primes, and publishes their product, along with an exponent `e`, which together form his *public key*.  Anybody can encrypt a message for him, by raising it to the power of `e` modulo the product.  To decrypt it, he raises it to the power of `d`, the inverse of `e` modulo the Carmichael function of the product, which only he can calculate, because only he knows the factors.

Everything this needs is already in your library: `next-prime` to find the primes, `carmichael-lambda` and `inverse-mod` for the private exponent, and `power-mod` to encrypt and decrypt.  It works because `e` times `d` is 1 more than a multiple of the Carmichael function, so raising a message to the power of `e`, and then `d`, goes all the way around the cycle from the last three exercises, and back to where it started.

This is only for learning how the mathematics works.  Real RSA needs primes chosen with a random number generator meant for cryptography, which `random` isn't, along with careful padding of the message, and it's far too easy to get those details wrong.  Chapter 3.15 covers cryptography that you can trust.

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(defparameter *public* (* 61 53))

(defparameter *private* (inverse-mod 17 (carmichael-lambda *public*)))

(defparameter *secret* (power-mod 65 17 *public*))

(list *private* *secret*)

(power-mod *secret* *private* *public*)

(factorize *public*)

(defun text-number (text)
  "Return TEXT as a number, one octet for each character."
  (reduce (lambda (number char) (+ (* number 256) (char-code char)))
          text :initial-value 0))

(defun number-text (number)
  "Return the text that TEXT-NUMBER made into NUMBER."
  (coerce (reverse (loop until (zerop number)
                         collect (code-char (mod number 256))
                         do (setf number (floor number 256))))
          'string))

(defparameter *p* (next-prime (expt 10 20)))

(defparameter *q* (next-prime (* 3 (expt 10 20))))

(defparameter *public* (* *p* *q*))

(defparameter *private* (inverse-mod 65537 (lcm (1- *p*) (1- *q*))))

(defparameter *secret*
  (power-mod (text-number "Meet at the Sisu") 65537 *public*))

*secret*

(number-text (power-mod *secret* *private* *public*))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (defparameter *public* (* 61 53))
*PUBLIC*

* (defparameter *private* (inverse-mod 17 (carmichael-lambda *public*)))
*PRIVATE*

* (defparameter *secret* (power-mod 65 17 *public*))
*SECRET*

* (list *private* *secret*)
(413 2790)

* (power-mod *secret* *private* *public*)
65

* (factorize *public*)
(53 61)

* (defun text-number (text)
    "Return TEXT as a number, one octet for each character."
    (reduce (lambda (number char) (+ (* number 256) (char-code char)))
            text :initial-value 0))
TEXT-NUMBER

* (defun number-text (number)
    "Return the text that TEXT-NUMBER made into NUMBER."
    (coerce (reverse (loop until (zerop number)
                           collect (code-char (mod number 256))
                           do (setf number (floor number 256))))
            'string))
NUMBER-TEXT

* (defparameter *p* (next-prime (expt 10 20)))
*P*

* (defparameter *q* (next-prime (* 3 (expt 10 20))))
*Q*

* (defparameter *public* (* *p* *q*))
*PUBLIC*

* (defparameter *private* (inverse-mod 65537 (lcm (1- *p*) (1- *q*))))
*PRIVATE*

* (defparameter *secret*
    (power-mod (text-number "Meet at the Sisu") 65537 *public*))
*SECRET*

* *secret*
13988492487564210336841046712623153474460

* (number-text (power-mod *secret* *private* *public*))
"Meet at the Sisu"
```

With the primes 61 and 53, the public key is 3233 and 17, and the private exponent is 413.  The message 65 becomes 2790, which only the private exponent turns back into 65.  It also shows you the weakness straight away, since `factorize` breaks 3233 apart in no time at all, and with the factors, anyone can calculate the private exponent for themselves.

To send text, `text-number` turns each character into an octet of a single large number, which has to be smaller than the public key, since the remainders can't hold anything larger.  `number-text` reverses it, one octet at a time, starting from the last character.  The exponent 65537 is the one that almost every real RSA key uses, since it's prime, and its binary representation, a 1 followed by fifteen 0s and another 1, makes `power-mod` quick.

For the second key, Baslim calculates the Carmichael function himself, as the least common multiple of each prime minus 1, which is the rule from Exercise 1.28.11 for a product of two primes.  `carmichael-lambda` would get the same answer, but only after calling `factorize` on a number of 41 digits, which takes trial division far longer than you could ever wait, and Baslim has no reason to throw his primes away.

The Sargon's police, who don't have the primes, are stuck with `factorize`.  By Exercise 1.28.22, you will be able to break this key in under a minute, because primes of 21 digits are far too small.  Real keys use primes of more than three hundred digits each, which no known method can factorize on any ordinary computer.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-13-carmichael-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-15-jacobi/">Next &raquo;</a><li>
</ul>
