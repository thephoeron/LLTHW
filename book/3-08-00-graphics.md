<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Graphics Rendering</li>
</ol>

## Chapter 3.8

# Graphics Rendering

> "If you happen to be one of the fretful minority who can do creative work, never force an idea... Be patient and you'll give birth to it when the time is ripe. Learn to wait."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

Graphics rendering and generation is a fairly popular topic in Lisp, and as such there are a number of libraries already available to assist the developer, from vector art and charts to sketches that move while you change the code behind them.

A natural extension to this topic is the visualization of data---you could simply plot your data on a graph, but sometimes you want something more dynamic and engaging.  Lisp is a very useful ally in this task.

In this chapter, you'll draw vector graphics with Vecto, which is written entirely in Common Lisp, and then with Cairo, through `cl-cairo2`, and turn them into both vector and bitmap image files.  You'll use what you've learned to build a service that takes data over HTTP and sends back a chart, on top of a web server from Chapter 3.1, and then try your hand at generative art, with Sketch.

This chapter contains:

* Case Study 3.8.1: Charts, Images and Generative Art
* Project 3.8.2: A Web-Based Data Plotting Service
* Example Implementation 3.8.3

## Case Study 3.8.1

**Charts, Images and Generative Art**

* The problem: generating graphics from code and data
* Open source: Vecto; cl-cairo2; Sketch

## Project 3.8.2

**A Web-Based Data Plotting Service**

### Requirements

* Renders charts from data as PNG and vector output
* Served over HTTP

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Vecto, cl-cairo2, Sketch, a web server from Chapter 3.1

### Building It

#### Vector Graphics with Vecto

#### More Vecto

#### Raster Graphics

#### Cairo with cl-cairo2

#### Plotting Data

#### Plotting Data for the Web

#### Creative Coding with Sketch

## Example Implementation 3.8.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-07-00-binary-analysis/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-00-audio/">Next &raquo;</a><li>
</ul>
