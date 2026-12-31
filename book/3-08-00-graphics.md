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

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit f83eb8d.  Verified in the workspace, on Ubuntu 24.04 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, Cairo 1.18.0, SDL2 2.30.0 and Mesa 25.2: every stage of the Project, replayed as an ordinary user against a snapshot of the project at the end of that stage, with the images it drew; and the Extra Credit Project's sketch, run without a display.  Not run: the font directories for macOS and Windows, and Cairo's fonts there, marked TODO(verify).  Two corrections to the outline: Sketch can't run under Xvfb, whose GLX has no multisampled visuals, which Sketch asks for, so the Extra Credit Project runs it with SDL's offscreen video driver instead; and cl-svg writes text without escaping it, so the Project's SVG backend escapes it itself, which the outline didn't foresee.  Regular chapters it builds on: 1.25 (octets, for the rasterizer's pixels), 1.27 (the mathematics of the course), 2.5 (CLOS, for the backend protocol), 2.9 (threads, for the service's cache), and Chapters 3.1 and 3.4. -->

<!-- Code examples take their names from Job: A Comedy of Justice (STYLE.md, Section 4), in which Alexander Hergensheimer is shifted from one world to the next, and only Margrethe stays the same in every one of them, as a chart should in every format: the charting library is margrethe, the ticket is for the Konge Knut, the ship that they meet on, and the generative sketch is shifting-worlds.  To be verified by the author: the names, against the novel. -->

Graphics rendering and generation is a fairly popular topic in Lisp, and as such there are a number of libraries already available to assist the developer, from vector art and charts to sketches that move while you change the code behind them.

A natural extension to this topic is the visualization of data---you could simply plot your data on a graph, but sometimes you want something more dynamic and engaging.  Lisp is a very useful ally in this task.

In this chapter, you'll find out what a renderer does by writing a small one, which turns shapes into anti-aliased pixels, and then draw with the libraries that do it properly: Vecto, which is written entirely in Common Lisp, and Cairo, through `cl-cairo2`, which can write PNG, PDF and SVG from the same drawing.  You'll build a charting library of your own on top of them, with one protocol and a backend for each, and serve its charts over HTTP, from data posted to a web server like Chapter 3.1's.  And for extra credit, you'll try your hand at generative art, with Sketch.

This chapter contains:

* Case Study: [Charts, Images and Generative Art](/book/3-08-01-charts-images-art/)
* Project: [A Web-Based Data Plotting Service](/book/3-08-02-plotting-service/)
* Example Implementation: [Margrethe, the Same in Every World](/book/3-08-03-margrethe/)
* Extra Credit Project: [Generative Art with Sketch](/book/3-08-04-generative-art/)

<ul class="pager">
  <li class="previous"><a href="/book/3-07-04-recompiling-6502/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-01-charts-images-art/">Next &raquo;</a><li>
</ul>
