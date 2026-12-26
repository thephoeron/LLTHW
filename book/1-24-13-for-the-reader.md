<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-24-00-documentation-introspection/">Documentation and Introspection</a></li>
  <li class="active">Printing for the Reader</li>
</ol>

## Exercise 1.24.13

# Printing for the Reader

If Lisp can read what it prints, then you have a file format, for nothing.  You can save nearly any data with `prin1`, and get it back with `read`.  There's only one trouble.  As you've just seen, both of them do what the special variables tell them, and you can't know who's been changing those.

### In the REPL

```lisp
(defun save-data (data file)
  "Write DATA to FILE, so that RESTORE-DATA can read it.  Return FILE.
Signal a PRINT-NOT-READABLE error if there's something in DATA that can't
be read back."
  (let ((text (with-standard-io-syntax
                (prin1-to-string data))))
    (with-open-file (out file :direction :output :if-exists :supersede)
      (write-string text out))
    file))

(defun restore-data (file)
  "Return the data that SAVE-DATA wrote to FILE."
  (with-open-file (in file)
    (with-standard-io-syntax
      (let ((*read-eval* nil))
        (read in)))))

(let ((*print-length* 2))
  (save-data '(:poddy 15 :clark 11 :ratio 15/11) "ages.data"))

(restore-data "ages.data")

(save-data (list :poddy #'car) "ages.data")

(restore-data "ages.data")

(let ((*read-eval* nil))
  (read-from-string "(:poddy #.(delete-file \"ages.data\"))"))

(delete-file "ages.data")
```

### What You Should See

```lisp
* (defun save-data (data file)
    "Write DATA to FILE, so that RESTORE-DATA can read it.  Return FILE.
Signal a PRINT-NOT-READABLE error if there's something in DATA that can't
be read back."
    (let ((text (with-standard-io-syntax
                  (prin1-to-string data))))
      (with-open-file (out file :direction :output :if-exists :supersede)
        (write-string text out))
      file))
SAVE-DATA

* (defun restore-data (file)
    "Return the data that SAVE-DATA wrote to FILE."
    (with-open-file (in file)
      (with-standard-io-syntax
        (let ((*read-eval* nil))
          (read in)))))
RESTORE-DATA

* (let ((*print-length* 2))
    (save-data '(:poddy 15 :clark 11 :ratio 15/11) "ages.data"))
"ages.data"

* (restore-data "ages.data")
(:PODDY 15 :CLARK 11 :RATIO 15/11)

* (save-data (list :poddy #'car) "ages.data")
;; Error (PRINT-NOT-READABLE): #<FUNCTION CAR> cannot be printed readably.

* (restore-data "ages.data")
(:PODDY 15 :CLARK 11 :RATIO 15/11)

* (let ((*read-eval* nil))
    (read-from-string "(:poddy #.(delete-file \"ages.data\"))"))
;; Error (READER-ERROR): can't read #. while *READ-EVAL* is NIL

* (delete-file "ages.data")
T
```

`with-standard-io-syntax` binds every variable that the printer and the reader use to a standard value.  Somebody had set `*print-length*` to 2, and it made no difference: all six elements are in the file.  Use it on both sides, when you write and when you read, and the two will always agree.

It also binds `*print-readably*` to true.  That tells the printer to signal an error, rather than print something that can't be read back.  So when you tried to save a function, you found out at once, and not next month, when you tried to load it.  Even better, the old file is still there.  `save-data` makes all of the text before it opens the file, so if something goes wrong, it hasn't touched anything yet.

One thing in it isn't what you want.  It binds `*read-eval*` to true as well, and as you learned in Exercise 1.3.2, that lets a file run code while it's being read.  `restore-data` turns it off again, just inside.  The second-last form shows why.  That text looks like data, and it would have deleted a file.

There's one more binding that you should know about.  Inside `with-standard-io-syntax`, `*package*` is `CL-USER`.  Symbols from other packages are written with their package's name in front, so they'll come home safely, as long as that package exists when you read them.

<ul class="pager">
  <li class="previous"><a href="/book/1-24-12-printer/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-14-undocumented/">Next &raquo;</a><li>
</ul>
