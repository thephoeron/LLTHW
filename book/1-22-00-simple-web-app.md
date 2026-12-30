<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Extra Credit: A Simple Web Application</li>
</ol>

## Chapter 1.22 --- Extra Credit

# A Simple Web Application

> TODO(epigraph): <em>I Will Fear No Evil</em>, Ch. 24, p. 408, "When you're rich, you don't have friends".
> <footer>Robert A. Heinlein, <em>I Will Fear No Evil</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from I Will Fear No Evil, written from memory: Johann Smith, Eunice Branca, Joe Branca, Jake Salomon, the Smith Companies, and the Smith Foundation, established by Johann's will in 2012, a year invented for the examples. -->

Now that you've gotten a taste for Lisp, how would you like to write a web-app just like the *Learn Lisp The Hard Way* site?  If you already know HTML, CSS, JavaScript, and one of the many options available for server-side Web Application programming these days, such as Ruby on Rails, Python and Django, or PHP, you may be surprised, horrified, and maybe a little pleased to know that you can replace every disparate language of the Web with Common Lisp.  And if you've never done any web development before, you can take a moment to celebrate that learning Lisp lets you program seamlessly everywhere.

I know, that might be a lot to take in all at once, so let's step back and say that again.

You can write a straightforward web application entirely in Common Lisp.  You don't have to write any HTML, CSS, or JavaScript by hand.  Lisp can write the markup, styling, and scripting code for you---and because each of them is written as S-Expressions, you can use everything you already know about functions, closures, and macros to build them.

We'll start at the bottom, with the sockets and streams that every web server is built on, and talk to a browser by hand before handing the job over to Hunchentoot, the web server most Lispers reach for.  The regular expressions from Chapter 1.21 will tell it which page to send.  Then we'll write pages with three small *Domain-Specific Languages*: Spinneret for HTML, LASS for CSS, and Parenscript for JavaScript, which Spinneret can also embed directly in your pages.  Add 3bmd to turn Markdown into HTML, and an ASDF system like the one you built in Chapter 1.12 to hold it all together, and you have everything you need for your first web application.

Like the text adventure in Chapter 1.15, you'll build two of these at once: mine, a small records site for the Smith Companies, and your own, a site on any subject you like, one step at a time.

<div class="alert alert-info">
  <p><strong>Note:</strong> Every library in this chapter is in Quicklisp's main dist, so <code>ql:quickload</code> will download each one the first time you load it, as you saw in Exercise 1.12.17.  If you added Ultralisp in that exercise, you may get newer versions of some of them.  With ocicl, run <code>ocicl install usocket hunchentoot spinneret lass parenscript 3bmd</code> in your project's folder instead.  To see your pages, you'll need a web browser, and <code>curl</code>, a command-line program that fetches a web page and prints it; it comes with macOS, Windows 10 and later, and most Linux distributions.</p>
</div>

<!-- To be verified (2026-12-11): the ocicl command above follows ocicl's README; it has not been run here. -->

This chapter contains:

* [Sockets and Streams](/book/1-22-01-sockets/)
* [More Sockets: A Simple Echo Server](/book/1-22-02-echo-server/)
* [Speaking HTTP by Hand](/book/1-22-03-http/)
* [Introducing Hunchentoot](/book/1-22-04-hunchentoot/)
* [Hunchentoot's Easy Handlers](/book/1-22-05-easy-handlers/)
* [Dispatchers and the Dispatch Table](/book/1-22-06-dispatchers/)
* [Regex Dispatchers: Pattern Matching on URLs](/book/1-22-07-regex-dispatchers/)
* [Serving Static Files](/book/1-22-08-static-files/)
* [A Brief Introduction to Domain-Specific Languages](/book/1-22-09-dsls/)
* [Spinneret: HTML in Lisp](/book/1-22-10-spinneret/)
* [More Spinneret: Page Templates](/book/1-22-11-page-templates/)
* [LASS: CSS in Lisp](/book/1-22-12-lass/)
* [Parenscript: JavaScript in Lisp](/book/1-22-13-parenscript/)
* [3bmd: Markdown in Lisp](/book/1-22-14-markdown/)
* [Your First Web Application](/book/1-22-15-web-application/)
* [Running Your Web Application](/book/1-22-16-running/)
* Extra Credit: [Putting NGINX in Front of Your Lisp Web App](/book/1-22-17-nginx/)
* Extra Credit: [Clack: Changing the Server Underneath](/book/1-22-18-clack/)

<ul class="pager">
  <li class="previous"><a href="/book/1-21-20-lispworks/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-22-01-sockets/">Next &raquo;</a><li>
</ul>
