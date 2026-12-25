<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-15-00-agent-oriented/">Agent-Oriented Programming</a></li>
  <li class="active">Auctions</li>
</ol>

## Extra Credit Exercise 2.15.20

# Auctions


When agents compete for something scarce, such as the single landing slot at the spaceport, an *auction* decides who gets it.  In an *English auction*, the auctioneer announces a price, and raises it step by step while more than one bidder is still willing to pay it; when only one is left, that bidder wins, at the last price.  Each bidder needs only one private number, the most it will pay, its *valuation*, and the protocol never asks anyone to reveal it: the winner is the bidder who values the slot most, and pays about the second-highest valuation.

### In the REPL

```lisp
(load "agents.lisp")

(defclass bidder (agent)
  ((valuation :initarg :valuation :reader valuation :documentation "The most the agent will pay."))
  (:documentation "An agent that bids in an English auction."))

(defun willing-p (bidder price)
  "Return true if BIDDER will still pay PRICE."
  (<= price (valuation bidder)))

(defun english-auction (bidders start step)
  "Run an English auction among BIDDERS, from START, raising by STEP; return the winner's name, the price,
and the rounds, each the price and the names of those still willing."
  (loop with rounds = '()
        for price from start by step
        for willing = (remove-if-not (lambda (bidder) (willing-p bidder price)) bidders)
        do (push (list price (mapcar #'agent-name willing)) rounds)
        while (> (length willing) 1)
        do (setf bidders willing)
        finally (return (if willing
                            (values (agent-name (first willing)) price (nreverse rounds))
                            (values (agent-name (first bidders)) (- price step) (nreverse rounds))))))

(defparameter *bidders*
  (list (make-instance 'bidder :name "Hamadryad" :valuation 340)
        (make-instance 'bidder :name "Dora" :valuation 525)
        (make-instance 'bidder :name "Andy J" :valuation 410)))

(multiple-value-list (english-auction *bidders* 300 50))
```

### What You Should See

```lisp
* (load "agents.lisp")
T

* (defclass bidder (agent)
    ((valuation :initarg :valuation :reader valuation :documentation "The most the agent will pay."))
    (:documentation "An agent that bids in an English auction."))
#<STANDARD-CLASS BIDDER>

* (defun willing-p (bidder price)
    "Return true if BIDDER will still pay PRICE."
    (<= price (valuation bidder)))
WILLING-P

* (defun english-auction (bidders start step)
    "Run an English auction among BIDDERS, from START, raising by STEP; return the winner's name, the price,
and the rounds, each the price and the names of those still willing."
    (loop with rounds = '()
          for price from start by step
          for willing = (remove-if-not (lambda (bidder) (willing-p bidder price)) bidders)
          do (push (list price (mapcar #'agent-name willing)) rounds)
          while (> (length willing) 1)
          do (setf bidders willing)
          finally (return (if willing
                              (values (agent-name (first willing)) price (nreverse rounds))
                              (values (agent-name (first bidders)) (- price step) (nreverse rounds))))))
ENGLISH-AUCTION

* (defparameter *bidders*
    (list (make-instance 'bidder :name "Hamadryad" :valuation 340)
          (make-instance 'bidder :name "Dora" :valuation 525)
          (make-instance 'bidder :name "Andy J" :valuation 410)))
*BIDDERS*

* (multiple-value-list (english-auction *bidders* 300 50))
("Dora" 450
 ((300 ("Hamadryad" "Dora" "Andy J")) (350 ("Dora" "Andy J"))
  (400 ("Dora" "Andy J")) (450 ("Dora"))))
```

At 300, all three ships' agents were willing; at 350, the *Hamadryad*'s dropped out; at 450, only the *Dora*'s was left, so it won, at 450, a little above the *Andy J*'s valuation of 410, the second highest.  No bidder ever said what its valuation was; each only answered whether it would pay the current price.

When the last two bidders drop out at the same step, there's no single winner at that price, and the auction falls back to the last price at which someone was still willing, and the first of the bidders left then; a real auctioneer would use smaller steps, or ask the last bidders again.  Auctions are one of the main tools of multi-agent systems, because they allocate resources efficiently among agents that don't trust each other, using only what each agent is willing to reveal, and the field of *mechanism design* studies which auctions give bidders a reason to bid honestly.

<ul class="pager">
  <li class="previous"><a href="/book/2-15-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-15-21-learning/">Next &raquo;</a><li>
</ul>
