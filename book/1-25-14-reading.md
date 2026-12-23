<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Reading It Back</li>
</ol>

## Exercise 1.25.14

# Reading It Back

Writing a file is easy, because you know what you've got.  Reading one is harder.  The file might be damaged, or cut short.  It might be from next year's version of the program, or it might be a photograph of a cat.  Somebody may even have made it on purpose, to break your program.

This is where Robust Programming, from Exercise 1.19.16, earns its keep.  Assume nothing about the file, and check everything, before you use it.

### In the File

Add to the end of `catalogue.lisp`:

```lisp
(define-condition bad-catalogue (error)
  ((reason :initarg :reason :reader bad-catalogue-reason))
  (:documentation "Signalled for octets that aren't a proper catalogue.")
  (:report (lambda (condition stream)
             (format stream "This isn't a good catalogue: ~A."
                     (bad-catalogue-reason condition)))))

(defun reject (control &rest arguments)
  "Signal a BAD-CATALOGUE error, with a reason made by FORMAT."
  (error 'bad-catalogue :reason (apply #'format nil control arguments)))

(defun decode-catalogue (octets)
  "Return the list of parts in OCTETS.
Signal a BAD-CATALOGUE error if there's anything wrong with them."
  (let* ((end (max 0 (- (length octets) 4)))
         (body (subseq octets 0 end))
         (position 0))
    (labels ((take (count)
               (when (> (+ position count) end)
                 (reject "it ends too soon"))
               (prog1 (subseq body position (+ position count))
                 (incf position count)))
             (take-integer (size)
               (octets-to-integer (take size)))
             (take-name ()
               (let ((name (take (take-integer 1))))
                 (handler-case (octets-to-string name)
                   (error () (reject "a name isn't in UTF-8")))))
             (take-part ()
               (list :name (take-name)
                     :price (take-integer 4)
                     :stock (take-integer 2))))
      (unless (equalp (take 4) *signature*)
        (reject "it doesn't start with PART"))
      (let ((version (take-integer 1)))
        (unless (= version *version*)
          (reject "it's version ~D, and I only know ~D" version *version*)))
      (unless (= (octets-to-integer (subseq octets end)) (crc-32 body))
        (reject "its checksum is wrong"))
      (let ((parts (loop repeat (take-integer 2) collect (take-part))))
        (unless (= position end)
          (reject "there's something after the last part"))
        parts))))
```

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(load "octets.lisp")

(load "catalogue.lisp")

(defparameter *parts*
  '((:name "motor" :price 1850 :stock 500)
    (:name "café table" :price 12000 :stock 2)))

(defparameter *good* (catalogue:encode-catalogue *parts*))

(catalogue:decode-catalogue *good*)

(catalogue:decode-catalogue (octets:string-to-octets "Meow.  Meow?"))

(catalogue:decode-catalogue (subseq *good* 0 20))

(defun flip-bit (octets position bit)
  "Return a copy of OCTETS with one bit changed."
  (let ((copy (copy-seq octets)))
    (setf (aref copy position) (logxor (aref copy position) (ash 1 bit)))
    copy))

(catalogue:decode-catalogue (flip-bit *good* 4 1))

(defun with-new-crc (body)
  "Return BODY with a correct CRC after it, however bad BODY is."
  (octets:join (list body (octets:integer-to-octets (octets:crc-32 body) 4))))

(catalogue:decode-catalogue
 (with-new-crc (octets:octets 80 65 82 84 1 255 255)))

(5am:test round-trip
  (5am:is (equal *parts* (catalogue:decode-catalogue *good*)))
  (5am:is (null (catalogue:decode-catalogue
                 (catalogue:encode-catalogue '())))))

(5am:test every-damaged-bit
  (dotimes (position (length *good*))
    (dotimes (bit 8)
      (5am:signals catalogue:bad-catalogue
        (catalogue:decode-catalogue (flip-bit *good* position bit))))))

(5am:run! 'round-trip)

(5am:run! 'every-damaged-bit)
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (load "octets.lisp")
T

* (load "catalogue.lisp")
T

* (defparameter *parts*
    '((:name "motor" :price 1850 :stock 500)
      (:name "café table" :price 12000 :stock 2)))
*PARTS*

* (defparameter *good* (catalogue:encode-catalogue *parts*))
*GOOD*

* (catalogue:decode-catalogue *good*)
((:NAME "motor" :PRICE 1850 :STOCK 500)
 (:NAME "café table" :PRICE 12000 :STOCK 2))

* (catalogue:decode-catalogue (octets:string-to-octets "Meow.  Meow?"))
;; Error (ERROR): This isn't a good catalogue: it doesn't start with PART.

* (catalogue:decode-catalogue (subseq *good* 0 20))
;; Error (ERROR): This isn't a good catalogue: its checksum is wrong.

* (defun flip-bit (octets position bit)
    "Return a copy of OCTETS with one bit changed."
    (let ((copy (copy-seq octets)))
      (setf (aref copy position) (logxor (aref copy position) (ash 1 bit)))
      copy))
FLIP-BIT

* (catalogue:decode-catalogue (flip-bit *good* 4 1))
;; Error (ERROR): This isn't a good catalogue: it's version 3, and I only know 1.

* (defun with-new-crc (body)
    "Return BODY with a correct CRC after it, however bad BODY is."
    (octets:join (list body (octets:integer-to-octets (octets:crc-32 body) 4))))
WITH-NEW-CRC

* (catalogue:decode-catalogue
   (with-new-crc (octets:octets 80 65 82 84 1 255 255)))
;; Error (ERROR): This isn't a good catalogue: it ends too soon.

* (5am:test round-trip
    (5am:is (equal *parts* (catalogue:decode-catalogue *good*)))
    (5am:is (null (catalogue:decode-catalogue
                   (catalogue:encode-catalogue '())))))
ROUND-TRIP

* (5am:test every-damaged-bit
    (dotimes (position (length *good*))
      (dotimes (bit 8)
        (5am:signals catalogue:bad-catalogue
          (catalogue:decode-catalogue (flip-bit *good* position bit))))))
EVERY-DAMAGED-BIT

* (5am:run! 'round-trip)

Running test ROUND-TRIP ..
 Did 2 checks.
    Pass: 2 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (5am:run! 'every-damaged-bit)

Running test EVERY-DAMAGED-BIT ........................................................................................................................................................................................................................................................................................................................................
 Did 328 checks.
    Pass: 328 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

Everything goes through `take`, which won't hand out an octet that isn't there.  Because of that, no other part of the code has to worry about running off the end.  Put a check in the one place that everything has to pass through, and you can't forget it anywhere.

The order of the checks matters, too.  The signature comes first, because if it's wrong, nothing else means anything.  The version comes before the checksum, because version 2 might do its checksum differently, and "this file is too new" is far more helpful than "this file is damaged".

The file that was cut short was caught by its checksum, because the last four octets that were left weren't a checksum at all.  Then there's the file with 65,535 parts in it, and no parts.  Its checksum is perfectly good, because whoever made it worked one out.  A checksum tells you that the file is what somebody wrote.  It doesn't tell you that they were honest, or that they could count.

The caller has only one condition to handle, `bad-catalogue`, whatever went wrong.  Its report says why, for the person who has to deal with it.

`every-damaged-bit` tries every possible file with one wrong bit, all of them, and not one gets through.  You couldn't have tested that by hand, and you didn't have to think of a single example.

<ul class="pager">
  <li class="previous"><a href="/book/1-25-13-format/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-15-picture/">Next &raquo;</a><li>
</ul>
