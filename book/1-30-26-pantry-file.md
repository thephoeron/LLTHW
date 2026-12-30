<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-30-00-review/">Part One in Review</a></li>
  <li class="active">Keeping the Pantry in a File</li>
</ol>

## Exercise 1.30.26

# Keeping the Pantry in a File

Everything in the last exercise came back from files except the pantry and the diet facts, which you typed in again.  The diet facts are short, and they belong in a file of Lisp code, but the pantry changes every time someone cooks, so it's data that the planner should save and load for itself.  In Chapter 1.25 you designed a file format of your own, with a signature, a version, and a checksum to catch damage.  Do the same for the pantry.

Copy `octets.lisp`, from the end of Chapter 1.25, into your `meal-planner` folder.  It has its own package, `octets`, so it can join the system as a component of its own.  Then save this in a file called `pantry-file.lisp`.

### In the File

```lisp
;;;; pantry-file.lisp -- keeping a pantry in a file

(in-package :recipes)

(defparameter *signature* (octets:string-to-octets "PNTY")
  "The four octets that every pantry file starts with.")

(defparameter *version* 1
  "The version of the pantry file format that this code writes.")

(defun encode-shelf (ingredient amount)
  "The octets for one shelf: the length of the ingredient's name, its
name in UTF-8, and the amount as a numerator and a denominator."
  (let ((name (octets:string-to-octets (symbol-name ingredient))))
    (octets:join (list (octets:integer-to-octets (length name) 1)
                       name
                       (octets:integer-to-octets (numerator amount) 4)
                       (octets:integer-to-octets (denominator amount) 4)))))

(defun save-pantry (pantry file)
  "Write everything in PANTRY to FILE, and return the number of octets."
  (let* ((contents (funcall pantry :contents))
         (body (octets:join
                (list* *signature*
                       (octets:integer-to-octets *version* 1)
                       (octets:integer-to-octets (length contents) 2)
                       (loop for (ingredient . amount) in contents
                             collect (encode-shelf ingredient amount))))))
    (octets:save-octets
     (octets:join (list body (octets:integer-to-octets (octets:crc-32 body) 4)))
     file)))

(defun load-pantry (file)
  "Make a new pantry from the shelves saved in FILE.  The ingredients'
names are read in the current package."
  (let* ((octets (octets:load-octets file))
         (end (- (length octets) 4))
         (body (subseq octets 0 end)))
    (unless (and (equalp (subseq body 0 4) *signature*)
                 (= (aref body 4) *version*)
                 (= (octets:octets-to-integer (subseq octets end))
                    (octets:crc-32 body)))
      (error "~A isn't a pantry file, or it's been damaged." file))
    (let ((position 7)
          (stock '()))
      (flet ((next (size)
               (prog1 (subseq body position (+ position size))
                 (incf position size))))
        (dotimes (shelf (octets:octets-to-integer (subseq body 5 7)))
          (let* ((name (octets:octets-to-string
                        (next (octets:octets-to-integer (next 1)))))
                 (top (octets:octets-to-integer (next 4)))
                 (bottom (octets:octets-to-integer (next 4))))
            (push (/ top bottom) stock)
            (push (intern name) stock))))
      (apply #'make-pantry stock))))
```

The format is four octets of signature, `PNTY`, one octet of version, two octets for the number of shelves, and then each shelf in turn: the length of the ingredient's name in one octet, the name itself in UTF-8, and the amount as a numerator and a denominator of four octets each, so that 3/2 cups of milk stays 3/2.  The last four octets are the CRC-32 of everything before them.

Add `save-pantry` and `load-pantry` to the end of the export list of `recipes` in `packages.lisp`, after `read-recipe`, and add both new files to the components in `meal-planner.asd`: `octets` first, since `pantry-file` uses it, and `pantry-file` after `pantry`.

### In the File

```lisp
(defpackage :recipes
  (:use :cl)
  (:export #:define-ingredient #:ingredient-p #:category #:unit #:points
           #:make-recipe #:recipe-name #:recipe-serves
           #:recipe-ingredients #:recipe-tags
           #:*recipes* #:add-recipe #:find-recipe #:defrecipe
           #:scale-recipe #:recipe-points #:whole-servings
           #:make-pantry #:cook
           #:pantry-error #:pantry-error-ingredient
           #:not-stocked #:not-enough
           #:use-what-there-is #:do-without
           #:read-recipe #:save-pantry #:load-pantry))
```

```lisp
(asdf:defsystem "meal-planner"
  :description "A recipe and meal planner: the Term Project of Part One."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("iterate" "cl-ppcre")
  :serial t
  :components ((:file "datalog")
               (:file "octets")
               (:file "packages")
               (:file "ingredients")
               (:file "recipes")
               (:file "text")
               (:file "pantry")
               (:file "pantry-file")
               (:file "shopping")
               (:file "rules")
               (:file "planner")
               (:file "reports")
               (:file "larder")
               (:file "cookbook"))
  :in-order-to ((asdf:test-op (asdf:test-op "meal-planner/tests"))))

(asdf:defsystem "meal-planner/tests"
  :description "Tests for the meal planner."
  :author "Your Name <you@example.com>"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("meal-planner" "fiveam")
  :components ((:file "tests"))
  :perform (asdf:test-op (operation system)
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :planner
                                                          :meal-planner/tests))
               (error "The tests for the meal planner failed."))))
```

Save the files, and reload the system in the image you started in the last exercise.

### In the REPL

```lisp
(ql:quickload "meal-planner")

(save-pantry *pantry* "pantry.bin")

(octets:hex-dump (octets:load-octets "pantry.bin"))

(defparameter *saved* (load-pantry "pantry.bin"))

(sort (funcall *saved* :contents) #'string< :key #'car)

(sort (funcall *pantry* :contents) #'string< :key #'car)

(let ((octets (octets:load-octets "pantry.bin")))
  (setf (aref octets 9) (char-code #\K))
  (octets:save-octets octets "damaged.bin"))

(load-pantry "damaged.bin")
```

### What You Should See

```lisp
* (ql:quickload "meal-planner")
To load "meal-planner":
  Load 1 ASDF system:
    meal-planner
; Loading "meal-planner"
[package datalog].................................
[package octets]..................................
[package recipes].................................
[package menus]...................................
[package kitchen]....
("meal-planner")

* (save-pantry *pantry* "pantry.bin")
87

* (octets:hex-dump (octets:load-octets "pantry.bin"))
000000  50 4E 54 59 01 00 05 04 52 49 43 45 00 00 00 06  PNTY....RICE....
000010  00 00 00 01 04 45 47 47 53 00 00 00 08 00 00 00  .....EGGS.......
000020  01 07 43 41 52 52 4F 54 53 00 00 00 04 00 00 00  ..CARROTS.......
000030  01 08 54 4F 4D 41 54 4F 45 53 00 00 00 02 00 00  ..TOMATOES......
000040  00 01 08 50 4F 54 41 54 4F 45 53 00 00 00 03 00  ...POTATOES.....
000050  00 00 01 1E D4 B9 90                             .......
NIL

* (defparameter *saved* (load-pantry "pantry.bin"))
*SAVED*

* (sort (funcall *saved* :contents) #'string< :key #'car)
((CARROTS . 4) (EGGS . 8) (POTATOES . 3) (RICE . 6) (TOMATOES . 2))

* (sort (funcall *pantry* :contents) #'string< :key #'car)
((CARROTS . 4) (EGGS . 8) (POTATOES . 3) (RICE . 6) (TOMATOES . 2))

* (let ((octets (octets:load-octets "pantry.bin")))
    (setf (aref octets 9) (char-code #\K))
    (octets:save-octets octets "damaged.bin"))
87

* (load-pantry "damaged.bin")
;; Error (SIMPLE-ERROR): damaged.bin isn't a pantry file, or it's been damaged.
```

The hex dump shows the format exactly as described: `PNTY`, version 1, the number of shelves, and then each shelf, with its name readable on the right.  The shelves come out in whatever order the pantry's hash table keeps them, so yours may be in a different order from mine, which is why the two lists of contents are sorted by name before you compare them.  They match, amount for amount.

`load-pantry` reads each name back as a string, and interns it in the current package with `intern`, which is `kitchen` at the REPL, where the ingredients live.  The file stores only the names, not the package, so loading it from another package would give you different symbols with the same names, and none of them would be ingredients.  That's a choice the format makes, and the documentation string says so.

Changing one letter of one name is enough for the CRC-32 to catch it, as you saw in Exercise 1.25.12, and `load-pantry` refuses the file rather than hand you a pantry with a shelf of something nobody stocked.

Keep `pantry.bin`.  The next time you start a fresh image, `(load-pantry "pantry.bin")` gives you back the pantry you saved, and with the diet facts in a file of their own, nothing the planner needs has to be typed in again.

### Your Own Planner

Design a file format for the part of your planner that changes as it's used, with a signature, a version and a checksum, and write the functions that save and load it.  Check that what you load is what you saved, and that a damaged file is refused.  Put your household, or whatever your rules are about, in a file of Lisp code that you load after the system.

<ul class="pager">
  <li class="previous"><a href="/book/1-30-25-running/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-30-27-dated-menu/">Next &raquo;</a><li>
</ul>
