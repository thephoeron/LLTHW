<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-25-00-2d-game/">Extra Credit: Write a 2D Game</a></li>
  <li class="active">Frames and Foreign Memory</li>
</ol>

## Exercise 2.25.4

# Frames and Foreign Memory


A game draws a *frame*, a whole picture, many times a second: it clears the screen, draws everything where it is now, shows the frame, and starts again.  Drawing from scratch every frame is simpler than working out what changed since the last one, and at 320 by 240 pixels, a computer can do it hundreds of times a second in software.  `sdl2:get-ticks` counts the milliseconds since SDL started, which is enough to time frames, and `sdl2:delay` waits for a number of milliseconds without using the processor, which is how a game keeps from drawing faster than anyone can see.

Drawing frame after frame is also where foreign memory starts to matter.  `cl-sdl2` wraps most of what SDL allocates in a Lisp object with a *finalizer*, a function the garbage collector calls when the Lisp object becomes garbage, which frees the C memory, so a rectangle from `sdl2:make-rect`, or a surface of text from `sdl2-ttf`, is freed eventually, by the collector's finalizer thread, at a time you don't choose.  Freeing such an object yourself as well frees it twice, and a C library freeing memory twice can crash the whole image, as these exercises found out the hard way while they were being written.  So there are three rules: free what you created explicitly and nothing will free for you, as `close-screen` does; never free what the bindings collect for you; and for anything made in a loop, prefer a form like `sdl2:with-rects`, which frees at a known time, so that the garbage collector isn't left with thousands of finalizers to run.

### In the REPL

```lisp
(ql:quickload '("sdl2" "float-features") :silent t)

(load "screen.lisp")

(with-sdl
  (with-screen (screen :title "Frames")
    (let ((start (sdl2:get-ticks)))
      (dotimes (frame 120)
        (clear-screen screen 30 30 35)
        (fill-box screen (* frame 2) 100 20 20 50 80 200)
        (show screen)
        (sdl2:delay 10))
      (list (pixel screen 250 110) (>= (- (sdl2:get-ticks) start) 1200)))))

(with-sdl
  (with-screen (screen :window nil)
    (let ((start (sdl2:get-ticks)))
      (dotimes (frame 1000)
        (clear-screen screen 30 30 35)
        (fill-box screen (mod frame 300) 100 20 20 50 80 200)
        (show screen))
      (values (round (* 1000 1000) (max 1 (- (sdl2:get-ticks) start)))))))

(with-sdl (type-of (sdl2:make-rect 0 0 10 10)))
```

### What You Should See

```lisp
* (ql:quickload '("sdl2" "float-features") :silent t)
("sdl2" "float-features")

* (load "screen.lisp")
T

* (with-sdl
    (with-screen (screen :title "Frames")
      (let ((start (sdl2:get-ticks)))
        (dotimes (frame 120)
          (clear-screen screen 30 30 35)
          (fill-box screen (* frame 2) 100 20 20 50 80 200)
          (show screen)
          (sdl2:delay 10))
        (list (pixel screen 250 110) (>= (- (sdl2:get-ticks) start) 1200)))))
((50 80 200) T)

* (with-sdl
    (with-screen (screen :window nil)
      (let ((start (sdl2:get-ticks)))
        (dotimes (frame 1000)
          (clear-screen screen 30 30 35)
          (fill-box screen (mod frame 300) 100 20 20 50 80 200)
          (show screen))
        (values (round (* 1000 1000) (max 1 (- (sdl2:get-ticks) start)))))))
34483

* (with-sdl (type-of (sdl2:make-rect 0 0 10 10)))
SDL2-FFI:SDL-RECT
```

On your computer, a blue box slid across the window for a little over a second.  It ended with its left edge at 238 pixels, so the point read back, at 250, was inside it; the frames took at least 1200 milliseconds, since each waited 10.

Without a window and without waiting, the same drawing ran at thousands of frames a second, which is the work a frame costs in software, and the number on your computer will differ.  A game needs sixty, so most of the time between frames is spent waiting, which is the time the game logic of the next exercises fits into.

The last form shows what `make-rect` returns: an object of the bindings' own type, wrapping the C structure, with a finalizer attached.  It was garbage as soon as the form returned, and the collector will free its memory whenever it next runs.

<ul class="pager">
  <li class="previous"><a href="/book/2-25-03-drawing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-25-05-sprites/">Next &raquo;</a><li>
</ul>
