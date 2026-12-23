<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Streams in Memory</li>
</ol>

## Exercise 1.26.13

# Streams in Memory

When a function takes the name of a file as its argument, you can't test it without creating a file first.  A function that takes a stream is much more flexible, because it doesn't matter to the function where the stream comes from.  For characters, you can test it with the string streams from Exercise 1.2.15, and for octets, you can do the same with the `flexi-streams` library.

### In the REPL

```lisp
(ql:quickload '("fiveam" "flexi-streams") :silent t)

(defun write-envelope (name year stream)
  "Write an envelope to STREAM: a length, NAME, and two octets of YEAR."
  (write-byte (length name) stream)
  (loop for character across name
        do (write-byte (char-code character) stream))
  (write-byte (ldb (byte 8 8) year) stream)
  (write-byte (ldb (byte 8 0) year) stream))

(defun read-envelope (stream)
  "Read an envelope from STREAM, and return the name and the year."
  (let ((name (make-string (read-byte stream))))
    (dotimes (index (length name))
      (setf (char name index) (code-char (read-byte stream))))
    (values name
            (+ (* 256 (read-byte stream)) (read-byte stream)))))

(defparameter *octets*
  (flexi-streams:with-output-to-sequence (out)
    (write-envelope "Baird" 1939 out)))

*octets*

(flexi-streams:with-input-from-sequence (in *octets*)
  (read-envelope in))

(5am:test cut-short
  (5am:signals end-of-file
    (flexi-streams:with-input-from-sequence (in (subseq *octets* 0 7))
      (read-envelope in))))

(5am:run! 'cut-short)

(flexi-streams:with-output-to-sequence (out)
  (let ((text (flexi-streams:make-flexi-stream out :external-format :utf-8)))
    (write-string "ñ" text)
    (setf (flexi-streams:flexi-stream-external-format text) :latin-1)
    (write-string "ñ" text)
    (write-byte 0 text)))
```

### What You Should See

```lisp
* (ql:quickload '("fiveam" "flexi-streams") :silent t)
("fiveam" "flexi-streams")

* (defun write-envelope (name year stream)
    "Write an envelope to STREAM: a length, NAME, and two octets of YEAR."
    (write-byte (length name) stream)
    (loop for character across name
          do (write-byte (char-code character) stream))
    (write-byte (ldb (byte 8 8) year) stream)
    (write-byte (ldb (byte 8 0) year) stream))
WRITE-ENVELOPE

* (defun read-envelope (stream)
    "Read an envelope from STREAM, and return the name and the year."
    (let ((name (make-string (read-byte stream))))
      (dotimes (index (length name))
        (setf (char name index) (code-char (read-byte stream))))
      (values name
              (+ (* 256 (read-byte stream)) (read-byte stream)))))
READ-ENVELOPE

* (defparameter *octets*
    (flexi-streams:with-output-to-sequence (out)
      (write-envelope "Baird" 1939 out)))
*OCTETS*

* *octets*
#(5 66 97 105 114 100 7 147)

* (flexi-streams:with-input-from-sequence (in *octets*)
    (read-envelope in))
"Baird"
1939

* (5am:test cut-short
    (5am:signals end-of-file
      (flexi-streams:with-input-from-sequence (in (subseq *octets* 0 7))
        (read-envelope in))))
CUT-SHORT

* (5am:run! 'cut-short)

Running test CUT-SHORT .
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (flexi-streams:with-output-to-sequence (out)
    (let ((text (flexi-streams:make-flexi-stream out :external-format :utf-8)))
      (write-string "ñ" text)
      (setf (flexi-streams:flexi-stream-external-format text) :latin-1)
      (write-string "ñ" text)
      (write-byte 0 text)))
#(195 177 241 0)
```

With `with-output-to-sequence`, you get a stream that collects every octet you write to it, and returns them as a vector at the end.  `with-input-from-sequence` gives you the opposite, a stream that reads its octets from a vector.  Both `write-envelope` and `read-envelope` work the same way on these as they would on a binary file, because all they need is a stream of octets.

This also makes it easy to test the cases that are hard to set up with real files.  To find out what `read-envelope` does with a file that has been cut short, you only have to pass it the first seven octets of a valid envelope, and check that it signals `end-of-file`.

The library is named after the *flexi-stream* in the last example, which is a stream wrapped around another one that accepts both characters and octets.  You can also change its encoding at any point, so the first `ñ` is written as two octets in UTF-8, and the second as a single octet in Latin-1.  Many formats, including email, begin with a few lines of plain text that tell you which encoding the rest is in---with a flexi-stream, you can switch to that encoding as soon as you have read them.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-12-babel/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-14-bit-smasher/">Next &raquo;</a><li>
</ul>
