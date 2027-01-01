<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-03-00-literate-programming/">Literate Programming</a></li>
  <li class="active">A Literate Lisp Library</li>
</ol>

## Project 3.3.2

# A Literate Lisp Library

<!-- Every transcript below was replayed on 2026-12-31 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, pdfTeX from TeX Live 2023 with the CWEB macros from Ubuntu 24.04's texlive-extra-utils package, poppler-utils, and for Stage 7, EPUBCheck 5.4.0 and the DejaVu fonts from their 2.37 release; each stage against a snapshot of the project as it stands at the end of that stage, with an empty ASDF cache.  Stage 7 uses the cl-typesetting fork from Chapter 3.2, as it stands at the end of Extra Credit Project 3.2.5.  Object numbers, timestamps and the dots that Quicklisp prints while it loads will be different on your computer. -->

In Jubal Harshaw's household, a Fair Witness is a witness who reports exactly what she saw, and nothing more: asked what colour the house on the hill is, Anne answers that it's white on this side.  In this Project, you'll write a small library that keeps a record of observations the same way, and you'll write it five times over, as a literate program in each of the five forms that literate programming takes in Common Lisp, so that you can compare them on the same code.  Then you'll choose one, test it, essay and all, and publish its documentation as a PDF and an EPUB with the typesetter you finished in Chapter 3.2.

The library is small on purpose, about a hundred lines, so that the differences you see are the tools' and not the code's.  Its essay explains it in the order a reader needs: what the library is for, then what an observation is, then the record, then the questions you can ask it, and last, what it can't tell you.

### Requirements

* A small library, fair-witness, written as a literate program: a record of observations, each made by a named witness at a given time, which answers questions about what was observed and never about anything that wasn't
* Typeset documentation and loadable code from the same source
* Works in the interactive REPL workflow taught in this book: each definition can be compiled into a running image from the document itself, and the library loads with ASDF and Quicklisp like any other
* Has tests, which the document explains alongside the code they test, and which run with `asdf:test-system`
* The same library in each of the five forms, so that you can compare them on the same code, and one of them chosen and published, as a PDF and an EPUB, with the fork from Chapter 3.2

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The library is portable Common Lisp; nothing in this Project is implementation-specific.
* Open source: **CLWEB**, **Erudite**, **Papyrus**, **literate-lisp** and **MGL-PAX** (all MIT), with **named-readtables** (BSD); **FiveAM** (BSD), for the tests; **TeX**, for CLWEB's woven output, with the CWEB macros, which TeX Live includes, and which Ubuntu and Debian package in `texlive-extra-utils`; **poppler-utils** (GPL), as in Chapter 3.2; your fork of **cl-typesetting**, from Chapter 3.2, with everything it needs, EPUBCheck included; optionally **GNU Emacs** with **Org mode** and **polymode** (GPL), for editing Org files.
* Commercial: none.

Every library is in Quicklisp.  You'll keep the five forms side by side, each in a folder of its own under `~/fair-witness/`, and start a new Lisp for each stage, in that stage's folder, since every form defines the same package.

### Building It

#### Stage 1: The Library as an Essay, with CLWEB

CLWEB, by Alex Plotnick, is a WEB for Common Lisp: it reads a *web*, a file that holds both the essay and the program, and either *tangles* it into Lisp, which the compiler can read, or *weaves* it into TeX, which TeX can typeset.  A web is a series of numbered *sections*, each of which has a *commentary*, the part of the essay it explains, and a *code part*.  Everything before the first section is *limbo*, which CLWEB passes to TeX as it stands.  Within the web, a few *control codes*, each an `@` followed by one character, mark where each part starts:

* `@*` starts a *starred* section, a major one, whose title runs up to the first period, and `@` followed by a space starts an ordinary one
* `@l` starts the code part of a section that goes straight into the program, in the order it appears
* `@<` and `@>` name a piece of code, which another section can use by name, before or after it's defined, and which a section defines with `@<name@>=`; a name can be shortened to its first few words with `...`, once it's been given in full
* `@e` marks a form that CLWEB evaluates while it reads the web, as well as tangling it, such as `defpackage` and `in-package`, so that the rest of the web is read in the right package
* `|...|` in the commentary sets a piece of Lisp, such as a function's name, in the program's typeface

Named sections are what let a web explain a function in the order that makes sense to a reader rather than to the compiler.  `testify`, in section 5 of the web below, is a filter of three conditions; the essay can show its shape first, with each condition as a name that says what it means, and define each one afterwards, in a section of its own.

##### In the File

Make a folder called `fair-witness` in your home folder, and a folder called `clweb` inside it.  In `~/fair-witness/clweb/`, create `fair-witness.clw`:

```
% The Fair Witness, a literate program in CLWEB.

@*The Fair Witness. A fair witness, in Jubal Harshaw's household, is a
witness who reports exactly what she saw, and nothing more.  Asked what
colour a house on a hill is, Anne answers that it's white on this side.
This library keeps a record of observations the same way: each one is
something that one witness saw, from one side of its subject, at one time,
and the record answers questions only with what was observed.

The library is one package, with a record of observations, a way to add
to it, and four ways to ask it questions.

@l
@e
(defpackage #:fair-witness
  (:use #:cl)
  (:export #:make-record #:observe #:testify #:statement
           #:unobserved-sides #:disagreements
           #:observation #:observation-witness #:observation-subject
           #:observation-property #:observation-value #:observation-side
           #:observation-time)
  (:documentation "A record of observations, each made by a named witness
from one side of its subject at one time, which answers questions only
with what was observed."))
@e
(in-package #:fair-witness)

@*Observations. An observation says who saw what, which property of it,
what the property was seen to be, from which side, and when.  It has
readers for each of its slots, and no writers, since an observation never
changes once it's made.

@l
(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
            :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
            :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
             :documentation "Which property of the subject was observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at one time."))

@ An observation prints as what it says, so that a list of them can be
read at the REPL.

@l
(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
    (format stream "~A: ~A ~(~A~) ~S from the ~(~A~)"
            (observation-witness observation)
            (observation-subject observation)
            (observation-property observation)
            (observation-value observation)
            (observation-side observation))))

@*The record. The record is a vector that only grows.  An observation is
never corrected, only added to, since a witness who later sees something
different has made a second observation, not corrected the first.

@l
(defun make-record ()
  "Return a new, empty record of observations."
  (make-array 0 :adjustable t :fill-pointer 0))

(defun observe (record witness subject property value
                &key (side :front) (time (get-universal-time)))
  "Add to RECORD that WITNESS saw PROPERTY of SUBJECT to be VALUE, from
SIDE, at TIME, and return the new observation.  Nothing already in the
record changes: an observation is never corrected, only added to."
  (let ((observation (make-instance 'observation
                                    :witness witness :subject subject
                                    :property property :value value
                                    :side side :time time)))
    (vector-push-extend observation record)
    observation))

@*Testimony. Asking the record a question means asking what was seen,
and the answer is the observations themselves, not a conclusion drawn
from them.  When nobody saw anything, the answer is nothing at all.

@l
(defun testify (record subject property &key witness side)
  "Return the observations in RECORD of PROPERTY of SUBJECT, oldest
first, made by WITNESS and from SIDE if they're given.  Return NIL if
there are none: the record never answers with what nobody saw."
  (remove-if-not (lambda (observation)
                   (and @<|observation| is of |property| of |subject|@>
                        @<|observation| is by |witness|, if one was given@>
                        @<|observation| is from |side|, if one was given@>))
                 (coerce record 'list)))

@ @<|observation| is of |property| of |subject|@>=
(string= subject (observation-subject observation))
(eq property (observation-property observation))

@ @<|observation| is by |witness|...@>=
(or (null witness)
    (string= witness (observation-witness observation)))

@ @<|observation| is from |side|...@>=
(or (null side)
    (eq side (observation-side observation)))

@ A fair witness doesn't say that the house is white; she says that it's
white on this side.  |statement| puts an observation the same way.

@l
(defun statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as ~A saw it."
          (observation-subject observation)
          (observation-property observation)
          (observation-value observation)
          (observation-side observation)
          (observation-witness observation)))

@*What the record can't say. Two questions are about the limits of the
record: which sides of a subject nobody has seen, and where witnesses
saw different things from the same side.  The record answers both
without deciding anything: it doesn't guess what the other sides look
like, or which witness was right.

@l
(defun unobserved-sides (record subject property sides)
  "Return the members of SIDES from which nobody in RECORD has observed
PROPERTY of SUBJECT: what the record can't say anything about."
  (remove-if (lambda (side) (testify record subject property :side side))
             sides))

(defun disagreements (record subject property)
  "Return the pairs of observations in RECORD of PROPERTY of SUBJECT,
made from the same side, that saw different values.  The record doesn't
decide which of each pair is right."
  (let ((observations (testify record subject property))
        (pairs '()))
    (loop for (first . rest) on observations
          do (dolist (second rest)
               (when (and (eq (observation-side first) (observation-side second))
                          (not (equal (observation-value first)
                                      (observation-value second))))
                 (push (list first second) pairs))))
    (nreverse pairs)))

@*Index.
```

The package lists its exports in one place, at the top.  You might expect each section to add its own exported symbols to a named section of exports, and CLWEB can do that, but not inside a form marked with `@e`: CLWEB evaluates that form while it reads the web, before any named section has been defined, so the package it makes has no exports, and SBCL warns that the package varies from its definition when the tangled `defpackage` is loaded into the same image.  It's the first sign of something that this whole chapter turns on: a literate program is read by two readers, a person and a compiler, and each step between the essay and the program is a place where the two can disagree.

##### In the REPL

Start your Lisp in `~/fair-witness/clweb/`.  `load-web` tangles the web in memory, and loads the result into the image, without writing a file, so you can work on a web the same way that you've worked on every other file in this book:

```lisp
(ql:quickload "clweb")

(use-package "CLWEB")

(load-web "fair-witness")

(let ((record (fair-witness:make-record)))
  (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
  (fair-witness:observe record "Duke" "the house" :colour :grey :side :south)
  (mapcar #'fair-witness:statement
          (fair-witness:testify record "the house" :colour)))
```

##### What You Should See

```lisp
* (ql:quickload "clweb")
To load "clweb":
  Load 1 ASDF system:
    clweb
; Loading "clweb"
[package clweb]...................................
..................................................
[package clweb/asdf]
("clweb")

* (use-package "CLWEB")
T

* (load-web "fair-witness")
T

* (let ((record (fair-witness:make-record)))
    (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
    (fair-witness:observe record "Duke" "the house" :colour :grey :side :south)
    (mapcar #'fair-witness:statement
            (fair-witness:testify record "the house" :colour)))
("the house's colour is white on the south side, as Anne saw it."
 "the house's colour is grey on the south side, as Duke saw it.")
```

Fair Witnesses don't decide which of two witnesses is right, and neither does the library: it reports both observations.  When you change a section of the web, call `load-web` again, and the image has the new definitions.

To ship the library, you'll want a Lisp file that anyone can compile without CLWEB.  `tangle-file` writes it, and compiles it.

```lisp
(tangle-file "fair-witness")
```

##### What You Should See

```lisp
* (tangle-file "fair-witness")
#P"/home/you/fair-witness/clweb/fair-witness.fasl"
NIL
NIL
```

##### On the Command Line

```
$ head -8 fair-witness.lisp
```

##### What You Should See

```
$ head -8 fair-witness.lisp
;;;; TANGLED WEB FROM "fair-witness.clw". DO NOT EDIT.

(DEFPACKAGE #:FAIR-WITNESS
  (:USE #:CL)
  (:EXPORT #:MAKE-RECORD
           #:OBSERVE
           #:TESTIFY
           #:STATEMENT
```

The tangled file says at its top that you mustn't edit it, and means it: it's an intermediate file, written afresh from the web every time, and any change you make to it is lost the next time you tangle.  That's where tangling costs the most.  When `compile-file` warns about a function in the tangled file, the warning names a line of `fair-witness.lisp`, not of the web, and you have to find the same code in the web yourself before you fix it; when you're in a hurry, it's tempting to fix the tangled file instead, and to lose the fix.

Now weave the web into TeX, and typeset it.

##### In the REPL

```lisp
(weave "fair-witness")

(uiop:copy-file (asdf:system-relative-pathname "clweb" "clwebmac.tex")
                "clwebmac.tex")
```

##### What You Should See

```lisp
* (weave "fair-witness")
; weaving web from /home/you/fair-witness/clweb/fair-witness.clw:
; weaving sections to /home/you/fair-witness/clweb/fair-witness.tex
;  0 *1 *2 3 *4 *5 6 7 8 9 *10 *11
; writing the index to /home/you/fair-witness/clweb/fair-witness.idx
#P"/home/you/fair-witness/clweb/fair-witness.tex"

* (uiop:copy-file (asdf:system-relative-pathname "clweb" "clwebmac.tex")
                  "clwebmac.tex")
NIL
```

The numbers that `weave` prints are the sections it wove, with a star before each starred one.  The TeX it writes uses the macros in `clwebmac.tex`, which comes with CLWEB, and which TeX needs to find in the same folder as the web; `asdf:system-relative-pathname` finds it wherever Quicklisp put CLWEB.

##### On the Command Line

```
$ pdftex -interaction=batchmode fair-witness.tex; ls fair-witness.*
$ pdftotext -layout -l 1 fair-witness.pdf - | head -12
```

##### What You Should See

```
$ pdftex -interaction=batchmode fair-witness.tex; ls fair-witness.*
This is pdfTeX, Version 3.141592653-2.6-1.40.25 (TeX Live 2023/Debian) (preloaded format=pdftex)
entering extended mode
fair-witness.clw
fair-witness.fasl
fair-witness.idx
fair-witness.lisp
fair-witness.log
fair-witness.pdf
fair-witness.scn
fair-witness.tex
fair-witness.toc

$ pdftotext -layout -l 1 fair-witness.pdf - | head -12
§1    FAIR-WITNESS                                                                  THE FAIR WITNESS       1

1. The Fair Witness. A fair witness, in Jubal Harshaw’s household, is a witness who reports exactly
what she saw, and nothing more. Asked what colour a house on a hill is, Anne answers that it’s white on
this side. This library keeps a record of observations the same way: each one is something that one witness
saw, from one side of its subject, at one time, and the record answers questions only with what was observed.
  The library is one package, with a record of observations, a way to add to it, and four ways to ask it
questions.
(defpackage #:fair-witness
   (:use #:cl)
   (:export #:make-record #:observe #:testify #:statement
            #:unobserved-sides #:disagreements
```

`pdftex` typesets plain TeX straight into a PDF.  Open `fair-witness.pdf`, and you'll see the essay as Knuth's tools set it: each section numbered, the code in the middle of its commentary, each use of a named section shown by its name and the number of the section that defines it, a list of the named sections, with the section that defines each one and the sections that use it, and an index of every function, class and method that the program defines, with the sections they appear in.

#### Stage 2: Documentation in Comments, with Erudite

Erudite, by Mariano Montone, takes the opposite approach to tangling: the program stays an ordinary Lisp file, which your editor, your compiler and your debugger all work on as they always have, and the essay goes in its comments.  Erudite reads the file and writes the comments out as prose and the code as code, as LaTeX, Sphinx or Markdown.  In its own syntax, a block comment, `#| ... |#`, holds a passage of the essay, with *directives* such as `@section` that start with an `@`, and a line comment, `;;`, between two forms is a paragraph of its own.

##### In the File

Make a folder called `erudite` in `~/fair-witness/`, and in it, create `fair-witness.lisp`:

```lisp
;;; The Fair Witness, a literate program in Erudite.

#|
@section The Fair Witness

A fair witness, in Jubal Harshaw's household, is a witness who reports
exactly what she saw, and nothing more.  Asked what colour a house on a
hill is, Anne answers that it's white on this side.  This library keeps
a record of observations the same way: each one is something that one
witness saw, from one side of its subject, at one time, and the record
answers questions only with what was observed.
|#

(defpackage #:fair-witness
  (:use #:cl)
  (:export #:make-record #:observe #:testify #:statement
           #:unobserved-sides #:disagreements
           #:observation #:observation-witness #:observation-subject
           #:observation-property #:observation-value #:observation-side
           #:observation-time)
  (:documentation "A record of observations, each made by a named witness
from one side of its subject at one time, which answers questions only
with what was observed."))

(in-package #:fair-witness)

#|
@section Observations

An observation says who saw what, which property of it, what the
property was seen to be, from which side, and when.  It has readers for
each of its slots, and no writers, since an observation never changes
once it's made.
|#

(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
            :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
            :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
             :documentation "Which property of the subject was observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at one time."))

;; An observation prints as what it says, so that a list of them can be
;; read at the REPL.

(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
    (format stream "~A: ~A ~(~A~) ~S from the ~(~A~)"
            (observation-witness observation)
            (observation-subject observation)
            (observation-property observation)
            (observation-value observation)
            (observation-side observation))))

#|
@section The record

The record is a vector that only grows.  An observation is never
corrected, only added to, since a witness who later sees something
different has made a second observation, not corrected the first.
|#

(defun make-record ()
  "Return a new, empty record of observations."
  (make-array 0 :adjustable t :fill-pointer 0))

(defun observe (record witness subject property value
                &key (side :front) (time (get-universal-time)))
  "Add to RECORD that WITNESS saw PROPERTY of SUBJECT to be VALUE, from
SIDE, at TIME, and return the new observation.  Nothing already in the
record changes: an observation is never corrected, only added to."
  (let ((observation (make-instance 'observation
                                    :witness witness :subject subject
                                    :property property :value value
                                    :side side :time time)))
    (vector-push-extend observation record)
    observation))

#|
@section Testimony

Asking the record a question means asking what was seen, and the answer
is the observations themselves, not a conclusion drawn from them.  When
nobody saw anything, the answer is nothing at all.
|#

(defun testify (record subject property &key witness side)
  "Return the observations in RECORD of PROPERTY of SUBJECT, oldest
first, made by WITNESS and from SIDE if they're given.  Return NIL if
there are none: the record never answers with what nobody saw."
  (remove-if-not (lambda (observation)
                   (and (string= subject (observation-subject observation))
                        (eq property (observation-property observation))
                        (or (null witness)
                            (string= witness (observation-witness observation)))
                        (or (null side)
                            (eq side (observation-side observation)))))
                 (coerce record 'list)))

;; A fair witness doesn't say that the house is white; she says that it's
;; white on this side.  STATEMENT puts an observation the same way.

(defun statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as ~A saw it."
          (observation-subject observation)
          (observation-property observation)
          (observation-value observation)
          (observation-side observation)
          (observation-witness observation)))

#|
@section What the record can't say

Two questions are about the limits of the record: which sides of a
subject nobody has seen, and where witnesses saw different things from
the same side.  The record answers both without deciding anything: it
doesn't guess what the other sides look like, or which witness was right.
|#

(defun unobserved-sides (record subject property sides)
  "Return the members of SIDES from which nobody in RECORD has observed
PROPERTY of SUBJECT: what the record can't say anything about."
  (remove-if (lambda (side) (testify record subject property :side side))
             sides))

(defun disagreements (record subject property)
  "Return the pairs of observations in RECORD of PROPERTY of SUBJECT,
made from the same side, that saw different values.  The record doesn't
decide which of each pair is right."
  (let ((observations (testify record subject property))
        (pairs '()))
    (loop for (first . rest) on observations
          do (dolist (second rest)
               (when (and (eq (observation-side first) (observation-side second))
                          (not (equal (observation-value first)
                                      (observation-value second))))
                 (push (list first second) pairs))))
    (nreverse pairs)))
```

It's the same code as the web, in the same order, and the same essay, cut to fit around the code.  The only thing that's missing is the named sections: `testify` has to be written out whole, with its three conditions in place, since there's nothing to tangle.

##### In the REPL

Start your Lisp in `~/fair-witness/erudite/`.  The file is ordinary Lisp, so `load` reads it as it stands; then `erudite` writes its documentation out as Markdown:

```lisp
(ql:quickload "erudite")

(load "fair-witness.lisp")

(let ((record (fair-witness:make-record)))
  (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
  (fair-witness:unobserved-sides record "the house" :colour
                                 '(:north :south :east :west)))

(erudite:erudite #p"fair-witness.md" "fair-witness.lisp" :output-type :markdown)
```

##### What You Should See

```lisp
* (ql:quickload "erudite")
To load "erudite":
  Load 1 ASDF system:
    erudite
; Loading "erudite"
..................................................
[package alexandria]..............................
[package alexandria-2]............................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package cl-fad]..................................
[package path]....................................
[package cl-ppcre]................................
..................................................
[package split-sequence]..........................
[package cl-template].............................
[package cl-template-template-symbols]............
[package log4cl.package-setup]....................
[package log4cl-impl].............................
..................................................
[package log].....................................
[package com.google.base].........................
[package swank-loader]............................
[package swank/backend]...........................
[package swank/backend]...........................
[package swank/rpc]...............................
[package swank/rpc]...............................
[package swank/match].............................
[package swank/match].............................
[package swank-mop]...............................
[package swank-mop]...............................
[package swank]...................................
[package swank]...................................
[package swank/source-path-parser]................
[package swank/source-file-cache].................
[package swank/sbcl]..............................
[package swank/gray]..............................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package usocket].................................
[package swank-client]............................
[package erudite]...................
("erudite")

* (load "fair-witness.lisp")
T

* (let ((record (fair-witness:make-record)))
    (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
    (fair-witness:unobserved-sides record "the house" :colour
                                   '(:north :south :east :west)))
(:NORTH :EAST :WEST)

* (erudite:erudite #p"fair-witness.md" "fair-witness.lisp" :output-type :markdown)
```

`erudite` writes the file and returns no value, so there's nothing after it but the next prompt.

##### On the Command Line

```
$ head -24 fair-witness.md
```

##### What You Should See

```
$ head -24 fair-witness.md
The Fair Witness, a literate program in Erudite.


# The Fair Witness


A fair witness, in Jubal Harshaw's household, is a witness who reports
exactly what she saw, and nothing more.  Asked what colour a house on a
hill is, Anne answers that it's white on this side.  This library keeps
a record of observations the same way: each one is something that one
witness saw, from one side of its subject, at one time, and the record
answers questions only with what was observed.

```lisp

(defpackage #:fair-witness
  (:use #:cl)
  (:export #:make-record #:observe #:testify #:statement
           #:unobserved-sides #:disagreements
           #:observation #:observation-witness #:observation-subject
           #:observation-property #:observation-value #:observation-side
           #:observation-time)
  (:documentation "A record of observations, each made by a named witness
from one side of its subject at one time, which answers questions only
```

The comment on the first line of the file became the first line of the documentation, each `@section` a heading, and each run of code between two comments a block of Lisp.  What you can't do with Erudite is what named sections did for you in Stage 1: the essay has to follow the order of the code, since the code is the file, and the compiler reads it top to bottom.  For a library like this one, that costs almost nothing, since its code is in a sensible order already; for a program whose clearest explanation starts in the middle, it's the whole difference between a literate program and a well-commented one.

#### Stage 3: Markdown as Source, with Papyrus

Lisp lets you change what its reader accepts, as you saw with reader macros in Chapter 1.11, so in Lisp, there's no need to tangle at all: if the reader can be taught to skip the prose, the essay can be loaded as it stands.  Papyrus, by TANIGUCHI Masaya, does exactly that for Markdown.  It defines a readtable, `papyrus:md-syntax`, in which a newline is a reader macro; and the first newline it reads takes over the rest of the file, keeps the lines inside every code block fenced with ` ```lisp `, and reads them as Lisp.  Everything else, the headings, the paragraphs and any other kind of block, is never read at all.

A Markdown file can't start with a fenced code block and still switch the readtable, since the readtable has to be switched before the code blocks are read.  So a Papyrus document starts with a few lines of ordinary Lisp, indented by four spaces, which Markdown shows as code and Lisp reads as Lisp: the package, `in-package`, and `named-readtables:in-readtable`, from the named-readtables library, which switches the readtable for the rest of the file, as `in-package` switches the package.

##### In the File

Make a folder called `papyrus` in `~/fair-witness/`, and in it, create `fair-witness.md`:

````markdown
    (defpackage #:fair-witness
      (:use #:cl)
      (:export #:make-record #:observe #:testify #:statement
               #:unobserved-sides #:disagreements
               #:observation #:observation-witness #:observation-subject
               #:observation-property #:observation-value #:observation-side
               #:observation-time)
      (:documentation "A record of observations, each made by a named witness
    from one side of its subject at one time, which answers questions only
    with what was observed."))
    (in-package #:fair-witness)
    (named-readtables:in-readtable papyrus:md-syntax)

# The Fair Witness

A fair witness, in Jubal Harshaw's household, is a witness who reports
exactly what she saw, and nothing more.  Asked what colour a house on a
hill is, Anne answers that it's white on this side.  This library keeps
a record of observations the same way: each one is something that one
witness saw, from one side of its subject, at one time, and the record
answers questions only with what was observed.

The library is one package, `fair-witness`, which the lines at the top
of this document define, before they tell Lisp to read the rest of it
as Markdown.  It has a record of observations, a way to add to it, and
four ways to ask it questions.

## Observations

An observation says who saw what, which property of it, what the
property was seen to be, from which side, and when.  It has readers for
each of its slots, and no writers, since an observation never changes
once it's made.

```lisp
(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
            :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
            :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
             :documentation "Which property of the subject was observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at one time."))
```

An observation prints as what it says, so that a list of them can be
read at the REPL.

```lisp
(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
    (format stream "~A: ~A ~(~A~) ~S from the ~(~A~)"
            (observation-witness observation)
            (observation-subject observation)
            (observation-property observation)
            (observation-value observation)
            (observation-side observation))))
```

## The Record

The record is a vector that only grows.  An observation is never
corrected, only added to, since a witness who later sees something
different has made a second observation, not corrected the first.

```lisp
(defun make-record ()
  "Return a new, empty record of observations."
  (make-array 0 :adjustable t :fill-pointer 0))

(defun observe (record witness subject property value
                &key (side :front) (time (get-universal-time)))
  "Add to RECORD that WITNESS saw PROPERTY of SUBJECT to be VALUE, from
SIDE, at TIME, and return the new observation.  Nothing already in the
record changes: an observation is never corrected, only added to."
  (let ((observation (make-instance 'observation
                                    :witness witness :subject subject
                                    :property property :value value
                                    :side side :time time)))
    (vector-push-extend observation record)
    observation))
```

## Testimony

Asking the record a question means asking what was seen, and the answer
is the observations themselves, not a conclusion drawn from them.  When
nobody saw anything, the answer is nothing at all.

```lisp
(defun testify (record subject property &key witness side)
  "Return the observations in RECORD of PROPERTY of SUBJECT, oldest
first, made by WITNESS and from SIDE if they're given.  Return NIL if
there are none: the record never answers with what nobody saw."
  (remove-if-not (lambda (observation)
                   (and (string= subject (observation-subject observation))
                        (eq property (observation-property observation))
                        (or (null witness)
                            (string= witness (observation-witness observation)))
                        (or (null side)
                            (eq side (observation-side observation)))))
                 (coerce record 'list)))
```

A fair witness doesn't say that the house is white; she says that it's
white on this side.  `statement` puts an observation the same way.

```lisp
(defun statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as ~A saw it."
          (observation-subject observation)
          (observation-property observation)
          (observation-value observation)
          (observation-side observation)
          (observation-witness observation)))
```

## What the Record Can't Say

Two questions are about the limits of the record: which sides of a
subject nobody has seen, and where witnesses saw different things from
the same side.  The record answers both without deciding anything: it
doesn't guess what the other sides look like, or which witness was right.

```lisp
(defun unobserved-sides (record subject property sides)
  "Return the members of SIDES from which nobody in RECORD has observed
PROPERTY of SUBJECT: what the record can't say anything about."
  (remove-if (lambda (side) (testify record subject property :side side))
             sides))

(defun disagreements (record subject property)
  "Return the pairs of observations in RECORD of PROPERTY of SUBJECT,
made from the same side, that saw different values.  The record doesn't
decide which of each pair is right."
  (let ((observations (testify record subject property))
        (pairs '()))
    (loop for (first . rest) on observations
          do (dolist (second rest)
               (when (and (eq (observation-side first) (observation-side second))
                          (not (equal (observation-value first)
                                      (observation-value second))))
                 (push (list first second) pairs))))
    (nreverse pairs)))
```
````

Every heading, paragraph and code block of the essay is ordinary Markdown, which any Markdown viewer shows as a document, and GitHub shows as the project's page if you call the file `README.md`.

ASDF, from Chapter 1.12, only knows how to compile files of the types it's told about, and a Markdown file isn't one of them, so the system definition defines a component class of its own, `md`, which is an ordinary Lisp source file whose type is `md`.  When ASDF compiles it, `compile-file` reads it with the standard readtable until the header switches to Papyrus's.

Create `fair-witness.asd`:

```lisp
;;; The Fair Witness, written in Markdown and loaded with Papyrus.

(defclass md (cl-source-file)
  ((type :initform "md"))
  (:documentation "A Markdown document that Papyrus loads as Lisp source."))

(defsystem "fair-witness"
  :description "A record of observations that never says more than was seen."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("papyrus" "named-readtables")
  :components ((:md "fair-witness")))
```

##### In the REPL

Start your Lisp in `~/fair-witness/papyrus/`.  The folder isn't one that Quicklisp searches, so tell ASDF about the system first, with `asdf:load-asd`; in Stage 7, you'll move the library to where Quicklisp finds it by itself.

```lisp
(asdf:load-asd (truename "fair-witness.asd"))

(ql:quickload "fair-witness")

(let ((record (fair-witness:make-record)))
  (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
  (fair-witness:observe record "Duke" "the house" :colour :grey :side :south)
  (fair-witness:disagreements record "the house" :colour))
```

##### What You Should See

```lisp
* (asdf:load-asd (truename "fair-witness.asd"))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {120327DEC3}>

* (ql:quickload "fair-witness")
To load "fair-witness":
  Load 1 ASDF system:
    fair-witness
; Loading "fair-witness"
[package papyrus/src/reader]......................
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package papyrus/src/papyrus].....................
[package fair-witness]
("fair-witness")

* (let ((record (fair-witness:make-record)))
    (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
    (fair-witness:observe record "Duke" "the house" :colour :grey :side :south)
    (fair-witness:disagreements record "the house" :colour))
((#<FAIR-WITNESS:OBSERVATION Anne: the house colour :WHITE from the south>
  #<FAIR-WITNESS:OBSERVATION Duke: the house colour :GREY from the south>))
```

The library loaded from its essay, with nothing in between, and the essay is still a document that anyone can read.  While you're writing it, you can send any code block to your Lisp from your editor, with SLIME or Sly in Emacs, or whatever your editor uses, just as you'd send a form from a Lisp file, and compile one definition at a time into the running image, as you did in Chapter 2.11.

Papyrus has one restriction, which you'll find as soon as you make a mistake.  Its reader macro reads every code block in the document as a single form, `(progn ...)`, so it can't say which block an error is in.  To see it, make a copy of the document with one closing parenthesis missing, from the end of `make-record`, and load it.

##### On the Command Line

`sed`'s `0,/.../s//.../` replaces the first match of a pattern and leaves the rest of the file alone:

```
$ sed '0,/:fill-pointer 0))/s//:fill-pointer 0)/' fair-witness.md > broken.md
```

##### In the REPL

```lisp
(load "broken.md")
```

##### What You Should See

```lisp
* (load "broken.md")
;; Error (INPUT-ERROR-IN-LOAD): READ error during LOAD:  end of file on #<dynamic-extent STRING-INPUT-STREAM (unavailable) from "(progn (...">  (in form starting at line: 12, column: 53, position: 614)
```

The reader reached the end of the file without finding the parenthesis that closes the `progn`, and says that the form it was reading starts at line 12, which is the `in-readtable` line of the header: the whole of the essay is that one form.  In a document this short, you can find the mistake by eye; in a long one, the error gives you nowhere to start looking.  Reading the whole document as one form has a second cost, too: every block is read before any of them is evaluated, so an `in-package` in a code block, or a reader conditional that depends on a feature that an earlier block adds, doesn't do what it would do in a Lisp file.  You'll write a reader without either restriction in Extra Credit Project 3.3.4.

#### Stage 4: Org Files, with literate-lisp

If you live in Emacs, the essay you'd rather write is an Org file, and literate-lisp, by Xu Jingtao, reads Org files as Lisp source, the way Papyrus reads Markdown.  An Org file has to start with `# ` for literate-lisp to read it, since its readtable makes `#` followed by a space the start of Org text; from there, it reads every block between `#+BEGIN_SRC lisp` and `#+END_SRC` as Lisp, *one form at a time*, and skips everything else.  In Emacs, polymode lets you edit each code block in Lisp mode, inside the Org file, and evaluate it with SLIME or Sly; and Org's own export turns the same file into HTML, LaTeX or a PDF.

Org also lets you set *properties* on a heading, which apply to everything under it, and literate-lisp uses one of them, `literate-load`, to decide whether the blocks under a heading are loaded at all: `yes`, `no`, or the name of a feature, which loads them only when that feature is in `*features*`.  So the tests can live in the same document as the code, under a heading of their own whose blocks only load when you ask for them.

##### In the File

Make a folder called `org` in `~/fair-witness/`, and in it, create `fair-witness.org`:

```
# -*- mode: org -*-
#+TITLE: The Fair Witness
#+PROPERTY: literate-load yes

* The Fair Witness

A fair witness, in Jubal Harshaw's household, is a witness who reports
exactly what she saw, and nothing more.  Asked what colour a house on a
hill is, Anne answers that it's white on this side.  This library keeps
a record of observations the same way: each one is something that one
witness saw, from one side of its subject, at one time, and the record
answers questions only with what was observed.

The library is one package, ~fair-witness~.  It has a record of
observations, a way to add to it, and four ways to ask it questions.

#+BEGIN_SRC lisp
(defpackage #:fair-witness
  (:use #:cl)
  (:export #:make-record #:observe #:testify #:statement
           #:unobserved-sides #:disagreements
           #:observation #:observation-witness #:observation-subject
           #:observation-property #:observation-value #:observation-side
           #:observation-time)
  (:documentation "A record of observations, each made by a named witness
from one side of its subject at one time, which answers questions only
with what was observed."))

(in-package #:fair-witness)
#+END_SRC

** Observations

An observation says who saw what, which property of it, what the
property was seen to be, from which side, and when.  It has readers for
each of its slots, and no writers, since an observation never changes
once it's made.

#+BEGIN_SRC lisp
(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
            :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
            :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
             :documentation "Which property of the subject was observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at one time."))
#+END_SRC

An observation prints as what it says, so that a list of them can be
read at the REPL.

#+BEGIN_SRC lisp
(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
    (format stream "~A: ~A ~(~A~) ~S from the ~(~A~)"
            (observation-witness observation)
            (observation-subject observation)
            (observation-property observation)
            (observation-value observation)
            (observation-side observation))))
#+END_SRC

** The Record

The record is a vector that only grows.  An observation is never
corrected, only added to, since a witness who later sees something
different has made a second observation, not corrected the first.

#+BEGIN_SRC lisp
(defun make-record ()
  "Return a new, empty record of observations."
  (make-array 0 :adjustable t :fill-pointer 0))

(defun observe (record witness subject property value
                &key (side :front) (time (get-universal-time)))
  "Add to RECORD that WITNESS saw PROPERTY of SUBJECT to be VALUE, from
SIDE, at TIME, and return the new observation.  Nothing already in the
record changes: an observation is never corrected, only added to."
  (let ((observation (make-instance 'observation
                                    :witness witness :subject subject
                                    :property property :value value
                                    :side side :time time)))
    (vector-push-extend observation record)
    observation))
#+END_SRC

** Testimony

Asking the record a question means asking what was seen, and the answer
is the observations themselves, not a conclusion drawn from them.  When
nobody saw anything, the answer is nothing at all.

#+BEGIN_SRC lisp
(defun testify (record subject property &key witness side)
  "Return the observations in RECORD of PROPERTY of SUBJECT, oldest
first, made by WITNESS and from SIDE if they're given.  Return NIL if
there are none: the record never answers with what nobody saw."
  (remove-if-not (lambda (observation)
                   (and (string= subject (observation-subject observation))
                        (eq property (observation-property observation))
                        (or (null witness)
                            (string= witness (observation-witness observation)))
                        (or (null side)
                            (eq side (observation-side observation)))))
                 (coerce record 'list)))
#+END_SRC

A fair witness doesn't say that the house is white; she says that it's
white on this side.  ~statement~ puts an observation the same way.

#+BEGIN_SRC lisp
(defun statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as ~A saw it."
          (observation-subject observation)
          (observation-property observation)
          (observation-value observation)
          (observation-side observation)
          (observation-witness observation)))
#+END_SRC

** What the Record Can't Say

Two questions are about the limits of the record: which sides of a
subject nobody has seen, and where witnesses saw different things from
the same side.  The record answers both without deciding anything: it
doesn't guess what the other sides look like, or which witness was right.

#+BEGIN_SRC lisp
(defun unobserved-sides (record subject property sides)
  "Return the members of SIDES from which nobody in RECORD has observed
PROPERTY of SUBJECT: what the record can't say anything about."
  (remove-if (lambda (side) (testify record subject property :side side))
             sides))

(defun disagreements (record subject property)
  "Return the pairs of observations in RECORD of PROPERTY of SUBJECT,
made from the same side, that saw different values.  The record doesn't
decide which of each pair is right."
  (let ((observations (testify record subject property))
        (pairs '()))
    (loop for (first . rest) on observations
          do (dolist (second rest)
               (when (and (eq (observation-side first) (observation-side second))
                          (not (equal (observation-value first)
                                      (observation-value second))))
                 (push (list first second) pairs))))
    (nreverse pairs)))
#+END_SRC

* Tests
:PROPERTIES:
:literate-load: test
:END:

The tests are part of the same document, under a heading of their own,
which literate-lisp only loads when ~:test~ is in ~*features*~.  They use
FiveAM, which has to be loaded first, and a record of the house on the
hill, seen by three witnesses.

#+BEGIN_SRC lisp
(fiveam:def-suite fair-witness
  :description "Every test of the Fair Witness.")

(fiveam:in-suite fair-witness)

(defun the-house ()
  "A record of the house on the hill, seen by three witnesses."
  (let ((record (make-record)))
    (observe record "Anne" "the house" :colour :white :side :south :time 1)
    (observe record "Jubal" "the house" :colour :white :side :south :time 2)
    (observe record "Duke" "the house" :colour :grey :side :south :time 3)
    record))

(fiveam:test unobserved-sides
  "The sides nobody saw are the ones the record can't speak for."
  (fiveam:is (equal '(:north :east :west)
                    (unobserved-sides (the-house) "the house" :colour
                                      '(:north :south :east :west)))))
#+END_SRC
```

The package is defined in a code block of its own, like any other code, since literate-lisp reads one form at a time, and `in-package` takes effect for every block after it.

literate-lisp adds a component type to ASDF, `:org`, once it's loaded, so the system definition asks ASDF to load it before it reads the components, with `:defsystem-depends-on`, from Chapter 2.29.  Create `fair-witness.asd`:

```lisp
;;; The Fair Witness, written in Org and loaded with literate-lisp.

(defsystem "fair-witness"
  :description "A record of observations that never says more than was seen."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :defsystem-depends-on ("literate-lisp")
  :components ((:org "fair-witness")))
```

##### In the REPL

Start your Lisp in `~/fair-witness/org/`:

```lisp
(asdf:load-asd (truename "fair-witness.asd"))

(ql:quickload "fair-witness")

(let ((record (fair-witness:make-record)))
  (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
  (fair-witness:statement (first (fair-witness:testify record "the house" :colour))))
```

##### What You Should See

```lisp
* (asdf:load-asd (truename "fair-witness.asd"))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {1205483D53}>

* (ql:quickload "fair-witness")
To load "fair-witness":
  Load 1 ASDF system:
    fair-witness
; Loading "fair-witness"
[package fair-witness]
("fair-witness")

* (let ((record (fair-witness:make-record)))
    (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
    (fair-witness:statement (first (fair-witness:testify record "the house" :colour))))
"the house's colour is white on the south side, as Anne saw it."
```

Now load the tests too.  They need FiveAM, which isn't a dependency of the library, and `:test` in `*features*`, which you can add for one load by binding `*features*` around it; `:force t` makes ASDF compile the document again, rather than use the compiled file it already has, which was compiled without the tests.

```lisp
(ql:quickload "fiveam")

(let ((*features* (cons :test *features*)))
  (asdf:load-system "fair-witness" :force t))

(fiveam:run! 'fair-witness::fair-witness)
```

##### What You Should See

```lisp
* (ql:quickload "fiveam")
To load "fiveam":
  Load 1 ASDF system:
    fiveam
; Loading "fiveam"
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]............
("fiveam")

* (let ((*features* (cons :test *features*)))
    (asdf:load-system "fair-witness" :force t))
T

* (fiveam:run! 'fair-witness::fair-witness)

Running test suite FAIR-WITNESS
 Running test UNOBSERVED-SIDES .
 Did 1 check.
    Pass: 1 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

If you need a plain Lisp file after all, for someone who doesn't use literate-lisp, `tangle-org-file` writes one, with the blocks that `*features*` says to load, and nothing else; it needs the Org file's full pathname, which `truename` gives you.

```lisp
(literate-lisp:tangle-org-file (truename "fair-witness.org"))
```

##### What You Should See

```lisp
* (literate-lisp:tangle-org-file (truename "fair-witness.org"))
T
```

##### On the Command Line

```
$ head -6 fair-witness.lisp; grep -c fiveam fair-witness.lisp
```

##### What You Should See

```
$ head -6 fair-witness.lisp; grep -c fiveam fair-witness.lisp
;;; This file is automatically generated from file `fair-witness.org'.
;;; Please read file `fair-witness.org' to find out the usage and implementation detail of this source file.

(defpackage #:fair-witness
  (:use #:cl)
  (:export #:make-record #:observe #:testify #:statement
0
```

`grep -c` counts the lines that match, and none of the tangled file mentions FiveAM, since the tests weren't loaded when it was tangled.

#### Stage 5: Documentation from the Code, with MGL-PAX

Every tool so far has put the essay first, and the code inside it.  MGL-PAX, by Gábor Melis, turns that around: the documentation is written in the code, as docstrings, which you met in Chapter 1.24, and as *sections*, and MGL-PAX generates it as Markdown or HTML, from the definitions in the running image.  A section, made with `defsection`, has a title, some prose, and a list of the definitions it documents, each with a *locative* that says what kind of definition it is, such as `function`, `class` or `(reader observation)`; every symbol in the list is exported from the package as well, so the package's exports and its documentation can't drift apart.

What MGL-PAX adds that none of the other tools has is *transcripts*.  A code block in a docstring marked `cl-transcript` is a piece of a REPL session, forms followed by what they printed and returned, and when MGL-PAX generates the documentation, it runs every transcript again, and signals an error if any of them no longer gives the result that the documentation shows.  It's the same check that this book makes on its own transcripts, and the reason the examples in a library's documentation are so often wrong is that nobody makes it.

##### In the File

Make a folder called `pax` in `~/fair-witness/`, and in it, create `fair-witness.lisp`:

```lisp
;;; The Fair Witness, documented from its own definitions with MGL-PAX.

(defpackage #:fair-witness
  (:use #:cl #:mgl-pax)
  (:documentation "A record of observations, each made by a named witness
from one side of its subject at one time, which answers questions only
with what was observed."))

(in-package #:fair-witness)

(defsection @fair-witness (:title "The Fair Witness")
  "A fair witness, in Jubal Harshaw's household, is a witness who
  reports exactly what she saw, and nothing more.  Asked what colour a
  house on a hill is, Anne answers that it's white on this side.  This
  library keeps a record of observations the same way: each one is
  something that one witness saw, from one side of its subject, at one
  time, and the record answers questions only with what was observed.

  ```cl-transcript
  (let ((record (make-record)))
    (observe record \"Anne\" \"the house\" :colour :white :side :south)
    (mapcar #'statement (testify record \"the house\" :colour)))
  => (\"the house's colour is white on the south side, as Anne saw it.\")
  ```"
  (@observations section)
  (@testimony section))

(defsection @observations (:title "Observations")
  "An observation never changes once it's made, and the record only
  grows."
  (observation class)
  (observation-witness (reader observation))
  (observation-subject (reader observation))
  (observation-property (reader observation))
  (observation-value (reader observation))
  (observation-side (reader observation))
  (observation-time (reader observation))
  (make-record function)
  (observe function))

(defsection @testimony (:title "Testimony")
  "The record answers questions only with what was observed, and says
  so when nobody saw anything."
  (testify function)
  (statement function)
  (unobserved-sides function)
  (disagreements function))

(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
            :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
            :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
             :documentation "Which property of the subject was observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at one time."))

(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
    (format stream "~A: ~A ~(~A~) ~S from the ~(~A~)"
            (observation-witness observation)
            (observation-subject observation)
            (observation-property observation)
            (observation-value observation)
            (observation-side observation))))

(defun make-record ()
  "Return a new, empty record of observations."
  (make-array 0 :adjustable t :fill-pointer 0))

(defun observe (record witness subject property value
                &key (side :front) (time (get-universal-time)))
  "Add to RECORD that WITNESS saw PROPERTY of SUBJECT to be VALUE, from
SIDE, at TIME, and return the new observation.  Nothing already in the
record changes: an observation is never corrected, only added to."
  (let ((observation (make-instance 'observation
                                    :witness witness :subject subject
                                    :property property :value value
                                    :side side :time time)))
    (vector-push-extend observation record)
    observation))

(defun testify (record subject property &key witness side)
  "Return the observations in RECORD of PROPERTY of SUBJECT, oldest
first, made by WITNESS and from SIDE if they're given.  Return NIL if
there are none: the record never answers with what nobody saw."
  (remove-if-not (lambda (observation)
                   (and (string= subject (observation-subject observation))
                        (eq property (observation-property observation))
                        (or (null witness)
                            (string= witness (observation-witness observation)))
                        (or (null side)
                            (eq side (observation-side observation)))))
                 (coerce record 'list)))

(defun statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as ~A saw it."
          (observation-subject observation)
          (observation-property observation)
          (observation-value observation)
          (observation-side observation)
          (observation-witness observation)))

(defun unobserved-sides (record subject property sides)
  "Return the members of SIDES from which nobody in RECORD has observed
PROPERTY of SUBJECT: what the record can't say anything about."
  (remove-if (lambda (side) (testify record subject property :side side))
             sides))

(defun disagreements (record subject property)
  "Return the pairs of observations in RECORD of PROPERTY of SUBJECT,
made from the same side, that saw different values.  The record doesn't
decide which of each pair is right."
  (let ((observations (testify record subject property))
        (pairs '()))
    (loop for (first . rest) on observations
          do (dolist (second rest)
               (when (and (eq (observation-side first) (observation-side second))
                          (not (equal (observation-value first)
                                      (observation-value second))))
                 (push (list first second) pairs))))
    (nreverse pairs)))
```

The package no longer lists its exports, since the sections export what they document.  The rest of the file is the code as it's been since Stage 2, docstrings and all, without the essay between the definitions; the essay's main idea is in the first section's docstring, with an example of it as a transcript.

##### In the REPL

Start your Lisp in `~/fair-witness/pax/`.  MGL-PAX keeps everything you need to generate documentation in a system of its own, `mgl-pax/document`, so that a library that only defines sections doesn't have to load it:

```lisp
(ql:quickload "mgl-pax")

(load "fair-witness.lisp")

(fair-witness:statement
 (first (let ((record (fair-witness:make-record)))
          (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
          (fair-witness:testify record "the house" :colour))))

(ql:quickload "mgl-pax/document")

(with-open-file (stream "fair-witness.md" :direction :output :if-exists :supersede)
  (mgl-pax:document fair-witness::@fair-witness :stream stream :format :markdown)
  (truename stream))
```

##### What You Should See

```lisp
* (ql:quickload "mgl-pax")
To load "mgl-pax":
  Load 1 ASDF system:
    mgl-pax
; Loading "mgl-pax"
[package editor-hints.named-readtables]...........
[package pythonic-string-reader]..................
.......
("mgl-pax")

* (load "fair-witness.lisp")
T

* (fair-witness:statement
   (first (let ((record (fair-witness:make-record)))
            (fair-witness:observe record "Anne" "the house" :colour :white :side :south)
            (fair-witness:testify record "the house" :colour))))
"the house's colour is white on the south side, as Anne saw it."

* (ql:quickload "mgl-pax/document")
To load "mgl-pax/document":
  Load 1 ASDF system:
    mgl-pax/document
; Loading "mgl-pax/document"
[package alexandria]..............................
[package alexandria-2]............................
[package trivial-with-current-source-form]........
[package esrap]...................................
[package split-sequence]..........................
[package 3bmd-grammar]............................
[package 3bmd-ext]................................
[package 3bmd]....................................
..................................................
[package html-encode].............................
[package colorize]................................
[package abbrev]..................................
[package clhs-lookup].............................
[package r5rs-lookup].............................
[package elisp-lookup]............................
[package 3bmd-code-blocks]........................
[package 3bmd-math]...............................
[package md5].....................................
[package swank-loader]............................
[package swank/backend]...........................
[package swank/backend]...........................
[package swank/rpc]...............................
[package swank/rpc]...............................
[package swank/match].............................
[package swank/match].............................
[package swank-mop]...............................
[package swank-mop]...............................
[package swank]...................................
[package swank]...................................
[package swank/source-path-parser]................
[package swank/source-file-cache].................
[package swank/sbcl]..............................
[package swank/gray]..............................
..................................................
.............................
("mgl-pax/document")

* (with-open-file (stream "fair-witness.md" :direction :output :if-exists :supersede)
    (mgl-pax:document fair-witness::@fair-witness :stream stream :format :markdown)
    (truename stream))
#P"/home/you/fair-witness/pax/fair-witness.md"
```

##### On the Command Line

MGL-PAX's Markdown has an HTML anchor before every heading and definition, so that other documentation can link to them, and `grep -v` leaves those out, so that you can read the rest; `cat -s` squeezes the blank lines they leave into one:

```
$ grep -v '^<a id' fair-witness.md | cat -s | head -34
```

##### What You Should See

```
$ grep -v '^<a id' fair-witness.md | cat -s | head -34

# The Fair Witness

## Table of Contents

- [1 Observations][7288]

- [2 Testimony][239b]

###### \[in package FAIR-WITNESS\]

A fair witness, in Jubal Harshaw's household, is a witness who
reports exactly what she saw, and nothing more.  Asked what colour a
house on a hill is, Anne answers that it's white on this side.  This
library keeps a record of observations the same way: each one is
something that one witness saw, from one side of its subject, at one
time, and the record answers questions only with what was observed.

```common-lisp
(let ((record (make-record)))
  (observe record "Anne" "the house" :colour :white :side :south)
  (mapcar #'statement (testify record "the house" :colour)))
=> ("the house's colour is white on the south side, as Anne saw it.")
```

## 1 Observations

An observation never changes once it's made, and the record only
grows.

- \[class\] **OBSERVATION**

    One thing that one witness saw, from one side, at one time.
```

The transcript is in the documentation, as a code block of Common Lisp, along with a table of contents, the package, and an entry for each definition, with its kind, its arguments and its docstring.

Now change the library, and see what happens to the documentation.  Say that you decide that a statement reads better ending "as seen by Anne" than "as Anne saw it"; redefine `statement` at the REPL, as you would while working on it, and generate the documentation again:

```lisp
(defun fair-witness:statement (observation)
  "Return what a fair witness would say about OBSERVATION, as a string,
qualified by the side it was seen from."
  (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as seen by ~A."
          (fair-witness:observation-subject observation)
          (fair-witness:observation-property observation)
          (fair-witness:observation-value observation)
          (fair-witness:observation-side observation)
          (fair-witness:observation-witness observation)))

(mgl-pax:document fair-witness::@fair-witness :stream nil :format :markdown)
```

##### What You Should See

```lisp
* (defun fair-witness:statement (observation)
    "Return what a fair witness would say about OBSERVATION, as a string,
  qualified by the side it was seen from."
    (format nil "~A's ~(~A~) is ~(~A~) on the ~(~A~) side, as seen by ~A."
            (fair-witness:observation-subject observation)
            (fair-witness:observation-property observation)
            (fair-witness:observation-value observation)
            (fair-witness:observation-side observation)
            (fair-witness:observation-witness observation)))
FAIR-WITNESS:STATEMENT

* (mgl-pax:document fair-witness::@fair-witness :stream nil :format :markdown)
;; Error (TRANSCRIPTION-VALUES-CONSISTENCY-ERROR): Transcription error: Readable value"(\"the house's colour is white on the south side, as Anne saw it.\")"in source is not EQUAL to"(\"the house's colour is white on the south side, as seen by Anne.\")".Form:"(let ((record (make-record)))  (observe record \"Anne\" \"the house\" :colour :white :side :south)  (mapcar #'statement (testify record \"the house\" :colour)))"  [While documenting (FAIR-WITNESS::@FAIR-WITNESS MGL-PAX:SECTION)]
```

MGL-PAX refused to write documentation that's no longer true, and said which transcript and which value were wrong.  What it can't do is explain why the library is the way it is: a section's prose is attached to a list of definitions, so it can describe them, but it can't put them in an order of its own, or show a function being built up piece by piece, as an essay does.  For a library's reference documentation, that's exactly right; for the explanation of a hard algorithm, it isn't enough.

#### Stage 6: Testing the Essay

Of the five forms, the Markdown document of Stage 3 suits the way you've worked in this book best: it's the essay, it loads as it stands, from the REPL and from ASDF, and it's in the markup that your typesetter from Chapter 3.2 already reads.  So that's the form you'll finish, starting with its tests.

A literate program's tests belong in the essay too, beside the code they test, for the same reason the rest of it does: a reader who wants to know what `testify` promises can read the tests that hold it to the promise.  Papyrus can't separate them, though, since it loads every Lisp block in a document, and the library itself shouldn't need FiveAM; literate-lisp's `literate-load` property is the feature you'd need, and Papyrus doesn't have it.  So the tests go in a second document, `tests.md`, which explains them section by section in the same order as the library's own, and a second system loads it and runs it with FiveAM, from Chapter 1.20, as Chapter 2.29 showed you for tests in Lisp files.

The essay makes promises of another kind, too: its examples.  A document that says `(testify record "the house" :colour)` returns a certain list makes a claim about the code, and the claim goes out of date as soon as the code changes, unless something checks it, as MGL-PAX's transcripts do.  So the library's document gets an example, in a fenced block marked `example` rather than `lisp`, which Papyrus doesn't load; and the tests find every such block in the document, run it, and check that it still gives the value after its arrow.

##### In the File

In `~/fair-witness/papyrus/fair-witness.md`, replace the last sentence of the first section, which now leads into an example:

````markdown
as Markdown.  It has a record of observations, a way to add to it, and
four ways to ask it questions.  Here's what Anne would say about the
house, which is what the rest of this document builds up to:

```example
(let ((record (make-record)))
  (observe record "Anne" "the house" :colour :white :side :south)
  (mapcar #'statement (testify record "the house" :colour)))
=> ("the house's colour is white on the south side, as Anne saw it.")
```

An `example` block isn't loaded with the rest, since it isn't marked as
Lisp; the tests run it instead, and check that it still gives the value
after its arrow.
````

In `fair-witness.asd`, replace the library's system, so that testing it runs the tests' system:

```lisp
(defsystem "fair-witness"
  :description "A record of observations that never says more than was seen."
  :author "Your Name <you@example.org>"
  :version "0.1.0"
  :license "MIT"
  :depends-on ("papyrus" "named-readtables")
  :components ((:md "fair-witness"))
  :in-order-to ((test-op (test-op "fair-witness/tests"))))
```

And add the tests' system at the end:

```lisp
(defsystem "fair-witness/tests"
  :description "The tests of the Fair Witness, and of the examples in its document."
  :author "Your Name <you@example.org>"
  :license "MIT"
  :depends-on ("fair-witness" "fiveam")
  :components ((:md "tests"))
  :perform (test-op (op c)
             (uiop:symbol-call :fair-witness/tests :run-tests)))
```

In the same folder, create `tests.md`:

````markdown
    (defpackage #:fair-witness/tests
      (:use #:cl #:fair-witness #:fiveam)
      (:export #:run-tests))
    (in-package #:fair-witness/tests)
    (named-readtables:in-readtable papyrus:md-syntax)

# Testing the Fair Witness

These tests use FiveAM, and a record of the house on the hill, seen by
three witnesses, two of whom agree.  They're in a document of their own,
beside the library's, because Papyrus loads every Lisp block in a
document, and the library itself shouldn't need FiveAM.

```lisp
(def-suite fair-witness
  :description "Every test of the Fair Witness.")

(in-suite fair-witness)

(defun run-tests ()
  "Run every test of the Fair Witness, and return true if they all pass."
  (run! 'fair-witness))

(defun the-house ()
  "A record of the house on the hill, seen by three witnesses."
  (let ((record (make-record)))
    (observe record "Anne" "the house" :colour :white :side :south :time 1)
    (observe record "Jubal" "the house" :colour :white :side :south :time 2)
    (observe record "Duke" "the house" :colour :grey :side :south :time 3)
    (observe record "Anne" "the house" :roof :slate :side :south :time 4)
    record))
```

## Observations and the Record

The record only grows: observing again adds to it, and leaves every
earlier observation as it was.

```lisp
(test the-record-only-grows
  "Observing never changes what was observed before."
  (let* ((record (the-house))
         (before (testify record "the house" :roof)))
    (observe record "Jubal" "the house" :roof :tin :side :south :time 5)
    (is (eq (first before) (first (testify record "the house" :roof))))
    (is (= 2 (length (testify record "the house" :roof))))))
```

## Testimony

Testimony is only what was seen: the observations that match, oldest
first, and nothing at all about a side that nobody saw, or a subject
that nobody looked at.

```lisp
(test testimony-is-only-what-was-seen
  "Testimony holds the observations that match, oldest first, and
nothing about sides that nobody saw."
  (let ((record (the-house)))
    (is (equal '("Anne" "Jubal" "Duke")
               (mapcar #'observation-witness (testify record "the house" :colour))))
    (is (equal '("Anne")
               (mapcar #'observation-witness
                       (testify record "the house" :colour :witness "Anne"))))
    (is (null (testify record "the house" :colour :side :north)))
    (is (null (testify record "the barn" :colour)))))

(test statements-are-qualified
  "A statement says which side was seen, and by whom."
  (is (string= "the house's colour is white on the south side, as Anne saw it."
               (statement (first (testify (the-house) "the house" :colour))))))
```

## What the Record Can't Say

```lisp
(test unobserved-sides
  "The sides nobody saw are the ones the record can't speak for."
  (is (equal '(:north :east :west)
             (unobserved-sides (the-house) "the house" :colour
                               '(:north :south :east :west)))))

(test disagreements
  "Witnesses who saw different values from the same side disagree, and
the record keeps both."
  (let ((pairs (disagreements (the-house) "the house" :colour)))
    (is (= 2 (length pairs)))
    (is (every (lambda (pair) (string= "Duke" (observation-witness (second pair))))
               pairs))))
```

## The Examples in the Document

Every `example` block in `fair-witness.md` is a form, followed by a line
that starts with `=>` and gives the value the form returns, as Lisp
prints it.  This test finds them all, reads each form in the
`fair-witness` package, evaluates it, and checks that it still prints as
the document says, so that the essay can't promise anything the library
doesn't do.

```lisp
(defun document-examples (pathname)
  "Return each example block in the Markdown document at PATHNAME, as a
list of (FORM-TEXT EXPECTED-TEXT).  A carriage return at the end of a
line is ignored, so that the document reads the same with either kind of
line ending."
  (let ((examples '()) (lines nil) (in-example nil))
    (dolist (line (mapcar (lambda (line) (string-right-trim '(#\Return) line))
                          (uiop:read-file-lines pathname)))
      (cond ((string= line "```example")
             (setf in-example t lines '()))
            ((and in-example (string= line "```"))
             (let* ((all (reverse lines))
                    (arrow (position-if (lambda (line) (uiop:string-prefix-p "=> " line)) all)))
               (push (list (format nil "~{~A~^~%~}" (subseq all 0 arrow))
                           (format nil "~{~A~^~%~}"
                                   (cons (subseq (nth arrow all) 3) (nthcdr (1+ arrow) all))))
                     examples))
             (setf in-example nil))
            (in-example (push line lines))))
    (nreverse examples)))

(test examples-run-as-printed
  "Every example in the library's document returns the value it shows."
  (let ((*package* (find-package "FAIR-WITNESS")))
    (dolist (example (document-examples
                      (asdf:system-relative-pathname "fair-witness" "fair-witness.md")))
      (destructuring-bind (form expected) example
        (is (string= expected (prin1-to-string (eval (read-from-string form))))
            "The example ~S no longer returns ~A." form expected)))))
```
````

`document-examples` reads the library's document line by line, and takes the carriage return off the end of each line before it looks at it, so that the tests read the document the same way whether it was saved with Windows's line endings or with Linux's; Papyrus already does, since it looks for its fences with `search`.  `asdf:system-relative-pathname` finds the document wherever the system is, whichever folder your Lisp is running in.

##### In the REPL

Start your Lisp in `~/fair-witness/papyrus/`:

```lisp
(asdf:load-asd (truename "fair-witness.asd"))

(asdf:test-system "fair-witness")
```

##### What You Should See

```lisp
* (asdf:load-asd (truename "fair-witness.asd"))
#<ASDF/FIND-SYSTEM:DEFINE-OP >
#<ASDF/PLAN:SEQUENTIAL-PLAN {12032EC583}>

* (asdf:test-system "fair-witness")

Running test suite FAIR-WITNESS
 Running test THE-RECORD-ONLY-GROWS ..
 Running test TESTIMONY-IS-ONLY-WHAT-WAS-SEEN ....
 Running test STATEMENTS-ARE-QUALIFIED .
 Running test UNOBSERVED-SIDES .
 Running test DISAGREEMENTS ..
 Running test EXAMPLES-RUN-AS-PRINTED .
 Did 11 checks.
    Pass: 11 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Now break the promise.  Change the value after the example's arrow, as if the essay had been written for an older version of `statement`, and test again.

##### On the Command Line

```
$ sed 's/=> ("the house.s colour is white/=> ("the house is white/' fair-witness.md > fair-witness.new && mv fair-witness.new fair-witness.md
```

##### In the REPL

```lisp
(asdf:test-system "fair-witness")
```

##### What You Should See

```lisp
* (asdf:test-system "fair-witness")

Running test suite FAIR-WITNESS
 Running test THE-RECORD-ONLY-GROWS ..
 Running test TESTIMONY-IS-ONLY-WHAT-WAS-SEEN ....
 Running test STATEMENTS-ARE-QUALIFIED .
 Running test UNOBSERVED-SIDES .
 Running test DISAGREEMENTS ..
 Running test EXAMPLES-RUN-AS-PRINTED f
 Did 11 checks.
    Pass: 10 (90%)
    Skip: 0 ( 0%)
    Fail: 1 ( 9%)

 Failure Details:
 --------------------------------
 EXAMPLES-RUN-AS-PRINTED in FAIR-WITNESS [Every example in the library's document returns the value it shows.]: 
      The example "(let ((record (make-record)))
  (observe record \"Anne\" \"the house\" :colour :white :side :south)
  (mapcar #'statement (testify record \"the house\" :colour)))" no longer returns ("the house is white on the south side, as Anne saw it.").
 --------------------------------

T
```

The failure quotes the example, and the value it no longer returns.  `asdf:test-system` still returns `T`, since it only reports whether the tests ran, not whether they passed; read the summary, not the value.  Change the value after the arrow back to what it was before you go on.

#### Stage 7: Publishing the Documentation

A library that's going to be used belongs where Quicklisp finds it, so move the Markdown version there, with its tests, and keep the other four forms where they are, to compare.

##### On the Command Line

```
$ mv ~/fair-witness/papyrus ~/quicklisp/local-projects/fair-witness
```

From now on, `(ql:quickload "fair-witness")` finds the library from any folder, as it found your fork of cl-typesetting in Chapter 3.2.

The library's document is Markdown, which is the markup your typesetter reads, so publishing it is a call to `publish`, with a template for the front matter, a style sheet, and a book to describe it.  But Chapter 3.2's markup has a gap, which this document is the first to fall into: the Ledbetter Report had no code in it, so the markup never had to read a fenced code block, and 3bmd only reads them with an extension, `3bmd-ext-code-blocks`, which you have to turn on.  Without it, every block of the library's code comes out as one long run of inline code in a paragraph.  The extension can colour the code, too, as a web page would, but a printed page sets code in one colour, so ask it for no colouring at all, with its `:nohighlight` renderer, which writes each block as a `pre` element whose class is the block's language.

##### In the File

In your fork of cl-typesetting, in `cl-typesetting.asd`, add `:3bmd-ext-code-blocks` to the `:depends-on` of `cl-typesetting/book`, after `:3bmd`.  In `book/markup.lisp`, replace `markdown-to-html`:

```lisp
(defun markdown-to-html (text)
  "Turn TEXT, Markdown, into HTML with 3bmd, with fenced code blocks, which
become pre elements with the block's language as their class, and no
colouring, since a printed page sets code in one colour."
  (let ((3bmd-code-blocks:*code-blocks* t)
        (3bmd-code-blocks:*renderer* :nohighlight))
    (with-output-to-string (stream)
      (3bmd:parse-string-and-print-to-stream text stream))))
```

And at the end of `tests/book.lisp`, add a test for it:

```lisp
(test fenced-code
  "A fenced code block becomes a pre element, with its language as its
class, and its text as it stands."
  (let ((html (typeset-book:markup-to-html
               (format nil "Text.~%~%```lisp~%(defun f (x)~%  (* x 2))~%```~%"))))
    (is (search (format nil "<pre class=\"lisp\"><code>(defun f (x)~%  (* x 2))</code></pre>")
                html))))
```

Now the documentation itself.  Make a folder called `doc` in `~/quicklisp/local-projects/fair-witness/`, and a folder called `fonts` inside it, and copy `DejaVuSerif.ttf`, `DejaVuSerif-Bold.ttf`, `DejaVuSerif-Italic.ttf`, `DejaVuSans-Bold.ttf` and `DejaVuSansMono.ttf` into it from the DejaVu release.  In `doc/`, create `template.html`, the title page and contents, around the body that comes from the document:

```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>The Fair Witness</title>
<link rel="stylesheet" href="book.css">
</head>
<body>

<header class="title-page">
<h1>The Fair Witness</h1>
<p class="subtitle">A record of observations that never says more than was seen</p>
<p class="author">Your Name</p>
</header>

<nav class="contents">
<h2>Contents</h2>
<div class="toc"></div>
</nav>

<main>
<div id="body"></div>
</main>

</body>
</html>
```

Create `book.css`, which sets code in DejaVu Sans Mono, smaller than the text, and keeps each block of code on one page:

```css
/* The Fair Witness's documentation, for every output. */

@font-face {
  font-family: "DejaVu Serif";
  src: url("fonts/DejaVuSerif.ttf");
}

@font-face {
  font-family: "DejaVu Serif";
  font-weight: bold;
  src: url("fonts/DejaVuSerif-Bold.ttf");
}

@font-face {
  font-family: "DejaVu Serif";
  font-style: italic;
  src: url("fonts/DejaVuSerif-Italic.ttf");
}

@font-face {
  font-family: "DejaVu Sans";
  font-weight: bold;
  src: url("fonts/DejaVuSans-Bold.ttf");
}

@font-face {
  font-family: "DejaVu Sans Mono";
  src: url("fonts/DejaVuSansMono.ttf");
}

html {
  font-family: "DejaVu Serif", serif;
  font-size: 9.5pt;
  line-height: 1.3;
  text-wrap-style: pretty;
  hyphens: auto;
}

h1, h2 {
  font-family: "DejaVu Sans", sans-serif;
}

.title-page h1 {
  font-size: 20pt;
  text-align: center;
}

.title-page p {
  text-align: center;
  margin: 0.3em 0;
}

.subtitle {
  font-style: italic;
}

main p {
  text-align: justify;
  margin: 0.5em 0;
}

code, pre {
  font-family: "DejaVu Sans Mono", monospace;
  font-size: 7.5pt;
  hyphens: manual;
}

pre {
  margin: 0.5em 0;
  line-height: 1.2;
  break-inside: avoid;
}

.toc ol {
  list-style-type: none;
  padding-left: 0;
}

.toc li {
  text-align: left;
  margin-bottom: 0.4em;
}

@media print {
  .toc a::after {
    content: leader(".") target-counter(attr(href), page);
  }
}
```

The fonts are set on `html`, the root element, not on `body`, so that the page numbers in the margins, which take their styles from the root element, are set in DejaVu Serif too, and not in a font that isn't embedded.

Create `print.css`:

```css
/* The Fair Witness's pages, for print only. */

@page {
  size: A5;
  margin: 54pt 48pt 60pt 48pt;

  @bottom-center {
    content: counter(page);
    font-size: 8.5pt;
  }
}

@page front {
  @bottom-center {
    content: counter(page, lower-roman);
  }
}

.title-page, .contents {
  page: front;
}

.contents {
  break-before: page;
}

main {
  page: body;
  counter-reset: page 1;
  break-before: right;
}
```

And `publish.lisp`, which describes the documentation as a book.  Its markup is the library's own document, one folder up, so that the library and its documentation always come from the same source:

```lisp
;;; Publish the Fair Witness's documentation, from its own source, as a
;;; PDF for print and an EPUB.

(ql:quickload "cl-typesetting/book")

(defparameter *here*
  (make-pathname :name nil :type nil :defaults (or *load-truename* *default-pathname-defaults*))
  "The folder that holds the documentation's template, style sheets and fonts.")

(defparameter *documentation*
  (make-instance 'tt-book:book
                 :title "The Fair Witness"
                 :author "Your Name"
                 :language "en"
                 :identifier "urn:uuid:7c0e5b42-3d9a-4f61-8a2e-6b1f0d9c4e57"
                 :directory *here*
                 :markup "../fair-witness.md"
                 :stylesheets '("book.css")
                 :print-stylesheets '("print.css")
                 :trim-size '(420 595))
  "The documentation of the Fair Witness.")
```

Make a UUID of your own for the identifier, as you did for the Ledbetter Report.

##### In the REPL

Start your Lisp in `~/quicklisp/local-projects/fair-witness/doc/`:

```lisp
(load "publish.lisp")

(setf tt-book:*epubcheck-command*
      (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                       (user-homedir-pathname)))))

(tt-book:publish *documentation*)
```

##### What You Should See

```lisp
* (load "publish.lisp")
To load "cl-typesetting/book":
  Load 1 ASDF system:
    cl-typesetting/book
; Loading "cl-typesetting/book"
..................................................
[package iterate-conditions]......................
[package iterate].................................
[package zpb-ttf].................................
[package pdf].....................................
[package typeset].................................
[package cl-typesetting-hyphen]...................
[package array-utils].............................
[package trivial-indent]..........................
[package documentation-utils].....................
[package plump-lexer].............................
[package plump-dom]...............................
[package plump-parser]............................
[package plump]...................................
[package clss]....................................
[package typeset-css].............................
[package alexandria]..............................
[package alexandria-2]............................
[package trivial-with-current-source-form]........
[package esrap]...................................
[package split-sequence]..........................
[package 3bmd-grammar]............................
[package 3bmd-ext]................................
[package 3bmd]....................................
..................................................
[package html-encode].............................
[package colorize]................................
[package abbrev]..................................
[package clhs-lookup].............................
[package r5rs-lookup].............................
[package elisp-lookup]............................
[package 3bmd-code-blocks]........................
[package cl-ppcre]................................
..................................................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package org.shirakumo.file-attributes]...........
[package pathname-utils]..........................
[package org.shirakumo.filesystem-utils]..........
[package nibbles].................................
[package mmap]....................................
[package 3bz].....................................
..................................................
[package impl-specific-gray]......................
[package trivial-gray-streams]....................
[package salza2]..................................
[package org.shirakumo.zippy].....................
..................................................
[package typeset-book]....
T

* (setf tt-book:*epubcheck-command*
        (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                         (user-homedir-pathname)))))
("java" "-jar" "/home/you/epubcheck-5.4.0/epubcheck.jar")

* (tt-book:publish *documentation*)
NIL
T
"Validating using EPUB version 3.4 rules.
No errors or warnings detected.
Messages: 0 fatals / 0 errors / 0 warnings / 0 infos

EPUBCheck completed
"
```

##### On the Command Line

```
$ pdfinfo fair-witness.pdf | grep Pages; pdffonts fair-witness.pdf
$ pdftotext -layout -f 4 -l 4 fair-witness.pdf - | head -24
```

##### What You Should See

```
$ pdfinfo fair-witness.pdf | grep Pages; pdffonts fair-witness.pdf
Pages:           6
name                                 type              encoding         emb sub uni object ID
------------------------------------ ----------------- ---------------- --- --- --- ---------
DejaVuSerif-UCS                      CID TrueType      Identity-H       yes no  no      17  0
DejaVuSerif-Italic-UCS               CID TrueType      Identity-H       yes no  no      12  0
DejaVuSans-Bold-UCS                  CID TrueType      Identity-H       yes no  no       7  0
DejaVuSansMono-UCS                   CID TrueType      Identity-H       yes no  no      26  0

$ pdftotext -layout -f 4 -l 4 fair-witness.pdf - | head -24
for each of its slots, and no writers, since an observation never
changes once it's made.
(defclass observation ()
  ((witness :initarg :witness :reader observation-witness
             :documentation "Who made the observation, as a string.")
   (subject :initarg :subject :reader observation-subject
             :documentation "What was observed, as a string.")
   (property :initarg :property :reader observation-property
              :documentation "Which property of the subject was
observed, as a keyword.")
   (value :initarg :value :reader observation-value
          :documentation "What the property was seen to be.")
   (side :initarg :side :reader observation-side
         :documentation "Which side of the subject it was seen from, as
 a keyword.")
   (time :initarg :time :reader observation-time
         :documentation "When it was seen, as a universal time."))
  (:documentation "One thing that one witness saw, from one side, at
one time."))

An observation prints as what it says, so that a list of them can be
read at the REPL.
(defmethod print-object ((observation observation) stream)
  (print-unreadable-object (observation stream :type t)
```

Every font is embedded, and EPUBCheck accepted the EPUB, and the library's code is set in its own typeface, line for line.  Look closely at the class definition, though: two of its lines were too long for the page, and wrapped, so that the end of each docstring starts at the left margin.  A line of code can't be hyphenated or justified like prose, so in a document that you mean to print, keep the code's lines short enough for the page, which in this one is about seventy characters; or set the code smaller in `book.css`, at the cost of making it harder to read.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
* (asdf:test-system "cl-typesetting")

Running test suite TYPESETTING
 Running test NO-TEXT-IS-LOST .
 Running test FIRST-FIT-BREAKS .
 Running test OPTIMAL-KEEPS-TEXT .
 Running test OPTIMAL-IS-MORE-EVEN .
 Running test TOKENS ...
 Running test COMMENTS-AND-LINE-ENDINGS ..
 Running test DECLARATIONS ..
 Running test SPECIFICITY ..
 Running test CASCADE ...
 Running test INHERITANCE-AND-UNITS ....
 Running test BLOCKS ..
 Running test HYPHENATION-MODES ...
 Running test HYPHENATION-EXCEPTIONS .
 Running test LANGUAGES-BY-TAG ....
 Running test HYPHENATE-LIMIT-LINES ..
 Running test LIGATURES ...
 Running test NO-LIGATURE-ACROSS-A-HYPHENATION-POINT .
 Running test FONT-FACES ..
 Running test SMALL-CAPS .
 Running test TRUETYPE-DESCENDERS .
 Running test PAGE-SIZES .....
 Running test PAGE-SELECTORS ....
 Running test MARGIN-BOXES .
 Running test COUNTER-STYLES .
 Running test NAMED-PAGES-AND-PAGE-NUMBERS ...
 Running test NAMED-STRINGS .
 Running test GENERATED-CONTENT .
 Running test WIDOWS-AND-ORPHANS ...
 Running test FORCED-BREAKS ...
 Running test HEADINGS-STAY-WITH-WHAT-FOLLOWS ......
 Running test FOOTNOTES ...
 Running test TOP-FLOATS ..
 Running test BALANCED-COLUMNS .
 Running test PREFORMATTED-TEXT ..
 Running test TARGET-COUNTER-AND-LEADERS ...
 Running test PAGE-RANGES .
 Running test CONTENTS .
 Running test CITATIONS ..
 Running test INDEX-TERMS .
 Running test REFERENCES-SETTLE ..
 Running test MEDIA-QUERIES .
 Running test MARKUP-EXTENSIONS ....
 Running test FENCED-DIVS ..
 Running test FILL-TEMPLATE ..
 Running test EPUB-CONTAINER .....
 Running test PRINT-CHECKS ..
 Running test MARGIN-BOX-FONTS-ARE-CHECKED .
 Running test EPUB-CHECK-WITHOUT-EPUBCHECK ..
 Running test FENCED-CODE .
 Running test MATH-CONSTANTS ..
 Running test FRACTIONS ...
 Running test SCRIPTS ..
 Running test LIMITS ...
 Running test TABLES .
 Running test EQUATION-REFERENCES .
 Running test TEX-TOKENS .
 Running test TEX-TO-MATHML .....
 Running test TEX-ERRORS ..
 Running test MATH-IN-MARKUP ..
 Did 128 checks.
    Pass: 128 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Last, publish the library itself.  Put `~/quicklisp/local-projects/fair-witness/` in a Git repository of its own, with an MIT licence to match its system definition, push it to GitHub, and add it to Ultralisp, as Chapter 2.29 describes, so that anyone can load it with Quicklisp.  Its essay can be its README, too: a README called `README.md` is what GitHub shows on the project's page, so rename `fair-witness.md` to `README.md`, and change the component in `fair-witness.asd`, and the pathname in `publish.lisp` and `tests.md`, to match; then the first thing anyone sees of your library is the essay that explains it.

<ul class="pager">
  <li class="previous"><a href="/book/3-03-01-programs-as-literature/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-03-fair-witness/">Next &raquo;</a><li>
</ul>
