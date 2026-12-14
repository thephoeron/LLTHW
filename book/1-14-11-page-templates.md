<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">More Spinneret: Page Templates</li>
</ol>

## Exercise 1.14.11

# More Spinneret: Page Templates

Every page of a website shares the same frame: the document type, the `<head>` with its title and style sheet, a header, a footer.  Writing that frame out in every handler would be tedious, and changing it later would mean finding every copy.  Since Spinneret's HTML is Lisp code, you can capture the frame in a macro, a *template* that each page fills in with its own title and content.

Pieces of a page can be ordinary functions, too.  Spinneret's `with-html` macro writes HTML to the page being built, rather than returning a string, so a function that uses it can be called from inside any other Spinneret form.

### In the REPL

```lisp
(ql:quickload "spinneret" :silent t)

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
       (:footer "Records of the Howard Foundation")))))

(defun member-list (names)
  (spinneret:with-html
    (:ul (dolist (name names)
           (:li name)))))

(with-page (:title "Elders")
  (:h1 "Elders")
  (member-list '("Mary Sperling" "Zaccur Barstow")))

(macroexpand-1 '(with-page (:title "Elders") (:h1 "Elders")))
```

### What You Should See

```lisp
* (ql:quickload "spinneret" :silent t)
("spinneret")

* (defmacro with-page ((&key title) &body body)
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
         (:footer "Records of the Howard Foundation")))))
WITH-PAGE

* (defun member-list (names)
    (spinneret:with-html
      (:ul (dolist (name names)
             (:li name)))))
MEMBER-LIST

* (with-page (:title "Elders")
    (:h1 "Elders")
    (member-list '("Mary Sperling" "Zaccur Barstow")))
"<!DOCTYPE html>
<html lang=en>
 <head>
  <meta charset=utf-8>
  <title>Elders | The Howard Families</title>
  <link rel=stylesheet href=\"/style.css\">
 </head>
 <body>
  <header>
   <a href=\"/\">The Howard Families</a>
  </header>
  <main>
   <h1>Elders</h1>
   <ul>
    <li>Mary Sperling
    <li>Zaccur Barstow
   </ul>
  </main>
  <footer>
   Records of the Howard Foundation
  </footer>
 </body>
</html>"

* (macroexpand-1 '(with-page (:title "Elders") (:h1 "Elders")))
(SPINNERET:WITH-HTML-STRING
  (:DOCTYPE)
  (:HTML
   (:HEAD (:META :CHARSET "utf-8") (:TITLE "Elders" " | The Howard Families")
    (:LINK :REL "stylesheet" :HREF "/style.css"))
   (:BODY (:HEADER (:A :HREF "/" "The Howard Families")) (:MAIN (:H1 "Elders"))
    (:FOOTER "Records of the Howard Foundation"))))
T
```

`with-page` takes its title as a keyword argument, in a lambda list nested inside its own, `((&key title) &body body)`: a *destructuring lambda list*, as you saw in Exercise 1.9.15.  The extra parentheses keep the page's options apart from its body, the same layout `with-open-file` and `with-output-to-string` use.  Its body is spliced into the `:main` tag with `,@`, so a page can have as many forms in it as it likes.  `(:doctype)` writes the line that tells a browser this is an HTML5 document, and Spinneret adds `lang=en` to the `<html>` tag for you.

`macroexpand-1` shows the template filled in.  The title is two strings in a row, which Spinneret simply writes one after the other.  Notice that `member-list` doesn't appear anywhere in this expansion: the macro only copies the body forms you gave it into place, and `member-list` runs later, when the expanded code runs, writing its `<ul>` into the page at the spot where it's called.  That's the difference between the two kinds of piece.  Use a macro for the frame, because it wraps other code; use a function for a piece of the page, because it's easier to test, redefine, and pass data to.  Spinneret also has its own `deftag` macro for defining new tags, which you can read about in its documentation once you've written a few templates of your own.

### Your Own Web App

Write a `with-page` template for your own site, with your site's name in its header and footer, and use it to build your home page from the list you wrote in the last exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-10-spinneret/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-12-lass/">Next &raquo;</a><li>
</ul>
