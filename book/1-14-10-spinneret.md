<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Spinneret: HTML in Lisp</li>
</ol>

## Exercise 1.14.10

# Spinneret: HTML in Lisp

Spinneret is an HTML DSL that does properly what your `tag` macro did roughly.  Inside its `with-html-string` macro, a list that starts with a keyword naming an HTML tag, like `(:h1 ...)`, becomes that tag.  Keywords and values that follow the tag name become its *attributes*, like `:href "/"`.  Everything else in the list is the tag's content: strings, more tags, or any Lisp code at all.  And Spinneret escapes every string you give it, so text can never turn into markup by accident.

### In the REPL

```lisp
(ql:quickload "spinneret" :silent t)

(spinneret:with-html-string
  (:h1 "The Howard Families"))

(defparameter *members*
  '("Lazarus Long" "Mary Sperling" "Zaccur Barstow" "Andrew Jackson Libby"))

(spinneret:with-html-string
  (:section :id "members"
   (:h2 "Members")
   (:ul (dolist (name *members*)
          (:li (:a :href (format nil "/member/~(~a~)"
                                 (substitute #\- #\Space name))
                name))))))

(spinneret:with-html-string
  (:p "Libby & Lazarus <aboard the New Frontiers>"))

(spinneret:with-html-string
  (:blink "Ships away!"))
```

### What You Should See

```lisp
* (ql:quickload "spinneret" :silent t)
("spinneret")

* (spinneret:with-html-string
    (:h1 "The Howard Families"))
"<h1>The Howard Families</h1>"

* (defparameter *members*
    '("Lazarus Long" "Mary Sperling" "Zaccur Barstow" "Andrew Jackson Libby"))
*MEMBERS*

* (spinneret:with-html-string
    (:section :id "members"
     (:h2 "Members")
     (:ul (dolist (name *members*)
            (:li (:a :href (format nil "/member/~(~a~)"
                                   (substitute #\- #\Space name))
                  name))))))
"<section id=members>
 <h2>Members</h2>
 <ul>
  <li><a href=\"/member/lazarus-long\">Lazarus Long</a>
  <li><a href=\"/member/mary-sperling\">Mary Sperling</a>
  <li><a href=\"/member/zaccur-barstow\">Zaccur Barstow</a>
  <li><a href=\"/member/andrew-jackson-libby\">Andrew Jackson Libby</a>
 </ul>
</section>"

* (spinneret:with-html-string
    (:p "Libby & Lazarus <aboard the New Frontiers>"))
"<p>Libby &amp; Lazarus &lt;aboard the New Frontiers&gt;"

* (spinneret:with-html-string
    (:blink "Ships away!"))
;; Error (UNDEFINED-FUNCTION): The function :BLINK is undefined.
```

The second page shows the real power of an embedded DSL.  The `dolist` inside the `:ul` is ordinary Lisp, and each `:li` it runs adds a list item; the `:href` attribute's value is computed by `format` and `substitute`, turning each name into a slug, the reverse of what `member-page` did in Exercise 1.14.7.  You didn't have to learn a templating language with its own loops and variables; the loops and variables are Lisp's.

Spinneret's output is HTML5 written the way a person might write it: indented to show its structure, with attribute values quoted only when they need to be, and without the closing `</li>` and `</p>` tags, which HTML5 allows you to leave out.  The backslashes before the quotes are only there because the REPL prints the result as a Lisp string.

Compare the escaped paragraph with the last exercise's: `&` became `&amp;`, and the angle brackets became `&lt;` and `&gt;`, so a browser shows the text exactly as it was written.  That alone is a good reason to use Spinneret rather than gluing strings together yourself.

Spinneret knows the tags of HTML5, and `<blink>`, an old tag that made text flash on and off, isn't one of them.  So Spinneret doesn't treat `(:blink ...)` as a tag; it's left as an ordinary function call, and calling a keyword as a function is an `UNDEFINED-FUNCTION` error.  A misspelled tag fails in the same way, which is better than quietly sending a browser something it doesn't understand.

### Your Own Web App

Write the list of things on your own site, whatever they are, as a Lisp list, and use Spinneret to turn it into a list of links like the one above.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-09-dsls/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-11-page-templates/">Next &raquo;</a><li>
</ul>
