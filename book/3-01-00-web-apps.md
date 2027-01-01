<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Real-World Web Applications</li>
</ol>

## Chapter 3.1

# Real-World Web Applications

> TODO(epigraph): <em>To Sail Beyond the Sunset</em>, Ch. 15, "Population pressure works much like a rising river".
> <footer>Robert A. Heinlein, <em>To Sail Beyond the Sunset</em></footer>

<!-- Drafted by Claude (2026-12-30) from the outline approved in commits 48740c9 and 3bb2a74.  Libraries checked against the 2026-12-26 Quicklisp dist, loading on SBCL 2.7.0 with PostgreSQL 16, the standalone Tailwind CSS 4.3.5 and Vue 3.5.48.  Every transcript was replayed against a snapshot of the project at the end of its stage, from an empty database.  Chapters 1.22 and 1.23 are Extra Credit, so this chapter introduces the little of Hunchentoot, Clack, Spinneret, executables and services that it uses, and points back to them only as optional earlier exposure.  Regular chapters it builds on: 1.10, 1.11, 1.12, 1.19, 1.20, 1.21, 1.26, 2.9, 2.11, 2.13 and 2.29. -->

<!-- To be verified by the author: the names taken from To Sail Beyond the Sunset (STYLE.md, Section 4), the settlement of Boondock on Tertius, Maureen and Lazarus Long, are from a secondary summary of the novel, checked on 2026-12-30, and haven't been checked against the book. -->

There is no other problem-domain more complicated than the Web.  To be a successful web developer these days, you have to wear a lot of hats---you need to be a programmer, a graphic designer, a system administrator, a DBA, a security expert, you have to know the quirks of every platform and browser, mobile or desktop, you have to keep abreast of the cutting edge.  It's an endless journey, and you'll always find the need to be better than you are.

One of the biggest problems with the Web is just how many languages you need to know to create a straightforward web application.  On top of HTML, CSS and JavaScript, there's the language that you write the server-side logic in, the web framework that goes with it, a templating language for your interfaces, SQL for your database, and a protocol like WebSocket for real-time two-way communication between the server and client.

In Lisp, you can write nearly all of it in one language, from the queries that you send to the database to the pages that you send to the browser, and change any part of it while the server is running.

In this chapter, you'll build a web application that's ready for real traffic: a community notice board, with accounts, pages, a JSON API and live updates.  You'll serve HTML and JSON from the same Lisp image, generate its front end, its Tailwind styles and Vue components, from the Lisp source too, keep your data in PostgreSQL, push new notices to every open browser over WebSockets, and give your users accounts and sessions, before you deploy the whole thing to a cloud server, behind TLS, where it has to survive a restart.  If you worked through Chapters 1.22 and 1.23, which are Extra Credit, some of the first stages will be familiar, but this chapter doesn't assume that you have.

This chapter contains:

* Case Study: [Serving Real Traffic](/book/3-01-01-serving-real-traffic/)
* Project: [A Production Web Application](/book/3-01-02-production-web-application/)
* Example Implementation: [The Boondock Notice Board](/book/3-01-03-boondock-notice-board/)
* Extra Credit Project: [Two Images, One Site](/book/3-01-04-two-images/)

<ul class="pager">
  <li class="previous"><a href="/book/3-00-00-overview/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-01-01-serving-real-traffic/">Next &raquo;</a><li>
</ul>
