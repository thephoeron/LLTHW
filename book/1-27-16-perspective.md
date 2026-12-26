<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Perspective</li>
</ol>

## Exercise 1.27.16

# Perspective

Distant objects look smaller than nearby ones, and to draw a convincing picture of anything in space, you have to do the same.  Painters worked out the rules for this during the Renaissance, and they come down to a single division.

Imagine looking at the world through a window that is one step in front of you.  A post that is one step to your right and five steps away appears on the glass at a fifth of a step to the right, because the line from your eye to the post crosses the glass a fifth of the way along.

### In the File

Create `perspective.lisp`:

```lisp
(defun project (point)
  "Return where POINT appears on a screen one step in front of the viewer.
The viewer is at #(0 0 0), looking along the z axis.  Return NIL if
POINT isn't in front of the viewer."
  (let ((x (aref point 0))
        (y (aref point 1))
        (z (aref point 2)))
    (if (plusp z)
        (vector (/ x z) (/ y z))
        nil)))
```

### In the REPL

```lisp
(load "perspective.lisp")

(project #(1 0 5))

(loop for z from 1 to 5
      collect (project (vector -1 -1 z)))

(loop for z from 1 to 5
      collect (project (vector 1 -1 z)))

(project #(1 -1 1000000))

(equalp (project #(1 2 4)) (project #(2 4 8)))

(let ((x 1) (z -2))
  (/ x z))

(project #(1 0 -2))

(project #(1 0 0))
```

### What You Should See

```lisp
* (load "perspective.lisp")
T

* (project #(1 0 5))
#(1/5 0)

* (loop for z from 1 to 5
        collect (project (vector -1 -1 z)))
(#(-1 -1) #(-1/2 -1/2) #(-1/3 -1/3) #(-1/4 -1/4) #(-1/5 -1/5))

* (loop for z from 1 to 5
        collect (project (vector 1 -1 z)))
(#(1 -1) #(1/2 -1/2) #(1/3 -1/3) #(1/4 -1/4) #(1/5 -1/5))

* (project #(1 -1 1000000))
#(1/1000000 -1/1000000)

* (equalp (project #(1 2 4)) (project #(2 4 8)))
T

* (let ((x 1) (z -2))
    (/ x z))
-1/2

* (project #(1 0 -2))
NIL

* (project #(1 0 0))
NIL
```

The two loops follow a pair of rails that run straight into the distance, one step to either side of you.  The rails are always the same distance apart, but on the screen, they are getting closer together with every step, and if you follow them far enough, they meet at the *vanishing point* in the middle.

If you look down on yourself, the screen, and the rail to your right, you can see why:

<picture>![The viewer, with a straight line to each of five points along a rail, and the places where those lines cross the screen, which get closer together as the points get further away](/static/img/1-27-16-rail.svg)</picture>

Each orange dot is where the line from your eye to a point on the rail crosses the screen, and their heights are the same ratios that you got from the second loop.  To leave enough room between them, the graph uses a larger scale for the distance to the side than for the distance ahead.

Two different points can appear in the same place on the screen, when they are both on the same line from your eye.  A flat picture has no way to tell them apart, so when you project a point, you are giving up its distance.

The division also gives you an answer for a point behind you, which would then appear on the screen on the wrong side, and upside-down.  Points at a distance of zero can't be divided at all.  `project` returns `NIL` for both, to let you know that there is nothing to draw.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-15-space/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-17-equations/">Next &raquo;</a><li>
</ul>
