<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-08-00-graphics/">Graphics Rendering</a></li>
  <li class="active">Margrethe, the Same in Every World</li>
</ol>

## Example Implementation 3.8.3

# Margrethe, the Same in Every World

<!-- Figures measured on 2026-12-31, on Ubuntu 24.04 with SBCL 2.7.0, Cairo 1.18.0 and the 2026-12-26 Quicklisp dist, drawing the Project's line chart of 640 by 400, 20 times each after one to warm up; the lines of code were counted with wc, and include comments and documentation. -->

The finished Margrethe is about 1,200 lines of Lisp, with 300 more of tests, in layers that each depend only on the ones below:

* **Pixels,** `src/raster.lisp` and `src/bitmaps.lisp`, about 200 lines: the rasterizer from Stage 1, which the library itself doesn't draw with, but which the tests use, and the bitmap functions on opticl.
* **Fonts,** `src/fonts.lisp`, about 60 lines, which find a TrueType font and measure text in it, for every backend.
* **Charts as data,** `src/scales.lisp` and `src/charts.lisp`, about 260 lines: nice ticks, scales, and the layout of a chart as a list of shapes.
* **The protocol and its backends,** `src/protocol.lisp`, `src/backends.lisp` and `src/cairo.lisp`, about 280 lines: six generic functions, and a class with six methods for each of Vecto, Cairo and SVG.
* **The service,** `src/server.lisp`, about 230 lines, in a system of its own: parsing JSON and CSV, checking everything, choosing the format, and caching.
* **Testing images,** `src/compare.lisp`, 40 lines, and the reference images in `tests/references`.
* **Generative art,** `src/art.lisp`, from the Extra Credit Project, in a system of its own too, since it needs SDL2 and OpenGL.

Of those layers, only the backends know about any graphics library, and only `call-with-backend` knows about files; everything above them is plain Lisp data, which is why most of Margrethe's tests don't draw anything at all.

### The Backends, Compared

| Backend | Formats | Line chart, PNG | PDF | SVG | Needs |
|---|---|---|---|---|---|
| Vecto | PNG | 52 ms, 28 KB | No | No | Nothing outside Lisp |
| Cairo | PNG, PDF, SVG | 4.8 ms, 24 KB | 0.7 ms, 9 KB | 0.9 ms, 38 KB | Cairo, and Fontconfig to find its fonts |
| SVG, with cl-svg | SVG | No | No | 0.6 ms, 4 KB | Nothing outside Lisp |

Vecto is ten times slower than Cairo at a PNG of this size, since it's written in Lisp for clarity, and rasterizes every letter's outline as a path, where Cairo is written in C, and caches the glyphs that it has drawn.  Fifty milliseconds is still quick enough for a service that caches what it draws, and Vecto's PNG is the only one that a program can produce without a C library, which matters for a standalone binary, as Chapter 3.6 found.  Cairo's SVG is the largest file, since it turns every letter into a path; Margrethe's own is the smallest, and its text is real text.  Laying the chart out takes too little time to measure.

### Suggestions for Improving It

* **More kinds of chart.**  Areas, stacked bars, histograms, which need their bins chosen as carefully as ticks, and box plots.  Each is a new branch of the layout, and nothing in the backends changes.
* **A grammar of graphics.**  ggplot2 describes a chart as data mapped onto aesthetics, such as X, Y and colour, through scales, and drawn as geometry, such as points, lines and bars, in layers.  Margrethe's layout already separates scales from shapes; making the mapping explicit would let one chart combine a line, its points and a band around it.
* **Interactive SVG.**  SVG can carry a `<title>` inside each shape, which a browser shows as a tooltip, and links; the SVG backend could give each point its values, at no cost to the other backends.
* **A LispWorks Graphics Ports backend.**  `gp:draw-line`, `gp:draw-rectangle`, `gp:draw-polygon`, `gp:draw-circle` and `gp:draw-string` map onto the protocol nearly one for one; drawing on a pixmap, and saving it with `gp:externalize-image`, would give LispWorks a backend with no foreign library, and drawing on a CAPI pane would show charts on the screen.  TODO(verify) the details against the LispWorks 8.1 CAPI manual.
* **A better cache.**  Emptying the cache when it's full is crude; a least-recently-used cache keeps the charts that are asked for often, and an `ETag` header, from a hash of the request, would let browsers keep them too.

<ul class="pager">
  <li class="previous"><a href="/book/3-08-02-plotting-service/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-08-04-generative-art/">Next &raquo;</a><li>
</ul>
