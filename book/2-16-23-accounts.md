<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-16-00-improved-text-adventure-engine/">An Improved Text Adventure Engine</a></li>
  <li class="active">Accounts and Authentication</li>
</ol>

## Extra Credit Exercise 2.16.23

# Accounts and Authentication


In the last exercise, anyone who knew a game's name could play it.  Players need *accounts*: a name and a password, so that only they can play their games.  Storing passwords is where many programs go wrong, so the rules are worth stating plainly.  Never store a password itself, because anyone who reads the database would have them all; store a *hash* of it, a value computed from the password that can't be turned back into it.  Use a hash made for passwords, which is deliberately slow, and *salted*, mixed with random data, so that two people with the same password get different hashes, and an attacker can't try guesses against all the accounts at once.  PBKDF2, from the Ironclad library, is such a hash.

`create-account` stores a name and the PBKDF2 hash of the password, which Ironclad returns as one string holding the algorithm, the number of iterations, the salt and the hash, so that checking needs nothing else.  `check-password` hashes the password the player gives, with the same salt and iterations, and compares.

### In the REPL

```lisp
(ql:quickload '("postmodern" "ironclad" "babel") :silent t)

(postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

(postmodern:query "drop table if exists accounts")

(postmodern:query "create table accounts (name text primary key, password_hash text not null)")

(defun create-account (name password)
  "Make an account for NAME, storing a salted PBKDF2 hash of PASSWORD, never PASSWORD itself."
  (postmodern:query "insert into accounts (name, password_hash) values ($1, $2)"
                    name (ironclad:pbkdf2-hash-password-to-combined-string
                          (babel:string-to-octets password) :iterations 100000))
  name)

(defun check-password (name password)
  "Return true if PASSWORD is NAME's password."
  (let ((stored (postmodern:query (:select 'password-hash :from 'accounts :where (:= 'name '$1)) name :single)))
    (and stored (ironclad:pbkdf2-check-password (babel:string-to-octets password) stored))))

(create-account "deety" "gay deceiver")

(create-account "zeb" "gay deceiver")

(list (check-password "deety" "gay deceiver") (check-password "deety" "Gay Deceiver") (check-password "nobody" "x"))

(let ((hashes (postmodern:query (:order-by (:select 'password-hash :from 'accounts) 'name) :column)))
  (list (subseq (first hashes) 0 20) (string= (first hashes) (second hashes)) (length (first hashes))))

(postmodern:disconnect-toplevel)
```

### What You Should See

```lisp
* (ql:quickload '("postmodern" "ironclad" "babel") :silent t)
("postmodern" "ironclad" "babel")

* (postmodern:connect-toplevel "ledger" "you" "secret" "localhost")

* (postmodern:query "drop table if exists accounts")
NIL

* (postmodern:query "create table accounts (name text primary key, password_hash text not null)")
NIL

* (defun create-account (name password)
    "Make an account for NAME, storing a salted PBKDF2 hash of PASSWORD, never PASSWORD itself."
    (postmodern:query "insert into accounts (name, password_hash) values ($1, $2)"
                      name (ironclad:pbkdf2-hash-password-to-combined-string
                            (babel:string-to-octets password) :iterations 100000))
    name)
CREATE-ACCOUNT

* (defun check-password (name password)
    "Return true if PASSWORD is NAME's password."
    (let ((stored (postmodern:query (:select 'password-hash :from 'accounts :where (:= 'name '$1)) name :single)))
      (and stored (ironclad:pbkdf2-check-password (babel:string-to-octets password) stored))))
CHECK-PASSWORD

* (create-account "deety" "gay deceiver")
"deety"

* (create-account "zeb" "gay deceiver")
"zeb"

* (list (check-password "deety" "gay deceiver") (check-password "deety" "Gay Deceiver") (check-password "nobody" "x"))
(T NIL NIL)

* (let ((hashes (postmodern:query (:order-by (:select 'password-hash :from 'accounts) 'name) :column)))
    (list (subseq (first hashes) 0 20) (string= (first hashes) (second hashes)) (length (first hashes))))
("PBKDF2$SHA256:100000" NIL 118)

* (postmodern:disconnect-toplevel)
NIL
```

The right password checked, a wrong one, differing only in capitals, didn't, and an account that doesn't exist was refused without an error.  The two accounts have the same password, but their stored hashes differ, because each has its own random salt; the stored string starts with the algorithm and the number of iterations, and its length is all the database reveals.  Your salts and hashes will differ from these on every run.

To put accounts into the web game, the handler would take the player's name and password with each request, or better, check them once and give the browser a session, which Hunchentoot supports, and look up the player's game by their account name rather than a name anyone could guess.  Passwords sent to a web server should travel over HTTPS, so that nobody on the way can read them, which Hunchentoot can serve with an SSL certificate.  The hundred thousand iterations make each check take a noticeable fraction of a second, which is the point: an attacker trying millions of guesses pays that cost millions of times.

### Your Own Game

Add accounts to your web game: an account for each player, a check before each request, and games stored under their players' names.  Try logging in with a wrong password, and check that it's refused.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-22-web/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-24-auto-save/">Next &raquo;</a><li>
</ul>
