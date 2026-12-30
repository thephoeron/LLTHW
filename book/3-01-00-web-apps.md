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

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-30 (Step A): libraries checked against the 2026-12-26 Quicklisp dist, where Hunchentoot 1.3.1, Clack, Lack, Woo, websocket-driver, Postmodern, Spinneret, LASS, Parenscript, jzon and Ironclad all appear; Radiance does not, and installs from Shirakumo's own dist instead.  Tailwind CSS and Vue are not Lisp libraries: the reader installs Tailwind's standalone executable and serves Vue's production ES module build as a static file, and neither goes into this repository.  Per STYLE.md, the Vue components are written in Parenscript, and Tailwind's input stylesheet is shown as a configuration file for the reader's own tools.  Chapters 1.22 and 1.23 are Extra Credit, so this chapter introduces the little of Hunchentoot, Clack, Spinneret, executables and services that it uses, and points back to them only as optional earlier exposure.  Regular chapters it builds on: 1.20 (tests), 1.21 (regular expressions and Trivia), 1.26 (JSON and passwords), 2.9 (threads, locks and the concurrent web server of 2.9.18), 2.13 (Postmodern, S-SQL and database access objects) and 2.29 (systems and tests). -->

<!-- Code examples take their names from To Sail Beyond the Sunset (STYLE.md, Section 4): the notice board belongs to Boondock, the settlement on the planet Tertius where the novel ends, and its first users are Maureen and Lazarus Long.  The setting is from a secondary summary of the novel, checked on 2026-12-30; it and the names are confirmed against the book when the chapter is drafted. -->

There is no other problem-domain more complicated than the Web.  To be a successful web developer these days, you have to wear a lot of hats---you need to be a programmer, a graphic designer, a system administrator, a DBA, a security expert, you have to know the quirks of every platform and browser, mobile or desktop, you have to keep abreast of the cutting edge.  It's an endless journey, and you'll always find the need to be better than you are.

One of the biggest problems with the Web is just how many languages you need to know to create a straightforward web application.  On top of HTML, CSS and JavaScript, there's the language that you write the server-side logic in, the web framework that goes with it, a templating language for your interfaces, SQL for your database, and a protocol like WebSocket for real-time two-way communication between the server and client.

In Lisp, you can write nearly all of it in one language, from the queries that you send to the database to the pages that you send to the browser, and change any part of it while the server is running.

In this chapter, you'll build a web application that's ready for real traffic: a community notice board, with accounts, pages, a JSON API and live updates.  You'll serve HTML and JSON from the same Lisp image, generate its front end---Tailwind styles and Vue components---from the Lisp source too, keep your data in PostgreSQL, push new notices to every open browser over WebSockets, and give your users accounts and sessions, before you deploy the whole thing to a cloud server, behind TLS, where it has to survive a restart.  If you worked through Chapters 1.22 and 1.23, which are Extra Credit, some of the first stages will be familiar, but this chapter doesn't assume that you have.

This chapter contains:

* Case Study 3.1.1: Serving Real Traffic
* Project 3.1.2: A Production Web Application
* Example Implementation 3.1.3
* Extra Credit Project 3.1.4: Two Images, One Site

## Case Study 3.1.1

**Serving Real Traffic**

* The problem: a web service that has to stay up, answer quickly under load, keep its users' data safe, and be changed without being taken down.  What an outage, a breach or a lost database costs the people who run one.
* How it's solved today, in any language: a stateless application server behind a reverse proxy that terminates TLS, a relational database as the one source of truth, sessions in signed cookies or in the database, a process supervisor that restarts the server when it dies, and backups that have actually been restored at least once.
* Where Lisp web stacks run in production, with sources checked when drafting, and what those teams say the interactive image gives them: changing a running server, as Chapter 2.11 teaches, and why that power needs discipline on a live site.
* The Lisp stack, layer by layer, each labelled at its first mention:
    * Servers: **Hunchentoot** (BSD 2-Clause), threaded and the most widely deployed; **Woo** (MIT), event-driven on libev
    * The common interface: **Clack** and **Lack** (both MIT), Common Lisp's answer to Python's WSGI and Ruby's Rack, so an application can change servers without being rewritten
    * Frameworks above them, for comparison: **Reblocks** (LLGPL), server-side widgets; **Radiance** (zlib), several applications in one environment, installed from Shirakumo's own dist rather than Quicklisp's; and the smaller Caveman2 and Ningle, mentioned only
    * Front ends: how Node stacks build Vue and Tailwind with tools like Vite, Nuxt and the Tailwind CLI, which run on the same runtime as the server; and how a Lisp image can generate the same front end itself, with Parenscript writing the Vue components and Tailwind's standalone executable scanning the Lisp source for class names.  **Vue** (MIT) and **Tailwind CSS** (MIT).  Tailwind is the go-to choice for styling new web apps today: it has topped the State of CSS survey's framework rankings, used by about 37% of respondents in 2025 against about 22% for Bootstrap, though nearly half used no framework at all (figures checked against the survey's own pages when drafting).  **Bootstrap** (MIT), still the second most used, with its prebuilt components and JavaScript.  **Semantic UI** (MIT), whose own development has stalled and whose Vue adapter, semantic-ui-vue, appears abandoned; and **Fomantic-UI** (MIT), its official community fork, whose CSS-only build needs no adapter here, since the Project's Vue components are render functions that can carry any framework's classes (maintenance status of each checked when drafting).  Also labelled: **Tailwind Plus** (commercial, name and terms checked when drafting), and **LASS** (zlib) as the all-Lisp alternative for stylesheets, reviewed from Exercise 1.22.12 for readers who did it
    * Databases: **Postmodern** (zlib) for PostgreSQL, from Chapter 2.13; **Mito** (BSD 3-Clause) as the ORM alternative, mentioned
* Commercial: cloud servers and managed PostgreSQL (any provider, prices left out and linked instead); LispWorks Delivery, for shipping the server as a commercial executable, mentioned with Exercise 1.23.19.  There is no commercial Common Lisp web framework that I've found in current use, and the chapter says so rather than inventing one (to be checked when drafting).
* In the second half, in the first person: where expertise matters most on the Web---security defaults, what not to trust from the browser, and knowing what will happen when the server restarts---and why the Project chooses Clack and Lack over Hunchentoot, so that WebSockets, sessions and a change of server all come from one interface.  A short personal note on front ends: the author prefers the look and feel of Semantic UI, and the Project uses Tailwind as the go-to choice, while Fomantic-UI remains an option for readers who share that preference.

## Project 3.1.2

**A Production Web Application**

### Requirements

* Serves HTML pages and a JSON API from one Lisp image
* Keeps all of its data in PostgreSQL, so a restart loses nothing
* Gives users accounts, with passwords stored safely, and sessions that can't be forged
* Rejects cross-site request forgery on every request that changes data
* Pushes new notices to every open browser over WebSockets
* Generates its own front end: Tailwind styles built from the classes in its Lisp source, and Vue components written in Parenscript
* Has tests that run without a network or a browser
* Runs as an executable under a process supervisor, behind a reverse proxy that serves it over TLS, on a cloud server
* Starts again on its own after a crash or a reboot, and answers a health check

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The application is portable Common Lisp; the one implementation-specific piece, catching the signal that asks it to shut down, is marked as such.
* Open source: **Clack** and **Lack** (MIT), with **Hunchentoot** (BSD 2-Clause) underneath and **Woo** (MIT) as the alternative; **websocket-driver** (BSD 2-Clause); **Spinneret** (MIT) and **Parenscript** (BSD 3-Clause); **Tailwind CSS** (MIT), as its standalone executable, so Node.js isn't needed; **Vue** (MIT), its production ES module build served as a static file; **com.inuoe.jzon** (MIT); **Postmodern** (zlib) with **PostgreSQL** (PostgreSQL Licence); **Ironclad** (BSD 3-Clause); **cl-ppcre** (BSD 2-Clause) and **Trivia** (LLGPL); **FiveAM** (BSD); **Caddy** (Apache 2.0) as the reverse proxy, with NGINX as the alternative from Exercise 1.22.17; **systemd** (LGPL) as the supervisor.  Licences checked again when drafting.
* Commercial: a cloud server with a public address and a domain name pointing at it (any provider).

### Building It

#### Stage 1: One Image, One Application

* The request as a property list and the response as a list of status, headers and body: Lack's environment, and why an application that's just a function is easy to test and to wrap (pointing back to closures in Chapter 1.10)
* Starting it with `clack:clackup` on Hunchentoot, then on Woo with one argument changed, and stopping it again (pointing back to Hunchentoot in Exercise 2.9.18, and to Exercise 1.22.18 for readers who did it)
* The system definition, its packages, and a test system from the start (pointing back to Chapter 2.29)

#### Stage 2: Routing and Middleware

* A small router of your own: URL patterns as cl-ppcre scanners, and Trivia to take a request apart (pointing back to Exercises 1.21.10 and 1.21.12)
* Methods, status codes, and the difference between 404 and 405
* Middleware as functions that wrap applications: Lack's static files, access log and backtrace middleware, and writing one of your own that times each request
* Testing handlers by calling the application on a made-up environment, with FiveAM (pointing back to Exercises 1.20.12 and 1.20.15)

#### Stage 3: Pages, Styles and Tailwind

* HTML with Spinneret and a page template shared by every page, introduced here (or reviewed, from Exercises 1.22.10 and 1.22.11)
* Styling with Tailwind's utility classes, written as `:class` strings in Spinneret (whether Tailwind also finds Spinneret's `:div.class` shorthand is tested when drafting)
* Tailwind's input stylesheet, with `@source` pointing at the Lisp source, and the standalone executable that builds the CSS from it, run from Lisp with UIOP (pointing back to Exercise 1.26.7) and served as a static file
* Escaping everything that came from a user, and why Spinneret does it for you

#### Stage 4: Data That Outlives the Image

* The schema: users, sessions and notices, created with S-SQL (pointing back to Exercises 2.13.14 and 2.13.15)
* Database access objects for notices and users (pointing back to Exercise 2.13.16)
* Migrations: numbered schema changes, recorded in a table of their own, applied at start-up
* One connection per request thread, and why a special variable is the right place for it (pointing back to Exercise 2.9.8); connection pooling
* Validating input before it reaches the database (pointing back to Exercise 2.13.2), and why S-SQL's parameters keep out SQL injection

#### Stage 5: A JSON API

* Reading and writing JSON with jzon (pointing back to Exercises 1.26.10 and 1.26.11)
* The same notices as HTML and as JSON, from the same code underneath
* Errors as JSON, with the right status codes, and conditions that turn into responses (pointing back to Chapter 1.19)
* Testing the API from FiveAM, without a network

#### Stage 6: Accounts and Sessions

* Storing passwords with PBKDF2 in Ironclad (pointing back to Exercise 1.26.16)
* Sessions with Lack's session middleware, kept in PostgreSQL so a restart doesn't sign everyone out, and cookies marked Secure, HttpOnly and SameSite
* Cross-site request forgery, and Lack's CSRF middleware (to be checked when drafting)
* Who may do what: checking permissions in one place, not in every handler

#### Stage 7: Live Updates over WebSockets

* What a WebSocket is, and the upgrade from an HTTP request
* websocket-driver's server on Clack: opening, receiving, sending and closing
* The set of open connections, shared between request threads, and the lock that guards it (pointing back to Exercises 2.9.3 and 2.9.4)
* Broadcasting each new notice to every open browser, and the few lines of Parenscript that show it on the page
* What happens to a connection when the server restarts, and reconnecting from the browser

#### Stage 8: A Vue Front End Generated by Lisp

* What Vue adds to server-rendered pages: reactive state, and components that redraw themselves when it changes
* Loading Vue's production ES module build, which has no template compiler, and why components written as render functions don't need one
* Writing the components in Parenscript: a macro that turns a small Lisp description of a component into its render function (pointing back to macros in Chapter 1.11, and to Parenscript's own macros), so the front end comes from the same image as the back end
* A notice list that reads the JSON API from Stage 5 and updates live from the WebSockets of Stage 7, replacing Stage 7's few lines of Parenscript
* Serving the generated JavaScript as a static file built at start-up, and testing that it's generated, without a browser

#### Stage 9: Deploying to the Cloud

* Configuration from the environment, never from the source: database password, port and secrets
* Building an executable with ASDF's `program-op`, introduced here (or reviewed, from Exercise 1.23.11), with the Tailwind CSS and the Vue components built as part of the release
* A systemd service that restarts the server when it dies and starts it at boot, introduced here (or reviewed, from Exercises 1.23.14 and 1.23.15); shutting down cleanly when asked, the implementation-specific piece
* Caddy in front, for TLS with certificates it renews itself, and why the proxy terminates TLS instead of the Lisp image; the alternative, Hunchentoot's own SSL acceptor
* A health check, logs, and a backup of the database that you restore once to prove that it works
* Proving the requirements: killing the process, rebooting the server, and watching the notice board come back with nothing lost
* Transcripts in this stage that need a real server are marked for the author to verify on one before the chapter is published

## Example Implementation 3.1.3

**The Boondock Notice Board**

* A walkthrough of the complete notice board, stage by stage, with its tests
* Suggestions for improving it: rate limiting, email confirmation of accounts, full-text search of notices (pointing forward to Chapter 3.12), and moving from Hunchentoot to Woo and measuring the difference

## Extra Credit Project 3.1.4

**Two Images, One Site**

* Running two copies of the application behind the same proxy, so one can be replaced while the other keeps serving
* What has to move out of the image to make that work: sessions, already in PostgreSQL since Stage 6, and the set of WebSocket connections, which can't
* Broadcasting across images with PostgreSQL's LISTEN and NOTIFY, through Postmodern
* Replacing one image at a time, and checking that no request or open connection is lost

<ul class="pager">
  <li class="previous"><a href="/book/3-00-00-overview/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-00-typesetting/">Next &raquo;</a><li>
</ul>
