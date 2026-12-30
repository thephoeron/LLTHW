<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-11):</strong> Chapter 1.22 has been written as one file per exercise, starting at <code>1-22-00-simple-web-app.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: A Simple Web Application</li>
</ol>

## Chapter 1.22 --- Extra Credit

# A Simple Web Application

> "Life is short, but the years are long."
> <footer>Robert A. Heinlein, <em>Methuselah's Children</em></footer>

<!-- To be verified by the author (2026-12-11): this epigraph's wording and its attribution to Methuselah's Children have not been checked against the book. -->

Now that you've gotten a taste for Lisp, how would you like to write a web-app just like the *Learn Lisp The Hard Way* site?  If you already know HTML, CSS, JavaScript, and one of the many options available for server-side Web Application programming these days, such as Ruby on Rails, Python and Django, or PHP, you may be surprised, horrified, and maybe a little pleased to know that you can replace every disparate language of the Web with Common Lisp.  And if you've never done any web development before, you can take a moment to celebrate that learning Lisp lets you program seamlessly everywhere.

I know, that might be a lot to take in all at once, so let's step back and say that again.

You can write a straightforward web application entirely in Common Lisp.  You don't have to write any HTML, CSS, or JavaScript by hand.  Lisp can write the markup, styling, and scripting code for you---and because each of them is written as S-Expressions, you can use everything you already know about functions, closures, and macros to build them.

We'll start at the bottom, with the sockets and streams that every web server is built on, and talk to a browser by hand before handing the job over to Hunchentoot, the web server most Lispers reach for.  Then we'll write pages with three small *Domain-Specific Languages*: Spinneret for HTML, LASS for CSS, and Parenscript for JavaScript, which Spinneret can also embed directly in your pages.  Add 3bmd to turn Markdown into HTML, and an ASDF system like the one you built in Chapter 1.12 to hold it all together, and you have everything you need for your first web application.

Like the text adventure in Chapter 1.15, you'll build two of these at once: mine, a small records site for the Howard Families, and your own, a site on any subject you like, one step at a time.

This chapter will contain exercises on:

* Sockets and Streams
* Writing a Simple Server
* Speaking HTTP
* Introducing Hunchentoot
* Easy Handlers
* Dispatchers
* Pattern Matching on URLs
* Serving Static Files
* Domain-Specific Languages
* HTML with Spinneret
* CSS with LASS
* JavaScript with Parenscript
* Markdown with 3bmd
* Your First Web Application

## Exercise 1.22.1

**Sockets and Streams**

## Exercise 1.22.2

**More Sockets: A Simple Echo Server**

## Exercise 1.22.3

**Speaking HTTP by Hand**

## Exercise 1.22.4

**Introducing Hunchentoot**

## Exercise 1.22.5

**Hunchentoot's Easy Handlers**

## Exercise 1.22.6

**Dispatchers and the Dispatch Table**

## Exercise 1.22.7

**Regex Dispatchers: Pattern Matching on URLs**

## Exercise 1.22.8

**Serving Static Files**

## Exercise 1.22.9

**A Brief Introduction to Domain-Specific Languages**

## Exercise 1.22.10

**Spinneret: HTML in Lisp**

## Exercise 1.22.11

**More Spinneret: Page Templates**

## Exercise 1.22.12

**LASS: CSS in Lisp**

## Exercise 1.22.13

**Parenscript: JavaScript in Lisp**

## Exercise 1.22.14

**3bmd: Markdown in Lisp**

## Exercise 1.22.15

**Your First Web Application**

## Exercise 1.22.16

**Running Your Web Application**

## Extra Credit Exercise 1.22.17

**Putting NGINX in Front of Your Lisp Web App**

## Extra Credit Exercise 1.22.18

**Clack: Changing the Server Underneath**

<ul class="pager">
  <li class="previous"><a href="/book/1-12-17-quicklisp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-13-conditionals/">Next &raquo;</a><li>
</ul>
