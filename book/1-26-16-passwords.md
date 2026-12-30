<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Storing Passwords</li>
</ol>

## Exercise 1.26.16

# Storing Passwords

When you write a program that users log in to, you have to store something that allows you to check their passwords.  Storing the passwords themselves puts all of your users at risk, because anyone who steals the file can read every one of them, and many people use the same password in more than one place.

A digest of the password seems like a good alternative, since it can't be reversed.  As you saw in the last exercise, though, it can still be guessed.

### In the REPL

```lisp
(ql:quickload '("babel" "ironclad") :silent t)

(defun plain-digest (password)
  "Return the SHA-256 of PASSWORD.  Don't store this!"
  (ironclad:byte-array-to-hex-string
   (ironclad:digest-sequence :sha256 (babel:string-to-octets password))))

(string= (plain-digest "lifeline") (plain-digest "lifeline"))

(find (plain-digest "lifeline")
      '("password" "123456" "lifeline" "letmein")
      :key #'plain-digest :test #'string=)

(defun store-password (password)
  "Return a string that's safe to store, and that CHECK-PASSWORD can use."
  (ironclad:pbkdf2-hash-password-to-combined-string
   (babel:string-to-octets password)
   :salt (ironclad:make-random-salt)
   :digest :sha256
   :iterations 600000))

(defun check-password (password stored)
  "Return true if PASSWORD is the one that STORED was made from."
  (ironclad:pbkdf2-check-password (babel:string-to-octets password) stored))

(defparameter *stored* (store-password "lifeline"))

*stored*

(check-password "lifeline" *stored*)

(check-password "Lifeline" *stored*)

(string= *stored* (store-password "lifeline"))
```

### What You Should See

```lisp
* (ql:quickload '("babel" "ironclad") :silent t)
("babel" "ironclad")

* (defun plain-digest (password)
    "Return the SHA-256 of PASSWORD.  Don't store this!"
    (ironclad:byte-array-to-hex-string
     (ironclad:digest-sequence :sha256 (babel:string-to-octets password))))
PLAIN-DIGEST

* (string= (plain-digest "lifeline") (plain-digest "lifeline"))
T

* (find (plain-digest "lifeline")
        '("password" "123456" "lifeline" "letmein")
        :key #'plain-digest :test #'string=)
"lifeline"

* (defun store-password (password)
    "Return a string that's safe to store, and that CHECK-PASSWORD can use."
    (ironclad:pbkdf2-hash-password-to-combined-string
     (babel:string-to-octets password)
     :salt (ironclad:make-random-salt)
     :digest :sha256
     :iterations 600000))
STORE-PASSWORD

* (defun check-password (password stored)
    "Return true if PASSWORD is the one that STORED was made from."
    (ironclad:pbkdf2-check-password (babel:string-to-octets password) stored))
CHECK-PASSWORD

* (defparameter *stored* (store-password "lifeline"))
*STORED*

* *stored*
"PBKDF2$SHA256:600000$2b7f4e03dccdd19aee4dac89f976ced7$89d969d302d09b82857c111baa704ff9f268633dc714555feab933b519b442c6"

* (check-password "lifeline" *stored*)
T

* (check-password "Lifeline" *stored*)
NIL

* (string= *stored* (store-password "lifeline"))
NIL
```

The first two examples show the problem with a plain digest.  Two users with the same password have the same digest, and by calculating the digests of a list of common passwords, you can find out which of them appear in a stolen file.  SHA-256 is also designed to be fast, so with the right hardware, it's possible to try billions of passwords in a second.

`store-password` uses a function called *PBKDF2*, which makes this kind of guessing much more expensive in two ways.  The first is the *salt*, a sequence of random octets that is combined with the password, and is different for every user.  It doesn't have to be kept secret, but it means that you get a different result every time, even for the same password, which rules out any list of digests prepared in advance.  The second is that the calculation is repeated 600,000 times.  You might wait a second or two for this when you log in, but for a thief with billions of passwords to try, it adds up to years.

<!-- To be verified by the author (2026-12-23): 600,000 iterations is the figure that OWASP recommended for PBKDF2 with SHA-256 when this was written; check it again before the book is finished. -->

The string you get back contains everything that `check-password` needs: the method, the digest it was based on, the number of iterations, the salt, and the result.  Because the number of iterations is stored along with each password, you can increase it for new passwords as computers get faster, and the old ones will continue to work.

Even when you understand how all of this works, it's safer to leave the details to a library.  A mistake in cryptography rarely causes an error, or gives you any other sign that something is wrong, and the methods in `ironclad` are ones that experts have been studying for years in search of exactly that kind of mistake.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-15-digests/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-17-arms-length/">Next &raquo;</a><li>
</ul>
