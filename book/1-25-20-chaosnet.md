<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-25-00-binary-octets-bits/">Binary Streams, Octet-Vectors, and Bit-Vectors</a></li>
  <li class="active">Calling Chaosnet</li>
</ol>

## Extra Credit Exercise 1.25.20

# Calling Chaosnet

In 1975, the people who were building the Lisp Machine at MIT had a problem.  They were giving every programmer a computer of their own, which nearly nobody had ever done, and those computers needed to share files and printers.  There was no network that could do it, so they made one, and called it *Chaosnet*.  There was no machine in the middle, telling the others what to do.  Any of them could send whenever the cable was quiet.

A machine asks for a service on Chaosnet by its name, such as `FILE`, `MAIL` or `TIME`.  For a small question, it sends one packet, called an *RFC*, for "request for connection", with the name in it.  The other machine sends one back, called an *ANS*, with the answer.  You're going to do just that.

A packet starts with a header of eight numbers.  Each one is 16 bits, and little-endian:

| Bits | What they hold |
|---|---|
| 16 | The operation, in the high eight bits.  RFC is 1, CLS is 3, and ANS is 5. |
| 16 | How many octets of data there are, up to 488.  (The top four bits count how many times the packet was passed along.) |
| 16 | The address that it's going to |
| 16 | Which conversation it belongs to there |
| 16 | The address that it's from |
| 16 | Which conversation it belongs to here |
| 16 | The number of the packet |
| 16 | The number of the last packet that arrived |

After that comes the data.

### In the File

Create `chaos.lisp`:

```lisp
(defpackage :chaos
  (:use :cl :octets)
  (:export #:encode-packet #:decode-packet #:answer)
  (:documentation "Make and read Chaosnet packets."))

(in-package :chaos)

(defun word (integer)
  "Return INTEGER as two octets, little end first."
  (integer-to-octets integer 2 :order :little))

(defun encode-packet (operation &key to from (data (make-octets 0)))
  "Return a packet from the address FROM to the address TO."
  (join (list (word (ash operation 8))
              (word (length data))
              (word to) (word 0)
              (word from) (word 1)
              (word 1) (word 0)
              data)))

(defun decode-packet (octets)
  "Return the parts of a packet that we care about, as a plist."
  (flet ((word-at (index)
           (octets-to-integer (subseq octets (* 2 index) (* 2 (1+ index)))
                              :order :little)))
    (list :operation (ldb (byte 8 8) (word-at 0))
          :to (word-at 2)
          :from (word-at 4)
          :data (subseq octets 16 (+ 16 (ldb (byte 12 0) (word-at 1)))))))

(defun answer (packet)
  "Return a packet that answers PACKET, a request for a service."
  (destructuring-bind (&key to from data &allow-other-keys)
      (decode-packet packet)
    (if (equal (octets-to-string data) "TIME")
        (encode-packet 5 :to from :from to
                         :data (integer-to-octets (get-universal-time) 4
                                                  :order :little))
        (encode-packet 3 :to from :from to
                         :data (string-to-octets "No such service")))))
```

### In the REPL

The `usocket` library lets a Lisp program send octets to another program.  Here, your REPL is both of the machines, and `127.0.0.1` is the address that every computer uses for itself, so nothing leaves your desk:

```lisp
(ql:quickload "usocket" :silent t)

(load "octets.lisp")

(load "chaos.lisp")

(defparameter *request*
  (chaos:encode-packet 1 :to #o402 :from #o401
                         :data (octets:string-to-octets "TIME")))

(octets:hex-dump *request*)

(defparameter *server*
  (usocket:socket-connect nil nil :protocol :datagram
                                  :local-host "127.0.0.1" :local-port 4275
                                  :element-type '(unsigned-byte 8)))

(defparameter *client*
  (usocket:socket-connect "127.0.0.1" 4275 :protocol :datagram
                                           :element-type '(unsigned-byte 8)))

(defun serve-once ()
  "Wait for one request, and answer it."
  (multiple-value-bind (buffer size host port)
      (usocket:socket-receive *server* (octets:make-octets 504) 504)
    (let ((reply (chaos:answer (subseq buffer 0 size))))
      (usocket:socket-send *server* reply (length reply)
                           :host host :port port))))

(defun ask (request)
  "Send REQUEST to the server, and return its answer, taken apart."
  (usocket:socket-send *client* request (length request))
  (serve-once)
  (multiple-value-bind (buffer size)
      (usocket:socket-receive *client* (octets:make-octets 504) 504)
    (chaos:decode-packet (subseq buffer 0 size))))

(defparameter *reply* (ask *request*))

*reply*

(octets:octets-to-integer (getf *reply* :data) :order :little)

(nth-value 5 (decode-universal-time
              (octets:octets-to-integer (getf *reply* :data) :order :little)
              0))

(octets:octets-to-string
 (getf (ask (chaos:encode-packet 1 :to #o402 :from #o401
                                   :data (octets:string-to-octets "CATFOOD")))
       :data))

(usocket:socket-close *client*)

(usocket:socket-close *server*)
```

### What You Should See

```lisp
* (ql:quickload "usocket" :silent t)
("usocket")

* (load "octets.lisp")
T

* (load "chaos.lisp")
T

* (defparameter *request*
    (chaos:encode-packet 1 :to #o402 :from #o401
                           :data (octets:string-to-octets "TIME")))
*REQUEST*

* (octets:hex-dump *request*)
000000  00 01 04 00 02 01 00 00 01 01 01 00 01 00 00 00  ................
000010  54 49 4D 45                                      TIME
NIL

* (defparameter *server*
    (usocket:socket-connect nil nil :protocol :datagram
                                    :local-host "127.0.0.1" :local-port 4275
                                    :element-type '(unsigned-byte 8)))
*SERVER*

* (defparameter *client*
    (usocket:socket-connect "127.0.0.1" 4275 :protocol :datagram
                                             :element-type '(unsigned-byte 8)))
*CLIENT*

* (defun serve-once ()
    "Wait for one request, and answer it."
    (multiple-value-bind (buffer size host port)
        (usocket:socket-receive *server* (octets:make-octets 504) 504)
      (let ((reply (chaos:answer (subseq buffer 0 size))))
        (usocket:socket-send *server* reply (length reply)
                             :host host :port port))))
SERVE-ONCE

* (defun ask (request)
    "Send REQUEST to the server, and return its answer, taken apart."
    (usocket:socket-send *client* request (length request))
    (serve-once)
    (multiple-value-bind (buffer size)
        (usocket:socket-receive *client* (octets:make-octets 504) 504)
      (chaos:decode-packet (subseq buffer 0 size))))
ASK

* (defparameter *reply* (ask *request*))
*REPLY*

* *reply*
(:OPERATION 5 :TO 257 :FROM 258 :DATA #(56 148 214 238))

* (octets:octets-to-integer (getf *reply* :data) :order :little)
4007040056

* (nth-value 5 (decode-universal-time
                (octets:octets-to-integer (getf *reply* :data) :order :little)
                0))
2026

* (octets:octets-to-string
   (getf (ask (chaos:encode-packet 1 :to #o402 :from #o401
                                     :data (octets:string-to-octets "CATFOOD")))
         :data))
"No such service"

* (usocket:socket-close *client*)
T

* (usocket:socket-close *server*)
T
```

The first line of the dump is the header.  `00 01` is the operation, with its little end first, and `04 00` says that there are four octets of data.  Chaosnet addresses are usually written in octal, and `#o402` and `#o401` are the second and first machines on network number 1.  The answer has a 5 for its operation, and four octets, and those four are the time.

They're a very particular time.  The rules for Chaosnet's `TIME` service say that it's the number of seconds since midnight on January 1st, 1900, in Greenwich.  Does that sound familiar?  It's exactly what `get-universal-time` returns, so `answer` didn't have to convert anything.  A Lisp Machine had no clock that kept going when it was switched off, so when you turned one on, the first thing that it did was to ask somebody for the `TIME`.

`CATFOOD` isn't a service, and the server refused it, with a CLS packet that says why.

Your packet is a real one, octet for octet, but you sent it inside another network's packet, using a protocol called UDP.  That one is the Internet's, and its own header has the big end first.  The Lisp Machines' network was little-endian, the Internet is big-endian, and here's one inside the other, with neither of them any the wiser.  Good formats are like that.

The Internet did win in the end, but Chaosnet isn't quite gone.  A group of enthusiasts keeps one running today, with old computers and simulated ones, all over the world, and Lisp Machines among them.  You can read about it, and find the original manual, at [chaosnet.net](https://chaosnet.net/).

<ul class="pager">
  <li class="previous"><a href="/book/1-25-19-hardware/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-25-21-disassemble/">Next &raquo;</a><li>
</ul>
