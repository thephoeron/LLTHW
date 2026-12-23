<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-26-00-essential-libraries/">Essential Lisp Libraries</a></li>
  <li class="active">Putting Them Together</li>
</ol>

## Extra Credit Exercise 1.26.18

# Putting Them Together

To finish the chapter, we will be combining several of these libraries in a small but useful program.  With `manifest`, you can record the digest of every file in a folder, and compare them with the same folder later on in order to find out which files have been changed, added, or lost.  You could use it to check a backup, for example, or to keep an eye on a folder that isn't supposed to change.

### In the File

In `~/quicklisp/local-projects/`, create a folder named `manifest`.  In it, create `manifest.asd`:

```lisp
(defsystem "manifest"
  :description "Find out which files in a folder have changed."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("alexandria" "com.inuoe.jzon" "ironclad" "local-time")
  :components ((:file "manifest"))
  :in-order-to ((test-op (test-op "manifest/tests"))))

(defsystem "manifest/tests"
  :depends-on ("manifest" "fiveam")
  :components ((:file "tests"))
  :perform (test-op (operation system)
             (unless (symbol-call :5am :run! (find-symbol* :manifest
                                                           :manifest-tests))
               (error "The tests failed."))))
```

Create `manifest.lisp`:

```lisp
(defpackage :manifest
  (:use :cl)
  (:local-nicknames (:a :alexandria) (:jzon :com.inuoe.jzon))
  (:export #:scan #:save #:restore #:compare)
  (:documentation "Record the digests of files, and compare them later."))

(in-package :manifest)

(defun digest (file)
  "Return the SHA-256 digest of FILE, in hexadecimal."
  (ironclad:byte-array-to-hex-string (ironclad:digest-file :sha256 file)))

(defun files-under (folder)
  "Return every file in FOLDER, and in the folders inside it."
  (let ((files '()))
    (uiop:collect-sub*directories
     folder t t
     (lambda (sub-folder)
       (setf files (append (uiop:directory-files sub-folder) files))))
    files))

(defun scan (folder)
  "Return a hash table from the name of each file under FOLDER to its digest."
  (let ((folder (truename (uiop:ensure-directory-pathname folder)))
        (digests (make-hash-table :test 'equal)))
    (dolist (file (files-under folder) digests)
      (setf (gethash (uiop:unix-namestring
                      (uiop:enough-pathname file folder))
                     digests)
            (digest file)))))

(defun save (digests file)
  "Write DIGESTS to FILE as JSON, with the time, and return FILE."
  (with-open-file (out file :direction :output :if-exists :supersede)
    (jzon:stringify
     (a:alist-hash-table
      (list (cons "scanned" (local-time:format-timestring
                             nil (local-time:now)
                             :timezone local-time:+utc-zone+))
            (cons "files" digests)))
     :stream out :pretty t))
  file)

(defun restore (file)
  "Return the digests that SAVE wrote to FILE, and the time it was done."
  (let* ((saved (with-open-file (in file) (jzon:parse in)))
         (digests (and (hash-table-p saved) (gethash "files" saved))))
    (check-type digests hash-table)
    (values digests
            (local-time:parse-timestring (gethash "scanned" saved)))))

(defun compare (old new)
  "Return a plist of the names that were :CHANGED, :ADDED and :LOST
between OLD and NEW, two tables of digests."
  (flet ((names (test table)
           (sort (remove-if-not test (a:hash-table-keys table)) #'string<)))
    (list :changed (names (lambda (name)
                            (a:when-let ((digest (gethash name new)))
                              (string/= digest (gethash name old))))
                          old)
          :added (names (lambda (name) (not (gethash name old))) new)
          :lost (names (lambda (name) (not (gethash name new))) old))))
```

And create `tests.lisp`:

```lisp
(defpackage :manifest-tests
  (:use :cl))

(in-package :manifest-tests)

(5am:def-suite manifest)

(5am:in-suite manifest)

(defun table (&rest alist)
  "Return a table of digests from ALIST."
  (alexandria:alist-hash-table alist :test 'equal))

(5am:test nothing-changed
  (let ((table (table '("a" . "1") '("b" . "2"))))
    (5am:is (equal '(:changed () :added () :lost ())
                   (manifest:compare table table)))))

(5am:test everything-changed
  (5am:is (equal '(:changed ("b") :added ("c") :lost ("a"))
                 (manifest:compare (table '("a" . "1") '("b" . "2"))
                                   (table '("b" . "9") '("c" . "3"))))))

(5am:test round-trip
  (uiop:with-temporary-file (:pathname file)
    (let ((table (table '("a" . "1") '("b/c" . "2"))))
      (5am:is (equalp table (manifest:restore (manifest:save table file)))))))
```

### In the REPL

```lisp
(ql:register-local-projects)

(ql:quickload "manifest" :silent t)

(asdf:test-system "manifest")

(defun write-file (file text)
  "Replace what's in FILE with TEXT."
  (ensure-directories-exist file)
  (with-open-file (out file :direction :output :if-exists :supersede)
    (write-string text out)))

(write-file "sealed/baird.txt" "1939")

(write-file "sealed/bidwell.txt" "1952")

(write-file "sealed/press/rogers.txt" "1971")

(manifest:save (manifest:scan "sealed/") "sealed.json")

(uiop:read-file-lines "sealed.json")

(write-file "sealed/bidwell.txt" "1999")

(write-file "sealed/pinero.txt" "?")

(delete-file "sealed/baird.txt")

(manifest:compare (manifest:restore "sealed.json") (manifest:scan "sealed/"))
```

### What You Should See

```lisp
* (ql:register-local-projects)
NIL

* (ql:quickload "manifest" :silent t)
("manifest")

* (asdf:test-system "manifest")
Running test suite MANIFEST
 Running test NOTHING-CHANGED .
 Running test EVERYTHING-CHANGED .
 Running test ROUND-TRIP .
 Did 3 checks.
    Pass: 3 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T

* (defun write-file (file text)
    "Replace what's in FILE with TEXT."
    (ensure-directories-exist file)
    (with-open-file (out file :direction :output :if-exists :supersede)
      (write-string text out)))
WRITE-FILE

* (write-file "sealed/baird.txt" "1939")
"1939"

* (write-file "sealed/bidwell.txt" "1952")
"1952"

* (write-file "sealed/press/rogers.txt" "1971")
"1971"

* (manifest:save (manifest:scan "sealed/") "sealed.json")
"sealed.json"

* (uiop:read-file-lines "sealed.json")
("{" "  \"scanned\": \"2026-12-23T21:29:32.753889Z\"," "  \"files\": {"
 "    \"press/rogers.txt\": \"2b5d2ba5803e6fe3a2bc08b5f3965f47a92918a9c44b8090618d5d5a2876cf8c\","
 "    \"baird.txt\": \"94ad0b5b0a595b7eaafe9404423d8543b4c8dcfc26ecffb44f6894e2ca46fd61\","
 "    \"bidwell.txt\": \"6ed701cfedb16ebd91b2d185383115c6f9ce12f2f9c744d7d605be0002109362\""
 "  }" "}")

* (write-file "sealed/bidwell.txt" "1999")
"1999"

* (write-file "sealed/pinero.txt" "?")
"?"

* (delete-file "sealed/baird.txt")
T

* (manifest:compare (manifest:restore "sealed.json") (manifest:scan "sealed/"))
(:CHANGED ("bidwell.txt") :ADDED ("pinero.txt") :LOST ("baird.txt"))
```

You will also see some messages about compiling files the first time, which have been left out here.

After you change one file, add another, and delete a third, `compare` finds all three of them.  The file in the `press` folder is still the same as it was, so it isn't mentioned at all.

Each library in this program has one clearly defined job.  UIOP finds the files, `ironclad` calculates their digests, `com.inuoe.jzon` saves them, `local-time` records when it was done, and Alexandria takes care of the small conversions in between.  What you have to write yourself is mostly the part that is unique to this program, and nearly all of it is in `compare`.

Since `compare` only works with hash tables, and never touches the file-system, you can test it with a few short strings and no files at all, as in `tests.lisp`.  Separating the logic of a program from its input and output like this makes both parts easier to test.

Several of the other decisions come from earlier exercises.  The name of each file is stored relative to the folder, with forward slashes, so you can move the folder to another computer and continue using the same manifest.  The time is stored in UTC, and `restore` checks the type of what it has read before returning it.

There are many ways to take this program further, such as giving it a command-line interface, if you have completed Chapter 1.23, or having it print a report that is easier to read than a property list.  The manifest is also more useful when you store it somewhere other than the folder it describes---anyone who can change the files in that folder could change a manifest inside it to match.

<ul class="pager">
  <li class="previous"><a href="/book/1-26-17-arms-length/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-26-19-serapeum/">Next &raquo;</a><li>
</ul>
