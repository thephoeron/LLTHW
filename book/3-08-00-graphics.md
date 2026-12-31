<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Graphics Rendering</li>
</ol>

## Chapter 3.8

# Graphics Rendering

> TODO(epigraph): <em>Job: A Comedy of Justice</em>, Ch. 28, p. 429, "There is an artistic principle".
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A): the Project builds the plotting service on a charting library of the reader's own, with scales, axes and nice tick marks, drawn through a backend protocol (as Chapter 3.4's interface layer was) onto Vecto for PNG, Cairo for PDF and SVG, and cl-svg for SVG written directly; before any library draws a pixel, the reader writes a small anti-aliased scanline rasterizer, to see what Vecto and Cairo do for them; bitmaps are read, processed and written with opticl; the service runs on Clack and Lack from Chapter 3.1, and charts are checked by tests that compare images within a tolerance; and Sketch moves to a new Extra Credit Project 3.8.4, since it needs SDL2 and OpenGL, which a server doesn't have.  Plotting data for analysis, with Lisp-Stat's plot and Vega-Lite, is left to Chapter 3.10, and only pointed to here. -->

<!-- Libraries checked on 2026-12-31, in the 2026-12-26 Quicklisp dist: Vecto 1.6 (BSD), by Zach Beane, on cl-vectors (MIT), zpng (BSD) and zpb-ttf (BSD); cl-cairo2 (Boost 1.0), last released in 2021, binding Cairo (LGPL 2.1 or MPL 1.1), with Ubuntu 24.04's libcairo2 1.18.0; cl-svg (MIT); opticl (BSD); imago (LLGPL); Sketch (MIT), on cl-sdl2 (MIT), with Ubuntu's libsdl2 2.30.0; and, mentioned in the Case Study but not used: CEPL (BSD 2-Clause), eazy-gnuplot (LLGPL), vgplot (GPL) and Lisp-Stat's plot (MS-PL).  Regular chapters it builds on: 1.25 (octets, for the rasterizer's PNG), 1.27 (the mathematics of the course), 2.5 (CLOS, for the backend protocol), and Chapters 3.1 and 3.4.  Code examples will take their names from Job: A Comedy of Justice, to be chosen in Step B and verified by the author. -->

Graphics rendering and generation is a fairly popular topic in Lisp, and as such there are a number of libraries already available to assist the developer, from vector art and charts to sketches that move while you change the code behind them.

A natural extension to this topic is the visualization of data---you could simply plot your data on a graph, but sometimes you want something more dynamic and engaging.  Lisp is a very useful ally in this task.

In this chapter, you'll find out what a renderer does by writing a small one, which turns shapes into anti-aliased pixels, and then draw with the libraries that do it properly: Vecto, which is written entirely in Common Lisp, and Cairo, through `cl-cairo2`, which can write PNG, PDF and SVG from the same drawing.  You'll build a charting library of your own on top of them, with one protocol and a backend for each, and serve its charts over HTTP, from data posted to a web server like Chapter 3.1's.  And for extra credit, you'll try your hand at generative art, with Sketch.

This chapter contains:

* Case Study 3.8.1: Charts, Images and Generative Art
* Project 3.8.2: A Web-Based Data Plotting Service
* Example Implementation 3.8.3: To be named in Step B
* Extra Credit Project 3.8.4: Generative Art with Sketch

## Case Study 3.8.1

**Charts, Images and Generative Art**

* The problem: drawing from code and data, for files, for print and for the web; vector graphics and raster graphics, and what it takes to turn one into the other
* Open source, in Lisp: Vecto, and the cl-vectors, zpng and zpb-ttf libraries under it; cl-cairo2 and Cairo; cl-svg; opticl and imago, for bitmaps; Sketch and CEPL, for interactive graphics; and gnuplot through eazy-gnuplot and vgplot, with Lisp-Stat's plot for Chapter 3.10
* Outside Lisp, for comparison: Cairo's and Skia's places in browsers and desktops, matplotlib and ggplot2's grammar of graphics, and Processing, which Sketch follows
* Commercial: LispWorks' Graphics Ports, which draw on CAPI's panes, on pixmaps saved as images, and on the printer
* In the second half, in the first person: why a chart is a set of decisions about scales and ticks before it's a picture, and why the same drawing should reach every format through one protocol

## Project 3.8.2

**A Web-Based Data Plotting Service**

### Requirements

* A small rasterizer of the reader's own, which fills paths with anti-aliasing and writes PNG files, to compare with the libraries
* A charting library: scales, axes with nice tick marks, labels in a TrueType font, and line, bar and scatter charts
* One drawing protocol, with backends for Vecto (PNG), Cairo (PNG, PDF and SVG) and cl-svg (SVG), so that every chart reaches every format
* Bitmaps read, resized and written with opticl
* A service on Clack and Lack that takes data as JSON or CSV over HTTP, and sends back a chart in the format that the client asks for
* Tests that compare rendered charts with reference images, within a tolerance

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.
* Open source: **Vecto** (BSD), with **cl-vectors** (MIT), **zpng** (BSD) and **zpb-ttf** (BSD); **cl-cairo2** (Boost 1.0), with **Cairo** (LGPL 2.1 or MPL 1.1) installed; **cl-svg** (MIT); **opticl** (BSD); **Clack** and **Lack** (MIT), and the JSON library from Chapter 3.1; **FiveAM** (BSD).
* Commercial, for comparison: **LispWorks** 8.1, with CAPI's Graphics Ports.

### Building It

#### Stage 1: A Rasterizer of Your Own

* Points, lines and polygons as numbers, and filling a polygon a scanline at a time with the non-zero winding rule
* Anti-aliasing by coverage: how much of each pixel a shape covers, and blending colours with alpha
* Writing the pixels to a PNG file with zpng, and comparing them with Vecto's for the same shape

#### Stage 2: Vector Graphics with Vecto

* Paths, fills and strokes, line joins and caps, Bézier curves and transformations
* Text in a TrueType font, through zpb-ttf, and measuring it to place it

#### Stage 3: Cairo with cl-cairo2

* The same drawing through Cairo, to PNG, PDF and SVG surfaces
* What Cairo adds: gradients, clipping, and text laid out by its own font machinery; and what binding a C library means for deployment, after Chapter 3.6

#### Stage 4: Bitmaps with opticl

* Images as Lisp arrays: reading PNG and JPEG files, cropping, resizing and filtering them, and writing them back
* Composing a rendered chart with a bitmap, such as a logo

#### Stage 5: A Charting Library

* Scales from data to the page, linear and logarithmic, and nice tick marks, by Paul Heckbert's algorithm
* Axes, labels, legends, and line, bar and scatter charts, as data that describes the chart before anything draws it

#### Stage 6: One Protocol, Every Format

* A drawing protocol of generic functions, with a backend for Vecto, one for Cairo, and one that writes SVG with cl-svg, as Chapter 3.4's interface layer had one for each toolkit
* The same chart in PNG, PDF and SVG, and where the formats differ: fonts, pixels and hairlines

#### Stage 7: Plotting Data for the Web

* The service on Clack and Lack: data posted as JSON or CSV, the chart's options in the query, and the format chosen from the request's `Accept` header
* Limits on the size of the data and the image, caching by the request's contents, and errors as HTTP status codes

#### Stage 8: Testing Images

* Reference images, and comparing a new rendering with one within a tolerance, since antialiasing and font hinting differ between versions of a library
* An image of the differences, for when a test fails

## Example Implementation 3.8.3

* A walkthrough of the finished charting library and service
* A table of the backends: what each draws well, its size and speed, and what it depends on
* Suggestions for improving it: more kinds of chart, a grammar of graphics, interactive SVG, and a LispWorks Graphics Ports backend

## Extra Credit Project 3.8.4

**Generative Art with Sketch**

* Sketch's model, from Processing: a window, a draw function called for every frame, and state that changes between frames
* Generative pieces from noise, randomness and simple rules, changed while they run, from the REPL
* Saving frames as PNG files, and running Sketch without a display, under Xvfb

<ul class="pager">
  <li class="previous"><a href="/book/3-07-04-recompiling-6502/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-00-audio/">Next &raquo;</a><li>
</ul>
