<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Your First Web Application</li>
</ol>

## Exercise 1.14.15

# Your First Web Application

Now put the pieces together.  A web application is a program like any other, so it belongs in an ASDF system, laid out as you learned in Exercises 1.13.12 to 1.13.16: a `.asd` file naming its dependencies, a package, and source files loaded in order.  This exercise builds everything except the server: the records, which live in Markdown files, and the pages made from them.  In the next exercise, you'll serve them.

### In the File

In `~/quicklisp/local-projects/`, create a folder named `howard-records`, and inside it a folder named `records`.  Create `howard-records.asd`, with your own name in the `:author` line:

```lisp
(defsystem "howard-records"
  :description "Records of the Howard Families, a first web application."
  :version "1.0.0"
  :license "MIT"
  :author "Your Name <you@example.org>"
  :depends-on ("hunchentoot" "spinneret" "lass" "parenscript" "3bmd")
  :serial t
  :components ((:file "package")
               (:file "records")
               (:file "pages")))
```

Create `package.lisp`:

```lisp
(defpackage :howard-records
  (:use :cl)
  (:export #:start #:stop))
```

Create `records.lisp`:

```lisp
(in-package :howard-records)

(defparameter *records-folder*
  (asdf:system-relative-pathname "howard-records" "records/"))

(defun record-slugs ()
  (sort (mapcar #'pathname-name
                (directory (merge-pathnames "*.md" *records-folder*)))
        #'string<))

(defun slug-name (slug)
  (string-capitalize (substitute #\Space #\- slug)))

(defun record-html (slug)
  (let ((path (merge-pathnames (make-pathname :name slug :type "md")
                               *records-folder*)))
    (when (probe-file path)
      (with-output-to-string (out)
        (3bmd:parse-string-and-print-to-stream
         (uiop:read-file-string path) out)))))
```

Create `pages.lisp`, which gathers up your template, style sheet and script from Exercises 1.14.11 to 1.14.13:

```lisp
(in-package :howard-records)

(defparameter *script*
  (ps:ps
    (setf (ps:chain document (get-element-by-id "founded") text-content)
          (+ "The Howard Foundation, founded "
             (- (ps:chain (ps:new (*date)) (get-full-year)) 1875)
             " years ago."))))

(defmacro with-page ((&key title) &body body)
  `(spinneret:with-html-string
     (:doctype)
     (:html
      (:head
       (:meta :charset "utf-8")
       (:title ,title " | The Howard Families")
       (:link :rel "stylesheet" :href "/style.css"))
      (:body
       (:header (:a :href "/" "The Howard Families"))
       (:main ,@body)
       (:footer (:span :id "founded" "The Howard Foundation, founded 1875."))
       (:script (:raw *script*))))))

(defun style-sheet ()
  (lass:compile-and-write
   '(body :font-family "Georgia, serif"
          :max-width "40em"
          :margin "0 auto")
   '(header
     :border-bottom "2px solid #2a4d69"
     (a :color "#2a4d69"
        :text-decoration none))
   '((:or h1 h2) :color "#2a4d69")
   '(footer :font-size "0.8em" :color gray)))

(defun home-page ()
  (with-page (:title "Members")
    (:h1 "Members")
    (:ul (dolist (slug (record-slugs))
           (:li (:a :href (format nil "/member/~a" slug)
                 (slug-name slug)))))))

(defun member-page (slug)
  (let ((html (record-html slug)))
    (when html
      (with-page (:title (slug-name slug))
        (:raw html)))))
```

Finally, in the `records` folder, create three Markdown files.  `lazarus-long.md`:

```
# Lazarus Long

The eldest of the **Howard Families**.

* Records kept by: *the Howard Foundation*
```

`mary-sperling.md`:

```
# Mary Sperling

A member of the **Howard Families**.

* Records kept by: *the Howard Foundation*
```

And `zaccur-barstow.md`:

```
# Zaccur Barstow

A member of the **Howard Families**.

* Records kept by: *the Howard Foundation*
```

<!-- To be verified by the author (2026-12-11): that Lazarus Long is the eldest of the Howard Families, and the Foundation's founding year of 1875, are from Methuselah's Children as Claude recalls it, and have not been checked against the book. -->

### What You Should See

In a fresh Lisp session:

```lisp
* (ql:quickload "howard-records")
To load "howard-records":
  Load 1 ASDF system:
    howard-records
; Loading "howard-records"
..................................................
..................................................
[package howard-records]...
("howard-records")

* (howard-records::record-slugs)
("lazarus-long" "mary-sperling" "zaccur-barstow")

* (howard-records::slug-name "zaccur-barstow")
"Zaccur Barstow"

* (howard-records::record-html "mary-sperling")
"<h1>Mary Sperling</h1>

<p>A member of the <strong>Howard Families</strong>.</p>

<ul>
<li>Records kept by: <em>the Howard Foundation</em></li>
</ul>
"

* (howard-records::record-html "ira-howard")
NIL

* (howard-records::member-page "mary-sperling")
"<!DOCTYPE html>
<html lang=en>
 <head>
  <meta charset=utf-8>
  <title>Mary Sperling | The Howard Families</title>
  <link rel=stylesheet href=\"/style.css\">
 </head>
 <body>
  <header>
   <a href=\"/\">The Howard Families</a>
  </header>
  <main><h1>Mary Sperling</h1>

<p>A member of the <strong>Howard Families</strong>.</p>

<ul>
<li>Records kept by: <em>the Howard Foundation</em></li>
</ul>

  </main>
  <footer>
   <span id=founded>The Howard Foundation, founded 1875.</span>
  </footer>
  <script>document.getElementById('founded').textContent = 'The Howard Foundation, founded ' + ((new Date()).getFullYear() - 1875) + ' years ago.';</script>
 </body>
</html>"
```

`ql:quickload` loads the five libraries your system depends on, downloading any you don't have yet, and then your three files.  If it has to download or compile anything, you'll see more lines and dots than this.

The records are files, not Lisp data, so you can add a member without touching your code.  `asdf:system-relative-pathname` finds the `records` folder inside your system's own folder, wherever that is on your computer.  `record-slugs` lists the Markdown files with `directory` and a wildcard, `*.md`, and keeps just their names, sorted.  `record-html` reads a record with `uiop:read-file-string`, from Exercise 1.13.14, and converts it with 3bmd, or returns `NIL` when there's no such file, as there's no record for Ira Howard.  `member-page` passes that `NIL` on rather than building a page, so the server can tell the difference between a member and a missing one.

`member-page` puts the record's HTML into the template with `:raw`, because 3bmd's output is already HTML, and escaping it again would print the tags as text.  That's safe here because you wrote every record yourself; as Exercise 1.14.14 warned, it wouldn't be if your visitors could write them.

The functions are internal to the package, so the transcript calls them with a double colon, as you learned in Exercise 1.13.8.  Only `start` and `stop`, which you'll write next, are exported, because they're all the outside world needs.

### Your Own Web App

Make your own site an ASDF system in the same way, with your pages built from Markdown files about your subject, and test each function at the REPL before you go on.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-14-markdown/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-16-running/">Next &raquo;</a><li>
</ul>
