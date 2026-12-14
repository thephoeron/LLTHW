<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-14-00-simple-web-app/">A Simple Web Application</a></li>
  <li class="active">Parenscript: JavaScript in Lisp</li>
</ol>

## Exercise 1.14.13

# Parenscript: JavaScript in Lisp

HTML and CSS describe a page, but they don't do anything.  For a page to react in the browser, it needs JavaScript, the only language every browser runs.  Parenscript is a compiler from a Lisp-like language into JavaScript.  Its `ps` macro takes Parenscript forms and returns a string of JavaScript, which you can put into a page with Spinneret's `:script` tag.

Parenscript isn't Common Lisp running in a browser.  It's a language with Lisp's syntax and JavaScript's meaning, so it has its own ways to reach JavaScript's objects.  `(ps:chain a (b) c)` becomes `a.b().c`, a chain of method calls and property lookups.  `ps:new` creates an object with JavaScript's `new`.  Names are translated, too: `years-since` becomes `yearsSince`, and a leading `*` makes a capital letter, so `*date` is JavaScript's `Date`.

### In the REPL

```lisp
(ql:quickload (list "parenscript" "spinneret") :silent t)

(ps:ps (alert "Welcome aboard the New Frontiers"))

(ps:ps
  (defun years-since (year)
    (- (ps:chain (ps:new (*date)) (get-full-year)) year)))

(spinneret:with-html-string
  (:p :id "founded" "Founded in 1875.")
  (:script
   (:raw
    (ps:ps
      (setf (ps:chain document (get-element-by-id "founded") text-content)
            (+ "Founded "
               (- (ps:chain (ps:new (*date)) (get-full-year)) 1875)
               " years ago."))))))

(ps:ps (new (*date)))

(ps:ps (format nil "~a" 1))
```

### What You Should See

```lisp
* (ql:quickload (list "parenscript" "spinneret") :silent t)
("parenscript" "spinneret")

* (ps:ps (alert "Welcome aboard the New Frontiers"))
"alert('Welcome aboard the New Frontiers');"

* (ps:ps
    (defun years-since (year)
      (- (ps:chain (ps:new (*date)) (get-full-year)) year)))
"function yearsSince(year) {
    __PS_MV_REG = [];
    return (new Date()).getFullYear() - year;
};"

* (spinneret:with-html-string
    (:p :id "founded" "Founded in 1875.")
    (:script
     (:raw
      (ps:ps
        (setf (ps:chain document (get-element-by-id "founded") text-content)
              (+ "Founded "
                 (- (ps:chain (ps:new (*date)) (get-full-year)) 1875)
                 " years ago."))))))
"<p id=founded>Founded in 1875.
<script>document.getElementById('founded').textContent = 'Founded ' + ((new Date()).getFullYear() - 1875) + ' years ago.';</script>"

* (ps:ps (new (*date)))
"new(Date());"

* (ps:ps (format nil "~a" 1))
"format(null, '~a', 1);"
```

The first form calls JavaScript's `alert`, which pops up a message in the browser.  The `defun` compiles to a JavaScript function that returns the number of years since a given year, by asking a new `Date` object for the current year.  Parenscript gives every function a `return`, because Lisp functions return their last value and JavaScript functions don't unless you say so.  The line `__PS_MV_REG = [];` is Parenscript's own bookkeeping, part of the way it gives JavaScript something like Lisp's multiple values; you can ignore it.

In the third form, the script is in the page itself.  When a browser loads it, the script finds the paragraph by its `id`, and replaces its text with the number of years since 1875, worked out from the visitor's own clock, so the page stays right year after year without your server doing anything.  `:raw` tells Spinneret not to escape the script's text, which it would otherwise do to every string; here, unlike user-supplied text, you want the quotes and symbols sent exactly as they are.  Only ever put text you wrote yourself in `:raw`.

The last two forms are counterexamples, and both run without errors, which is what makes them dangerous.  In `(new (*date))`, the Lisp reader reads `new` as a symbol in your own package, `CL-USER::NEW`, not as `PS:NEW`, so Parenscript treats it as a call to a function named `new`; the packages you learned about in Chapter 1.13 matter here.  And `format` isn't part of Parenscript, so it's compiled into a call to a JavaScript function named `format`, which doesn't exist; it would fail in the browser, not in your REPL.  Check your Parenscript's output whenever you're not sure, and check your browser's developer console for errors when a page doesn't behave.

### Your Own Web App

Add one small script to your own site, written in Parenscript: perhaps a date worked out in the browser, as here, or a message that appears when a button is clicked.

<ul class="pager">
  <li class="previous"><a href="/book/1-14-12-lass/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-14-14-markdown/">Next &raquo;</a><li>
</ul>
