<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-08-00-graphics/">Graphics Rendering</a></li>
  <li class="active">Generative Art with Sketch</li>
</ol>

## Extra Credit Project 3.8.4

# Generative Art with Sketch

<!-- Replayed on 2026-12-31 with SBCL 2.7.0 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with SDL2 2.30.0 and Mesa 25.2's software renderer, as an ordinary user, against a snapshot of the finished project, with SDL's offscreen video driver, since the workspace has no display.  Running it in a window on a desktop, and changing it while it runs, is TODO(verify). -->

Margrethe draws what the data says.  Generative art draws what a set of rules says, often with randomness in them, and the interesting part is seeing what the rules do: a picture that nobody drew, but that somebody designed.  **Sketch**, by Danilo Vidovic, brings Processing's way of doing it to Lisp: you define a sketch with `defsketch`, which is a class with a window, some state, and a body that draws one frame, and Sketch calls the body for every frame, with whatever the state has become.  Since it's Lisp, you can evaluate `defsketch` again while the window is open, with a change to the rules, and the running sketch picks up the new body at its next frame.

In this Extra Credit Project, you'll draw particles drifting across a field, each along the slope of *Perlin noise* where it is.  Perlin noise, which Ken Perlin invented after working on the film *Tron*, gives a value for every point in space, which changes smoothly from one point to the next, but never repeats in any obvious way, so particles that follow it move like smoke, or water, or a flock.  The field also changes slowly in time, so the paths shift as the piece runs: worlds shifting, one into the next.

Sketch draws with OpenGL, through SDL2, so it needs both installed, as Ubuntu's `libsdl2-2.0-0`, `libsdl2-image-2.0-0` and `libsdl2-ttf-2.0-0`, and Mesa's `libglu1-mesa`; and it needs a display, with a graphics driver that offers multisampling, since Sketch asks for four samples a pixel.  Xvfb, the virtual X server that Chapter 3.4 used for GTK, has no multisampled visuals in its GLX, so Sketch can't open a window there; SDL's own *offscreen* video driver can, through EGL, without any display at all, which is how the frames below were drawn.  Set `SDL_VIDEODRIVER=offscreen` before starting Lisp to use it; on a desktop, leave it unset, and the sketch opens in a window.

### In the File

The sketch is a system of its own, since nothing else in Margrethe needs SDL2 or OpenGL.  Add it to the end of `margrethe.asd`:

```lisp
(asdf:defsystem "margrethe/art"
  :description "Generative art with Sketch, for Margrethe's Extra Credit Project."
  :depends-on ("sketch")
  :components ((:module "src"
                :components ((:file "art")))))
```

Create `src/art.lisp`.  Sketch draws into a double-buffered window, so a frame can't be drawn over the last one to leave a trail; each particle keeps its last sixteen places instead, and draws its tail as a polyline every frame.  A particle that drifts off the canvas starts again somewhere else.  Every thirtieth frame is saved, with Sketch's `save-png`, and the sketch stops after 150.

```lisp
;;;; src/art.lisp
;;;;
;;;; Generative art with Sketch: a field of particles that drift along
;;;; the slopes of Perlin noise, each with a short tail, and save frames.

(defpackage #:margrethe/art
  (:use #:cl #:sketch)
  (:export #:shifting-worlds
           #:*frames-folder*))

(in-package #:margrethe/art)

(defparameter *frames-folder* (asdf:system-relative-pathname "margrethe" "out/frames/")
  "Where SHIFTING-WORLDS saves its frames, as PNG files.")

(defparameter *tail* 16
  "How many of its last places each particle's tail goes back through.")

(defun make-particles (count width height)
  "Return COUNT particles scattered over WIDTH by HEIGHT, each a list of its places, newest first, starting with one."
  (loop repeat count
        collect (list (cons (random (float width)) (random (float height))))))

(defun drift (particle width height scale time)
  "Return PARTICLE with a new place, one step along the angle that the noise gives at its last place and TIME, and its tail cut to *TAIL* places.  A particle that leaves the canvas starts again somewhere new, without a tail."
  (destructuring-bind (x . y) (first particle)
    (let* ((angle (* 4 pi (noise (* scale x) (* scale y) time)))
           (next (cons (+ x (* 2 (cos angle))) (+ y (* 2 (sin angle))))))
      (if (and (< 0 (car next) width) (< 0 (cdr next) height))
          (subseq (cons next particle) 0 (min *tail* (1+ (length particle))))
          (list (cons (random (float width)) (random (float height))))))))

(defsketch shifting-worlds
    ((title "Shifting Worlds")
     (width 480)
     (height 320)
     (particles (make-particles 600 480 320))
     (scale 0.006)
     (frame 0)
     (save-every 30)
     (last-frame 150))
  (background +white+)
  (with-pen (make-pen :stroke (hsb (mod (/ frame 300) 1) 0.7 0.6 0.6) :weight 1)
    (setf particles
          (mapcar (lambda (particle)
                    (let ((moved (drift particle width height scale (/ frame 200))))
                      (when (rest moved)
                        (apply #'polyline (loop for (x . y) in moved append (list x y))))
                      moved))
                  particles)))
  (incf frame)
  (when (zerop (mod frame save-every))
    (save-png (ensure-directories-exist
               (merge-pathnames (format nil "frame-~3,'0d.png" frame) *frames-folder*))))
  (when (= frame last-frame)
    (stop-loop)))
```

### In the REPL

Start Lisp with `SDL_VIDEODRIVER=offscreen` if you have no display, then:

```lisp
(ql:quickload "margrethe/art")

(in-package :margrethe/art)

(setf *random-state* (sb-ext:seed-random-state 42))

(noise 0.5 0.5 0)

(make-instance 'shifting-worlds)

(loop repeat 120
      until (probe-file (merge-pathnames "frame-150.png" *frames-folder*))
      do (sleep 1)
      finally (return (mapcar #'file-namestring (directory (merge-pathnames "*.png" *frames-folder*)))))
```

### What You Should See

```
* (ql:quickload "margrethe/art")
To load "margrethe/art":
  Load 1 ASDF system:
    margrethe/art
; Loading "margrethe/art"
..................................................
[package margrethe/art]..
("margrethe/art")

* (in-package :margrethe/art)
#<PACKAGE "MARGRETHE/ART">

* (setf *random-state* (sb-ext:seed-random-state 42))
#S(RANDOM-STATE :STATE #.(MAKE-ARRAY 627 :ELEMENT-TYPE '(UNSIGNED-BYTE 32)
                                     :INITIAL-CONTENTS
                                     '(0 2567483615 624 42 3107752595
                                       1895908407 3900362577 3030691166
                                       4081230161 2732361568 1361238961
                                       3961642104 867618704 2837705690
                                       3281374275 3928479052 3691474744
                                       3088217429 1769265762 3769508895
                                       2731227933 2930436685 486258750
                                       1452990090 3321835500 3520974945
                                       2343938241 928051207 2811458012
                                       3391994544 3688461242 1372039449
                                       3706424981 1717012300 1728812672
                                       1688496645 1203107765 1648758310
                                       440890502 1396092674 626042708
                                       3853121610 669844980 2992565612
                                       310741647 3820958101 3474052697
                                       305511342 2053450195 705225224
                                       3836704087 3293527636 1140926340
                                       2738734251 574359520 1493564308
                                       269614846 427919468 2903547603
                                       2957214125 181522756 4137743374
                                       2557886044 3399018834 1348953650
                                       1575066973 3837612427 705360616
                                       4138204617 1604205300 1605197804
                                       590851525 2371419134 2530821810
                                       4183626679 2872056396 3895467791
                                       1156426758 184917518 2502875602
                                       2730245981 3251099593 2228829441
                                       2591075711 3048691618 3030004338
                                       1726207619 993866654 823585707 936803789
                                       3180156728 1191670842 348221088
                                       988038522 3281236861 1153842962
                                       4152167900 98291801 816305276 575746380
                                       1719541597 2584648622 1791391551
                                       3234806234 413529090 219961136
                                       4180088407 1135264652 3923811338
                                       2304598263 762142228 1980420688
                                       1225347938 3657621885 3762382117
                                       1157119598 2556627260 2276905960
                                       3857700293 1903185298 4258743924
                                       2078637161 4160077183 3569294948
                                       2138906140 1346725611 1473959117
                                       2798330104 3785346335 4103334026
                                       3448442764 1142532843 4278036691
                                       3071994514 3474299731 1121195796
                                       1536841934 2132070705 1064908919
                                       2840327803 992870214 2041326888
                                       2906112696 4182466030 1031463950
                                       703166484 854266995 4157971695
                                       4071962029 2600094776 2770410869
                                       3776335751 2599879593 2451043853
                                       2223709058 2098813464 4008111478
                                       2959232195 3072496064 2498909222
                                       4020139729 785990520 958060279
                                       4183949075 2392404465 533774465
                                       4092066952 3967420027 1726137853
                                       2907699474 3158758391 1460845905
                                       1323598137 2446717890 3004885867
                                       3447263769 1378488047 3172418196
                                       652839901 1695052769 226007057 778836071
                                       1216725078 655651335 1850195064
                                       427367795 800074262 2241880422
                                       1713434925 339981078 1730571881
                                       672610244 1952245009 2729177102
                                       3516932475 4032720152 3177283432
                                       411893652 2440235559 3587427933 43170267
                                       39225133 3904203400 1935961247
                                       3843123487 1625453782 1337993374
                                       2095455879 3402219947 634671126 70868861
                                       3072823841 851862432 1828056818
                                       2794213810 1222863684 2164539406
                                       4249334162 1380362252 1512719097
                                       2773165233 4063118969 3041859837
                                       529421431 563872464 2478730478
                                       3168749051 4132953373 3922807735
                                       1124217574 1970058502 1744120743
                                       1906315107 1074758800 1611130652
                                       2878846041 886823888 1175456250
                                       1669874674 2428820171 1044308794
                                       3841962192 138850094 1239727126
                                       1753711876 2194286827 872797664
                                       4276240980 690338888 4087206238
                                       2279169960 1117436170 3344885072
                                       3127829945 315537090 3802787206
                                       4157203318 1637047079 3774106877
                                       3230158646 1855823338 1931415993
                                       667252379 4288528171 1587598285
                                       1096793218 1916566454 101891899
                                       2354644560 3351208292 1467125166
                                       2177732119 4122299478 3904084887
                                       2653591155 4201043109 2867379343
                                       2660555187 3641744616 4126452939
                                       326579197 2697259239 3365236848
                                       3007834487 4118919490 3306741951
                                       2285455175 1956645973 1879691841
                                       891565150 1843460149 2013381028
                                       819311674 123282948 1436558519
                                       1154343666 206804484 1650349242
                                       2142011886 304163699 2608574600
                                       2500624796 2996744833 2344192475
                                       3152512202 165571606 691170269
                                       1806226529 568535825 1243813863
                                       3068953841 3843784723 1540495237
                                       4246006858 1303595780 3288680241
                                       864868851 819595545 3230857496
                                       3574119395 1545404573 2970139338
                                       4292786727 1803072884 1374565738
                                       1736333177 1978645403 3962597126
                                       1068006206 3458125500 168085922
                                       1597587506 2052497512 1323596727
                                       2421372441 1468386547 3574947527
                                       3363915938 860279252 1309097460
                                       3065417722 1490716202 3476091722
                                       1669402145 895071221 1432690175
                                       3353592973 149850974 2789493615
                                       826939483 666980418 755367270 3988951195
                                       21783894 1924727373 1699517788
                                       1152431122 2593798113 3522529522
                                       2797535609 4018366956 2350035889
                                       3010507270 2832621820 627979167
                                       997422629 365587204 2302500352
                                       1720920631 689999548 3713985947
                                       3267499624 1971264680 1981530399
                                       1662926921 1833821660 1422522022
                                       3141447769 2727954526 4172728772
                                       1787436028 1902276939 3145551277
                                       4207627911 2497093521 4111966589
                                       3929089589 2253454030 1069424637
                                       2165048659 2848813944 2435898022
                                       2546206777 3864777677 3107311565
                                       3776562483 1040285049 3171631943
                                       2404677828 2522848682 2930777301
                                       2831905121 1436989598 602730315
                                       664177960 3959954010 3116042160
                                       2881899726 233404945 4058465099
                                       1781994751 485046222 2776777695
                                       432082123 1989128370 86344507 2510576356
                                       2194076764 1742125237 3715839140
                                       895100548 147445686 705462897 2245325113
                                       1052295404 1956014786 2916055958
                                       1829369612 2541711050 1594343058
                                       3708804266 150438233 323857098 294681952
                                       783931535 606075163 2427042904 121207604
                                       3943199031 1196785464 1818211378
                                       1788241109 3138862427 2037307093
                                       2306750301 1644605749 165986111
                                       542190743 486828112 1757411662 894543082
                                       4108143634 1232805238 3801632949
                                       3863166865 713767006 2091486427
                                       3174776264 1157004409 623072544
                                       1667151721 3361539538 696723008
                                       3247069452 682044344 1382136166
                                       1385645682 4219951151 2747881261
                                       2489355869 786564174 2040230554
                                       2967874556 1414286092 2677969656
                                       1393412218 2216095072 935533444
                                       3662643439 3285199608 3103672804
                                       522796956 3952383595 1928659176
                                       3397717710 4278554051 1984736931
                                       3559102926 1878353094 875578217
                                       2398931796 2313634006 1606027661
                                       2790634022 2334166559 1857067101
                                       666458681 1626872683 2155121857
                                       715449823 1865157100 2938814835
                                       4084911240 45488075 3474982924
                                       1750873825 2246019159 125388929
                                       1110287838 652200437 4212247716
                                       2702974687 2963764270 208692058
                                       3170393729 1378248367 752591527
                                       591629541 2253399388 2402291226
                                       3089656189 3202324513 3818308310
                                       2828131601 2690672008 3676629884
                                       1007739430 4072247562 3574795162
                                       518485611 1889402182 3687902739
                                       3410263649 2790674620 779455241
                                       3573984673 3053204735 4089925351
                                       789980683 476440431 3843536868
                                       2400661309 3139919094 1643266656
                                       113318754 428163528 2386492935
                                       3807242009 574560611 3174039857
                                       3774465602 1164640969 455942925
                                       1374407495 2562304709 1024844203
                                       521375136 417432138 1203241821
                                       2900988280 2841030991 2301700751
                                       369508560 2396447808 1891459643
                                       4225682708 3930667846 1518293357
                                       2697063889 3113075061 2411136298
                                       2836361984 4105335811 914081338
                                       2675982621 1816939127 1596754123
                                       1464603632 1598478676 1318403529
                                       4016663081 2106416852 2757323084
                                       2042842122 1175184796 2212339255
                                       1334626864 3994484893 3938045599
                                       2166620630 3036360431 397499085
                                       975931950 1868702836 3530424696
                                       3532548823 2770836469 3537418693
                                       3344319345 3208552526 1771170897
                                       4097379814 3761572528 2794194423
                                       706836738 2953105956 3446096217
                                       220984542 309619699 223913021 3985142640
                                       1757616575 2582763607 4018329835
                                       1393278443 4121569718 2087146446
                                       4282833425 807775617 1396604749
                                       3571181413 90301352 2618014643
                                       2783561793 1329389532 836540831
                                       26719530)))

* (noise 0.5 0.5 0)
NIL

* (make-instance 'shifting-worlds)
#<SHIFTING-WORLDS {1203E6DCA3}>

* (loop repeat 120
        until (probe-file (merge-pathnames "frame-150.png" *frames-folder*))
        do (sleep 1)
        finally (return (mapcar #'file-namestring (directory (merge-pathnames "*.png" *frames-folder*)))))
("frame-030.png" "frame-060.png" "frame-090.png" "frame-120.png"
 "frame-150.png")
```

<picture>![The thirtieth frame: hundreds of short golden-brown strokes spread evenly across a white canvas, each curving along the field.](/static/img/3-08-04-shifting-worlds-30.png)</picture>

<picture>![The 150th frame: the strokes, now teal, have gathered into flowing bands, curving across the canvas like currents, densest in a sweep from the middle to the bottom right.](/static/img/3-08-04-shifting-worlds.png)</picture>

`noise` returns `NIL` in the REPL: each sketch keeps its own noise, seeded when it starts, so the function only answers inside one.  There, it returns a number from 0 to 1, which `drift` turns into an angle, up to twice round the circle, so the particles can go any way.  In the first frames, the particles are where they were scattered, and their tails are short; by the 150th, they've gathered along the field's currents, where the noise's slopes lead them, and the colour has moved round the wheel of hues with time, from gold to teal.

Some things to try, with the sketch running in a window, by changing `defsketch` and evaluating it again:

* **Change the scale.**  `scale` is how quickly the noise changes across the canvas: 0.002 gives a few broad currents, and 0.02 a turbulent field of small eddies.
* **Change the rule.**  Add the angle to a slow rotation, or make the particles' speed depend on the noise too, or let them leave the canvas and come back on the other side.
* **Use Margrethe.**  A frame is a list of polylines, which Margrethe's protocol can draw too: draw the same field with the SVG backend, and you have a vector print of it, at any size.

<ul class="pager">
  <li class="previous"><a href="/book/3-08-03-margrethe/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-09-00-audio/">Next &raquo;</a><li>
</ul>
