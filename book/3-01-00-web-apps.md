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

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

There is no other problem-domain more complicated than the Web.  To be a successful web developer these days, you have to wear a lot of hats---you need to be a programmer, a graphic designer, a system administrator, a DBA, a security expert, you have to know the quirks of every platform and browser, mobile or desktop, you have to keep abreast of the cutting edge.  It's an endless journey, and you'll always find the need to be better than you are.

One of the biggest problems with the Web is just how many languages you need to know to create a straightforward web application.  On top of HTML, CSS and JavaScript, there's the language that you write the server-side logic in, the web framework that goes with it, a templating language for your interfaces, SQL for your database, and a protocol like Websockets for real-time two-way communication between the server and client.

In Lisp, you can write nearly all of it in one language, from the queries that you send to the database to the pages that you send to the browser, and change any part of it while the server is running.

In this chapter, you'll build a web application that's ready for real traffic.  You'll choose a server, serve HTML and a JSON API from the same Lisp image, keep your data in a database, push updates to the browser over Websockets, and give your users accounts and sessions, before you deploy the whole thing to a cloud server, behind TLS, where it has to survive a restart.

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
