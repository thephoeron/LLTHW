<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-01-00-web-apps/">Real-World Web Applications</a></li>
  <li class="active">Two Images, One Site</li>
</ol>

## Extra Credit Project 3.1.4

# Two Images, One Site

<!-- Replayed on 2026-12-30 with the same versions as Project 3.1.2, two images of the notice board on the same computer, and Caddy 2.6.2 from Ubuntu 24.04's packages.  The systemd template unit below wasn't run in the workspace, which has no systemd. -->

A single image of the notice board is a single point of failure: while it restarts, for a crash or for a new version, nobody can use the board.  Run two images instead, behind the same reverse proxy, and you can replace one while the other keeps serving, so that the board never goes down.  In this Project, you'll make the notice board ready to run as two images, or as many as you like, and replace them one at a time.

### Requirements

* Runs as two images on the same server, on different ports, behind one reverse proxy
* Sends each new notice to every browser that's watching, whichever image it's connected to
* Keeps serving while either image is replaced

### Tools

Everything from Project 3.1.2, and nothing else: PostgreSQL itself carries the news between the images.

### Building It

#### What Has to Move Out of the Image

Most of the notice board's state already lives outside the image.  The notices and accounts have been in PostgreSQL since Stages 4 and 6, and so have the sessions, so a browser can send one request to one image and its next request to the other, and stay signed in.  The static files are only files, which both images read.  What's left is `*listeners*`, the WebSocket connections, and those can't move: each connection is a socket that belongs to the image that accepted it, so a notice posted through one image reaches only the browsers connected to that one.

The images need a way to tell each other about each new notice, and PostgreSQL has one built in: `NOTIFY` sends a message on a named *channel* to every connection that has run `LISTEN` on that channel.  Each image keeps one connection of its own listening on the `notices` channel, in a thread of its own, and when news of a notice arrives, it sends that notice to its own browsers.  `publish-notice` no longer calls `broadcast` itself; it sends the notice's number to the channel, and every image, the one that posted it included, hears about it and broadcasts it.

##### In the File

In `src/live.lisp`, replace `publish-notice`, and add `listen-for-notices` after it:

```lisp
(defun publish-notice (account title body)
  "Post a new notice from ACCOUNT, and tell every image of the board about it through PostgreSQL, so that each one can send it to the browsers that are watching it.  Return the notice."
  (let ((notice (post-notice account title body)))
    (pomo:query (:select (:pg-notify "notices" (princ-to-string (notice-id notice)))))
    notice))

(defun listen-for-notices ()
  "Start a thread that waits on its own database connection for news of each new notice, from any image of the board, and sends the notice to the browsers watching this one."
  (bt:make-thread
   (lambda ()
     (pomo:with-connection (append (subseq *database-spec* 0 4) '(:pooled-p nil))
       (pomo:execute "listen notices")
       (loop
         (multiple-value-bind (channel payload) (cl-postgres:wait-for-notification pomo:*database*)
           (declare (ignore channel))
           (let ((notice (find-notice (parse-integer payload))))
             (when notice
               (broadcast notice)))))))
   :name "notice listener"))
```

In `src/main.lisp`, start listening once the exit hook is in place:

```lisp
(defun main ()
  "Run the notice board as a program: set it up from the environment, bring the database up to date, and serve on 127.0.0.1, for the reverse proxy in front of it, until asked to stop."
  (configure)
  (let ((port (parse-integer (setting "BOONDOCK_PORT" "5000")))
        (applied (migrate)))
    (format t "~&Applied migrations: ~:[none~;~:*~{~d~^, ~}~].~%" applied)
    (format t "Serving the notice board on 127.0.0.1:~d.~%" port)
    (finish-output)
    #+sbcl (push 'shut-down sb-ext:*exit-hooks*)
    (listen-for-notices)
    (clack:clackup (lack:builder :accesslog (make-app))
                   :server :hunchentoot :address "127.0.0.1" :port port
                   :use-thread nil :debug nil :silent t)))
```

`publish-notice` sends only the notice's number, not the notice itself, because a notification can carry at most 8,000 bytes, and a notice's body can be longer than that; each image then reads the notice from the database.  PostgreSQL delivers a notification once the transaction that sent it commits, and since `post-notice` has already committed the notice by then, every image finds it.  The listening connection waits in `wait-for-notification` for as long as the image runs, so it doesn't come from the pool, where it would take a connection away from the requests for good.

#### Two Images, and a Proxy in Front of Them

Build the executable, as in Stage 9, and start two images of it, in two terminals: the first on port 5000, and the second on port 5001.

##### On the Command Line

```
$ sbcl --noinform --non-interactive --eval '(ql:quickload "boondock" :silent t)' --eval '(boondock::build-front-end)' --eval '(asdf:make "boondock")'
$ cp boondock ~/release/ && cp -r static ~/release/
$ cd ~/release
$ BOONDOCK_DATABASE_USER=you BOONDOCK_DATABASE_PASSWORD=secret BOONDOCK_SECURE_COOKIES=no BOONDOCK_PORT=5000 ./boondock
```

And in a second terminal:

```
$ cd ~/release
$ BOONDOCK_DATABASE_USER=you BOONDOCK_DATABASE_PASSWORD=secret BOONDOCK_SECURE_COOKIES=no BOONDOCK_PORT=5001 ./boondock
```

Connect to both images from the REPL, and post a notice, which both of them hear about.  Both message handlers run in threads of their own, and could push onto `*heard*` at the same moment, so they share a lock, as in Exercise 2.9.4; without it, one `push` could overwrite the other, and you'd hear from only one image.

##### In the REPL

```lisp
(ql:quickload '("boondock" "websocket-driver-client") :silent t)

(in-package #:boondock)

(defvar *heard* '())

(defvar *heard-lock* (bt:make-lock "heard"))

(defun listen-to (port)
  "Open a WebSocket to the image of the board on PORT, and keep PORT in *HEARD* for each message it sends."
  (let ((client (wsd:make-client (format nil "ws://localhost:~d/live" port))))
    (wsd:on :message client (lambda (message)
                              (declare (ignore message))
                              (bt:with-lock-held (*heard-lock*)
                                (push port *heard*))))
    (wsd:start-connection client)
    client))

(defvar *clients* (list (listen-to 5000) (listen-to 5001)))

(sleep 0.5)

(pomo:with-connection *database-spec*
  (notice-id (publish-notice (authenticate "Maureen" "Tertius-1882")
                             "Two images" "Both of them should hear about this one.")))

(sleep 0.5)

(sort (copy-list *heard*) #'<)
```

##### What You Should See

```lisp
* (ql:quickload '("boondock" "websocket-driver-client") :silent t)
("boondock" "websocket-driver-client")

* (in-package #:boondock)
#<PACKAGE "BOONDOCK">

* (defvar *heard* '())
*HEARD*

* (defvar *heard-lock* (bt:make-lock "heard"))
*HEARD-LOCK*

* (defun listen-to (port)
    "Open a WebSocket to the image of the board on PORT, and keep PORT in *HEARD* for each message it sends."
    (let ((client (wsd:make-client (format nil "ws://localhost:~d/live" port))))
      (wsd:on :message client (lambda (message)
                                (declare (ignore message))
                                (bt:with-lock-held (*heard-lock*)
                                  (push port *heard*))))
      (wsd:start-connection client)
      client))
LISTEN-TO

* (defvar *clients* (list (listen-to 5000) (listen-to 5001)))
*CLIENTS*

* (sleep 0.5)
NIL

* (pomo:with-connection *database-spec*
    (notice-id (publish-notice (authenticate "Maureen" "Tertius-1882")
                               "Two images" "Both of them should hear about this one.")))
4

* (sleep 0.5)
NIL

* (sort (copy-list *heard*) #'<)
(5000 5001)
```

The notice went out once, through PostgreSQL, and each image sent it to the browser connected to it.

Now put Caddy in front of both images.  In a Caddyfile, `reverse_proxy` takes any number of upstreams, and these options tell it how to share the requests between them: `round_robin` takes turns, `health_uri` and `health_interval` make Caddy check each image's `/health` page every two seconds, and stop sending requests to one that doesn't answer, and `lb_try_duration` makes Caddy try another image for up to five seconds when a request fails, rather than answering with an error.  For your own computer, write this in `~/release/Caddyfile`, and start Caddy with it in a third terminal, as in Stage 9:

```
localhost:8443 {
	tls internal
	reverse_proxy 127.0.0.1:5000 127.0.0.1:5001 {
		lb_policy round_robin
		lb_try_duration 5s
		health_uri /health
		health_interval 2s
	}
}
```

#### Replacing One Image at a Time

In a fourth terminal, ask for the health check four times through Caddy, then stop the image on port 5000, which is the older of the two, and ask four more times.

##### On the Command Line

```
$ for i in 1 2 3 4; do curl -sk -o /dev/null -w '%{http_code} ' https://localhost:8443/health; done; echo
$ pkill -TERM -o -x boondock
$ for i in 1 2 3 4; do curl -sk -o /dev/null -w '%{http_code} ' https://localhost:8443/health; done; echo
```

##### What You Should See

```
$ for i in 1 2 3 4; do curl -sk -o /dev/null -w '%{http_code} ' https://localhost:8443/health; done; echo
200 200 200 200 

$ pkill -TERM -o -x boondock

$ for i in 1 2 3 4; do curl -sk -o /dev/null -w '%{http_code} ' https://localhost:8443/health; done; echo
200 200 200 200 
```

Every request was answered, before and after the first image stopped, since Caddy sent them all to the second once it knew the first was gone.  That's all it takes to replace the board without stopping it: build the new version, stop one image and start it again from the new build, wait for its health check to pass, and then do the same with the other.  If a new version changes the database, its migrations run when its first image starts, while the old version is still running in the other image, so every migration has to keep the old version working too; adding a table or a column that may be null, as migration 2 did, is safe, while renaming or dropping one takes two releases, one to stop using it, and another to change it.

On your server, a systemd *template unit* can run as many images as you like from one file.  Save the service from Stage 9 as `/etc/systemd/system/boondock@.service`, take `BOONDOCK_PORT` out of `/etc/boondock.env`, and add `Environment=BOONDOCK_PORT=%i` to its `[Service]` section, where systemd replaces `%i` with whatever follows the `@` in the service's name.  Then `sudo systemctl enable --now boondock@5000 boondock@5001` starts both images, and `sudo systemctl restart boondock@5000` replaces one at a time.

<!-- TODO(verify): the systemd template unit above wasn't run in the workspace, which has no systemd; verify it on a server before the chapter is published. -->

<ul class="pager">
  <li class="previous"><a href="/book/3-01-03-boondock-notice-board/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-00-typesetting/">Next &raquo;</a><li>
</ul>
