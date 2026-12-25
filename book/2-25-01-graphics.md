<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Graphics in Lisp</li>
</ol>

## Exercise 2.25.1

# Graphics in Lisp


Common Lisp's standard says nothing about graphics, sound or windows, so every Lisp program that draws does it through a library, and almost every such library is a binding to something written in C, which the operating system or the graphics card supplies.  The choices in Quicklisp range from thin bindings, which give you the C library's functions nearly as they are, to whole game engines.  `sketch` is a small library for drawing, in the style of Processing; Trial, by Yukari Hafner, is a full game engine; and `cl-sdl2`, whose Quicklisp system is `sdl2`, binds SDL2, the Simple DirectMedia Layer, which gives a program windows, 2D drawing, sound, fonts, and input from the keyboard, mouse and game controllers, on every major desktop platform.  This chapter uses `sdl2`, with its companions `sdl2-ttf` and `sdl2-mixer`, because it's close enough to the C library that what you learn carries over to any language, and to the next chapters on foreign libraries.

The bindings are Lisp, but the libraries are not, so they have to be installed separately, through your operating system's package manager: on Debian or Ubuntu, `apt install libsdl2-2.0-0 libsdl2-ttf-2.0-0 libsdl2-mixer-2.0-0`; on macOS with Homebrew, `brew install sdl2 sdl2_ttf sdl2_mixer`; on Windows, the DLLs from each library's release page on GitHub, put where your Lisp can find them, next to its executable or on your `PATH`.

Two things about calling C from Lisp show up at once.  First, SBCL turns on the processor's *floating-point traps*, so that a floating-point operation that overflows or has no meaningful result signals a Lisp error instead of quietly producing an infinity or a NaN; C libraries expect those traps to be off, and SDL's own code can set them off by doing ordinary floating-point work.  So every call into SDL here is wrapped in `float-features:with-float-traps-masked`, from the portable `float-features` library.  Second, some platforms, macOS in particular, require graphics calls to come from the program's main thread, so `sdl2:with-init` runs its body in a thread of SDL's own, and hands back the body's value when it's done.  `with-sdl` does both, for video and audio together.

Create `screen.lisp`:

```lisp
;;;; screen.lisp --- a screen to draw on, with or without a window

(defmacro with-sdl (&body body)
  "Evaluate BODY with SDL's video and audio initialized, and floating-point traps masked."
  `(float-features:with-float-traps-masked t
     (sdl2:with-init (:video :audio)
       ,@body)))
```

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features") :silent t)

(load "screen.lisp")

(multiple-value-list (sdl2:version))

(with-sdl (values (sdl2:get-current-video-driver)))

(with-sdl (list (values (sdl2:get-current-video-driver)) (sdl2:get-num-render-drivers)))

(values (sdl2:get-current-video-driver))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features") :silent t)
("sdl2" "float-features")

* (load "screen.lisp")
T

* (multiple-value-list (sdl2:version))
(2 30 0)

* (with-sdl (values (sdl2:get-current-video-driver)))
"offscreen"

* (with-sdl (list (values (sdl2:get-current-video-driver)) (sdl2:get-num-render-drivers)))
("offscreen" 3)

* (values (sdl2:get-current-video-driver))
NIL
```

`sdl2:version` reported the version of the SDL2 library the bindings found, as major, minor and patch numbers.  Inside `with-sdl`, SDL was running, and reported its video driver, and the number of renderers it can draw with.  `sdl2:get-current-video-driver` returns a second value, the C string it read the name from, which `values` leaves off.  The transcripts in this chapter were made on a computer with no display, using SDL's `offscreen` driver, which draws into memory and never shows anything; on your computer the driver will be your platform's, such as `x11` or `wayland` on Linux, `cocoa` on macOS, or `windows`, and the windows the later exercises open will appear on your screen.

Outside `with-sdl`, SDL had been shut down again, and had no video driver at all.  Every exercise in this chapter wraps its work in `with-sdl` the same way, starting SDL, doing the work and shutting it down, which is slower than leaving it running, and means each form at the REPL starts from a clean state.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-00-2d-game/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-02-screen/">Next &raquo;</a><li>
</ul>
