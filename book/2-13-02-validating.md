<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-13-00-data-persistence/">Persistence and Databases</a></li>
  <li class="active">Validating Input</li>
</ol>

## Exercise 2.13.2

# Validating Input


Data that comes back from outside the program can't be trusted: a file may have been edited by hand, damaged, written by an older version of the program, or written by someone who means harm.  So data is *validated* when it comes in, before anything else uses it, and the problems are reported in a way that the rest of the program can handle.  Conditions, from Chapter 1.19, suit this: a condition class for invalid data, with slots that say which record and what's wrong, signalled by a function that checks each field.

The company's clerks send contracts as lines of text, with fields separated by commas: the labourer's name, the debt, and the year signed.

### In the REPL

```lisp
(define-condition invalid-record (error)
  ((line :initarg :line :reader invalid-line :documentation "The text of the record.")
   (problem :initarg :problem :reader invalid-problem :documentation "What's wrong with it."))
  (:documentation "Signalled when a record from outside the program fails validation.")
  (:report (lambda (condition stream)
             (format stream "Invalid record ~S: ~A." (invalid-line condition) (invalid-problem condition)))))

(defun parse-contract (line)
  "Return the name, debt and year from LINE, a contract as \"name,debt,year\", or signal INVALID-RECORD."
  (flet ((invalid (problem) (error 'invalid-record :line line :problem problem)))
    (let ((fields (uiop:split-string line :separator ",")))
      (unless (= (length fields) 3)
        (invalid (format nil "~D fields instead of 3" (length fields))))
      (destructuring-bind (name debt year) fields
        (let ((debt (parse-integer debt :junk-allowed t))
              (year (parse-integer year :junk-allowed t)))
          (cond ((zerop (length (string-trim " " name))) (invalid "no name"))
                ((not debt) (invalid "the debt isn't a whole number"))
                ((minusp debt) (invalid "the debt is negative"))
                ((not (and year (<= 2000 year 2200))) (invalid "the year isn't between 2000 and 2200"))
                (t (list (string-trim " " name) debt year))))))))

(parse-contract "Humphrey Wingate,85,2105")

(parse-contract "Sam Houston Jones,120")

(parse-contract "Sam Houston Jones,lots,2105")

(parse-contract " ,10,2105")

(parse-contract "Wingate,-85,2105")

(defun parse-contracts (lines)
  "Return the contracts in LINES that are valid, and a list of the problems with the rest."
  (let ((valid '()) (problems '()))
    (dolist (line lines)
      (handler-case (push (parse-contract line) valid)
        (invalid-record (condition) (push (princ-to-string condition) problems))))
    (values (nreverse valid) (nreverse problems))))

(parse-contracts '("Humphrey Wingate,85,2105" "Sam Houston Jones,120,2104" "Jones,120,3000"))
```

### What You Should See

```lisp
* (define-condition invalid-record (error)
    ((line :initarg :line :reader invalid-line :documentation "The text of the record.")
     (problem :initarg :problem :reader invalid-problem :documentation "What's wrong with it."))
    (:documentation "Signalled when a record from outside the program fails validation.")
    (:report (lambda (condition stream)
               (format stream "Invalid record ~S: ~A." (invalid-line condition) (invalid-problem condition)))))
INVALID-RECORD

* (defun parse-contract (line)
    "Return the name, debt and year from LINE, a contract as \"name,debt,year\", or signal INVALID-RECORD."
    (flet ((invalid (problem) (error 'invalid-record :line line :problem problem)))
      (let ((fields (uiop:split-string line :separator ",")))
        (unless (= (length fields) 3)
          (invalid (format nil "~D fields instead of 3" (length fields))))
        (destructuring-bind (name debt year) fields
          (let ((debt (parse-integer debt :junk-allowed t))
                (year (parse-integer year :junk-allowed t)))
            (cond ((zerop (length (string-trim " " name))) (invalid "no name"))
                  ((not debt) (invalid "the debt isn't a whole number"))
                  ((minusp debt) (invalid "the debt is negative"))
                  ((not (and year (<= 2000 year 2200))) (invalid "the year isn't between 2000 and 2200"))
                  (t (list (string-trim " " name) debt year))))))))
PARSE-CONTRACT

* (parse-contract "Humphrey Wingate,85,2105")
("Humphrey Wingate" 85 2105)

* (parse-contract "Sam Houston Jones,120")
;; Error (ERROR): Invalid record "Sam Houston Jones,120": 2 fields instead of 3.

* (parse-contract "Sam Houston Jones,lots,2105")
;; Error (ERROR): Invalid record "Sam Houston Jones,lots,2105": the debt isn't a whole number.

* (parse-contract " ,10,2105")
;; Error (ERROR): Invalid record " ,10,2105": no name.

* (parse-contract "Wingate,-85,2105")
;; Error (ERROR): Invalid record "Wingate,-85,2105": the debt is negative.

* (defun parse-contracts (lines)
    "Return the contracts in LINES that are valid, and a list of the problems with the rest."
    (let ((valid '()) (problems '()))
      (dolist (line lines)
        (handler-case (push (parse-contract line) valid)
          (invalid-record (condition) (push (princ-to-string condition) problems))))
      (values (nreverse valid) (nreverse problems))))
PARSE-CONTRACTS

* (parse-contracts '("Humphrey Wingate,85,2105" "Sam Houston Jones,120,2104" "Jones,120,3000"))
(("Humphrey Wingate" 85 2105) ("Sam Houston Jones" 120 2104))
("Invalid record \"Jones,120,3000\": the year isn't between 2000 and 2200.")
```

Each bad record was refused with a message that names the record and the problem, and `parse-contracts` kept the good ones and collected the rest, so one bad line doesn't stop the batch, and nothing slips through unnoticed.  `parse-integer` with `:junk-allowed t` returns `nil` for text that isn't a number, instead of signalling an error of its own, so the function can report the problem in its own terms.

Validation checks the *shape* of the data, here the number of fields, and its *meaning*: a debt can't be negative, and a contract can't be signed in the year 3000.  Both matter.  A record of the right shape with nonsense in it is more dangerous than a malformed one, because nothing else will notice it.  The rule of thumb is to validate as close to the edge of the program as possible, and to let only validated values past it.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-01-persistence/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-03-reading-safely/">Next &raquo;</a><li>
</ul>
