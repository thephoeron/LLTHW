<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-08-00-graphics/">Graphics Rendering</a></li>
  <li class="active">Charts, Images and Generative Art</li>
</ol>

## Case Study 3.8.1

# Charts, Images and Generative Art

<!-- Sources checked on 2026-12-31: the system definitions, licences, READMEs and source of Vecto 1.6, cl-vectors, zpng, zpb-ttf, cl-cairo2, cl-svg, opticl, imago, Sketch, CEPL, eazy-gnuplot, vgplot and Lisp-Stat's plot, in the 2026-12-26 Quicklisp dist; Cairo 1.18.0, as Ubuntu 24.04 packages it; and Paul Heckbert's "Nice Numbers for Graph Labels", in Graphics Gems (1990).  The descriptions of Skia, matplotlib, ggplot2, Processing and LispWorks' Graphics Ports, and the authors named for the Lisp libraries, are from the author's and Claude's knowledge, and weren't checked against their latest releases: TODO(verify). -->

Programs draw for many reasons: a chart for a report, a thumbnail for a web page, a diagram generated from a program's own data, a picture made from nothing but rules and randomness.  The results go to different places, each with its own needs.  A screen and a PNG file are grids of pixels, and want *raster* graphics, drawn once at their final size; a PDF for print, or an SVG file for a web page that can be zoomed, want *vector* graphics, which describe shapes, and are drawn at whatever size they're shown.  The same drawing usually has to reach more than one of them, so the libraries that matter most are the ones that can draw the same shapes into several formats, and the hard part of the work is turning vectors into pixels, which every one of them does somewhere.

Open source, in Lisp:

* **Vecto** (BSD), by Zach Beane, draws in the style of PostScript, paths filled and stroked, with gradients, transformations and TrueType text, and writes PNG.  It's written entirely in Lisp, on three libraries of its own kind: **cl-vectors** (MIT), by Frédéric Jolliton, which rasterizes paths with exact anti-aliasing; **zpng** (BSD), which writes PNG; and **zpb-ttf** (BSD), which reads TrueType fonts.  Needing nothing outside Lisp makes it the easiest to deploy of all of them.
* **cl-cairo2** (Boost 1.0) binds **Cairo** (LGPL 2.1 or MPL 1.1), the C library that GTK and many other programs draw with, which writes PNG, PDF, SVG and PostScript, and draws on windows and printers.  It's the most capable of them, and the only one that needs a C library installed.
* **cl-svg** (MIT) writes SVG directly, as XML, for a browser to draw; and SVG can be written with any XML library.
* For bitmaps: **opticl** (BSD), by Cyrus Harmon, treats images as Lisp arrays, and reads, writes, resizes and filters them; **imago** (LLGPL) does much the same.
* For interactive graphics: **Sketch** (MIT), by Danilo Vidovic, follows Processing, a window with a function that draws every frame, on SDL2 and OpenGL; **CEPL** (BSD 2-Clause), by Chris Bagley, makes OpenGL itself Lisp-like, shaders included.
* For plotting: **eazy-gnuplot** (LLGPL) and **vgplot** (GPL) drive gnuplot, a separate program, from Lisp; and Lisp-Stat's **plot** (MS-PL) writes Vega-Lite specifications, which a browser draws, and which Chapter 3.10 uses for data analysis.

Outside Lisp, the same split runs through most graphics: Cairo draws much of the Linux desktop, and **Skia**, Google's library, draws Chrome, Android and Flutter, and both draw the same shapes onto screens, images and PDFs.  For charts, **matplotlib**, in Python, draws through backends, one for each format, as Margrethe does; and **ggplot2**, in R, builds charts from Leland Wilkinson's *grammar of graphics*, which describes a chart as data mapped onto scales and drawn as geometry, as data first and pictures second.  **Processing**, by Casey Reas and Ben Fry, gave artists and designers a way into programming, and much of the generative art made since is written in it or in its descendants; Sketch brings its model to Lisp.

Commercial:

* **LispWorks' Graphics Ports**, part of CAPI, draw lines, shapes, images and text through one interface onto a pane on the screen, onto a pixmap, which can be saved as an image file, or onto a printer, which on macOS and Windows can print to a PDF; Chapter 3.4 drew on its panes.

The rest of this Case Study is how I think about charts, more than about the libraries.

I think a chart is a set of decisions before it's a picture.  What range of the data to show, where the ticks go and what they say, how much room the labels need, which colour each series gets: every one of those is a choice, and every one is easier to get right, and to test, when it's made as data, before anything is drawn.  That's why Margrethe's layout is a list of shapes with every position worked out, and why its ticks come from an algorithm that's been known since 1990, and still isn't in every library: ticks at 0, 20, 40, 60, 80 and 100 tell a reader something, and ticks at 3, 26.5 and 50 only tell them where the data happened to stop.

And I think the same drawing should reach every format through one protocol.  A chart that looks one way in the PNG on a web page and another way in the PDF of the report is worse than either, since the reader can no longer trust that what they're comparing is the same; and a library that's written for one format gets a second one bolted on, a little differently, every time it's asked.  A protocol of a few drawing functions, with a backend for each library, keeps every format's differences, an axis upside down, a font found by name, a character to escape, where they belong, in one class each, and leaves the decisions about the chart in one place, where they're made once.

<ul class="pager">
  <li class="previous"><a href="/book/3-08-00-graphics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-02-plotting-service/">Next &raquo;</a><li>
</ul>
