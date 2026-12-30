<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-01-00-web-apps/">Real-World Web Applications</a></li>
  <li class="active">The Boondock Notice Board</li>
</ol>

## Example Implementation 3.1.3

# The Boondock Notice Board

At the end of Project 3.1.2, the Boondock Notice Board is about nine hundred lines of Lisp, in ten files of source and one of tests, plus a stylesheet for Tailwind to start from, and Vue's own file in `static`:

```
boondock/
  boondock.asd
  assets/app.css
  src/package.lisp     the package, with nicknames for Postmodern, jzon and websocket-driver
  src/app.lisp         make-app, which wraps the router in its middleware, start and stop
  src/router.lisp      routes, add-route and the router
  src/db.lisp          the connection middleware, migrations, the NOTICE class and validation
  src/accounts.lisp    accounts, passwords, the session store and the CSRF token
  src/pages.lisp       the HTML pages and the handlers for forms, and build-css
  src/api.lisp         the JSON API
  src/live.lisp        WebSockets, broadcast and publish-notice
  src/front-end.lisp   the Vue front end, written in Parenscript, and build-front-end
  src/main.lisp        settings from the environment, the health check and main
  static/readme.txt
  static/vue.js
  tests/tests.lisp
```

Each file is the work of one stage, and the files load in that order, so each can use everything before it.  The one exception is that a function can call another that's defined later, such as `post-notice` calling `account-id` from `accounts.lisp`, since Lisp looks a function up when it's called, not when the call is compiled.

### How a Request Travels

If you were to follow a request for the board's main page from a browser on the Internet, it would pass through Caddy and Hunchentoot, then through the access log that `main` adds, and each layer of middleware in the order `make-app` lists them, before it reaches the router, and then its response would pass back through each of them in reverse:

```mermaid
flowchart LR
    browser["Browser"] -->|HTTPS| caddy["Caddy"]
    caddy -->|HTTP| hunchentoot["Hunchentoot"]
    hunchentoot --> log["access log"]
    log --> backtrace["backtrace"]
    backtrace --> static["static files"]
    static --> database["with-database"]
    database --> session["session"]
    session --> csrf["CSRF"]
    csrf --> timing["time-requests"]
    timing --> router["router"]
    router --> handler["home"]
```

Each layer has one job, and you can test it, or replace it, on its own.  A request for `/static/app.css` stops at the static layer, and never takes a database connection; a `POST` without a CSRF token stops at the CSRF layer, and never reaches a handler; and a WebSocket passes all the way to `live`, whose delayed response takes over the connection once every layer has finished with the request.

### How It Meets the Requirements

* **HTML and a JSON API from one Lisp image.**  The pages, from Stage 3, and the API, from Stage 5, share the same functions underneath, such as `recent-notices` and `find-notice`, and the same router.
* **Everything in PostgreSQL.**  Notices, accounts and sessions all live in the database, from Stages 4 and 6, and the migrations bring any database up to date when the program starts, so the image itself holds nothing that a restart can lose.
* **Accounts, passwords and sessions.**  Passwords are hashed with PBKDF2, and sessions have new IDs after each sign-in, with cookies that are HttpOnly, SameSite and, in production, Secure, from Stage 6.
* **CSRF.**  Lack's middleware checks the token on every request that changes data, from the forms and from the front end alike.
* **WebSockets.**  `publish-notice` sends each new notice to every open connection, from Stage 7.
* **A generated front end.**  Tailwind builds the stylesheet from the classes in your Lisp source, and Parenscript writes the Vue components, from Stages 3 and 8.
* **Tests without a network or a browser.**  The tests call the application as a function, with environments from `generate-env`, and sign in through its forms like a browser, against a database of their own:

```lisp
* (ql:quickload "boondock" :silent t)
("boondock")

* (asdf:test-system "boondock")

Running test suite BOONDOCK
 Running test HOME-PAGE .
 Running test NOTICE-BY-NUMBER ..
 Running test WRONG-METHOD ..
 Running test CSRF .
 Running test ACCOUNTS .........
 Running test POSTING-A-NOTICE ....
 Running test MISSING-TITLE ..
 Running test ESCAPING ..
 Running test API-ROUND-TRIP ...
 Running test API-ERRORS ....
 Running test FRONT-END ...
 Did 33 checks.
    Pass: 33 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

* **Deployed behind TLS, under a process supervisor, and back after a crash or a reboot.**  Caddy serves it over HTTPS, systemd starts it at boot and starts it again whenever it dies, and `/health` tells both of them whether it's working, from Stage 9.

### Improving It

The notice board works, and it's a fair baseline for a real one, but you can take it a good deal further.  Here are some places to start, roughly from the smallest change to the largest:

* **Clean up old sessions.**  Expired sessions stay in the `sessions` table until something deletes them.  Delete them in a thread of their own, once an hour, or from a systemd timer.
* **Limit how fast anyone can post or sign in.**  Count the requests from each address, or each account, in a table or in memory, and answer 429 when someone goes over the limit, so that nobody can flood the board or guess passwords at full speed.
* **Make signing in take the same time either way.**  `authenticate` returns at once when a name has no account, but takes a moment to check the password of one that does, so an attacker can learn which names exist by timing it.  Check a stored dummy hash when there's no account, so both take the same time.
* **Add security headers.**  A `Content-Security-Policy` header tells browsers which scripts and styles your pages are allowed to load, which stops many attacks even if some text from a user slips through unescaped.  Add it, and its friends, in a middleware of your own, like `time-requests`.
* **Confirm accounts by email.**  Send each new account a link with a token, and let it post only once the link has been followed.
* **Page through the notices, and search them.**  `recent-notices` returns the newest fifty, and nothing older; add pages, and then full-text search, which Chapter 3.12 builds for real.
* **Try Woo, and measure.**  Start the board with `:server :woo`, and compare the two servers under load, with a load-testing tool, on the same machine.  Measure, rather than assuming that the event loop is faster, since for a board that spends most of its time waiting for PostgreSQL, the difference may be small.
* **Change the look.**  Load Fomantic-UI's stylesheet in `with-page`, and change the classes in `pages.lisp` and `front-end.lisp` from Tailwind's to Fomantic-UI's, such as `ui card` for a card; the Vue components carry whatever classes you give them.
* **Run more than one image.**  Extra Credit Project 3.1.4 shows what it takes.

<ul class="pager">
  <li class="previous"><a href="/book/3-01-02-production-web-application/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-01-04-two-images/">Next &raquo;</a><li>
</ul>
