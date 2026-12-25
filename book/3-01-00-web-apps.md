<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Real-World Web Applications</li>
</ol>

## Chapter 3.1

# Real-World Web Applications

> "Free will is a golden thread running through the frozen matrix of fixed events."
> <footer>Robert A. Heinlein, <em>The Rolling Stones</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

There is no other problem-domain more complicated than the Web.  To be a successful web developer these days, you have to wear a lot of hats---you need to be a programmer, a graphic designer, a system administrator, a DBA, a security expert, you have to know the quirks of every platform and browser, mobile or desktop, you have to keep abreast of the cutting edge.  It's an endless journey, and you'll always find the need to be better than you are.

One of the biggest problems with the Web is just how many languages you need to know to create a straightforward web application.  It's not just HTML, CSS, a splattering of JavaScript, and your choice of PHP, Python, or Perl anymore.  Now you need to learn a web framework, the language it's written in to write the server-side logic, an arbitrary templating language to create your interfaces, and new protocols like Comet or Websockets for real-time two-way communication between the server and client.

Lisp solves all these issues, and will give you an edge over the competition.  You only need to know Lisp, and you can run a web server on any platform, generate your HTML, CSS, JavaScript front-end interfaces, JSON or XML data feeds, and communicate with your clients over AJAX, Comet, REST, or Websockets.  Using a sensible front-end library, you can also ensure a graceful experience for all your users on every platform.  And never have to write a single line of any other language.

---

Extend upon the material covered earlier for building simple web apps; cover the feature and security requirements of web applications, REST endpoints, websockets, etc.

Review web frameworks in Lisp: Weblocks, RESTAS, Clack/Caveman, Anti-Web, REDSHIFTNET; refresher on underlying servers, Hunchentoot, Wookie, IOLib, teepeedee2, etc., database libraries, crane, postmodern, etc., and other web-related libraries, cl-who, cl-css, parenscript, etc.

Web app should be a live-updating feed, pulling from some standard data source in JSON.

Focus on 100% Lisp to generate/parse web languages.

Also, include an exercise that shows how to set up a secure load-balanced cloud lisp web application.

This chapter contains:

* Case Study 3.1.1: Serving Real Traffic
* Project 3.1.2: A Production Web Application
* Example Implementation 3.1.3

## Case Study 3.1.1

**Serving Real Traffic**

* The problem: a web service that must stay up, scale and stay secure under real load
* How it is solved today, and where Lisp web stacks are used in production
* Open source: Hunchentoot; Clack and Lack with Woo; Reblocks; Radiance

## Project 3.1.2

**A Production Web Application**

### Requirements

* Serves HTML and a JSON API from one Lisp image
* Persists data in a database
* Runs behind TLS and survives a restart
* Deploys to a cloud server

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Hunchentoot, Clack, Woo, a templating library, a JSON library, a database library
* Commercial: cloud hosting (any provider)

### Building It

#### Choosing a Server: Hunchentoot or Clack

#### Routing and Handlers

#### Templates and Static Assets

#### Websockets

#### Databases and ORMs for the Web

#### Serializing Data to JSON

#### Authentication and Sessions

#### Deploying a Secure Lisp Web Application in the Cloud

## Example Implementation 3.1.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-00-00-overview/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-00-typesetting/">Next &raquo;</a><li>
</ul>
