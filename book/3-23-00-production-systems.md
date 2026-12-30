<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Production Systems: The Rules Decide</li>
</ol>

## Chapter 3.23

# Production Systems: The Rules Decide

> TODO(epigraph): <em>The Door into Summer</em>, Ch. 12, "They made the predictable fuss".
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

<!-- Outline written on 2026-12-25 (STYLE.md, Section 9), following Decision 37, and approved by the Phoeron the same day. Scope: forward-chaining production systems, built from nothing and then on LISA and KnowledgeWorks, in a Project where rules decide and a language model only translates and explains. It's the other way around from Chapter 3.22, where a model answers and a knowledge base checks it. Requires Chapters 1.29, 2.14, 3.18 and 3.22.

Epigraph: a whole exchange, not shortened, as Goodreads gives it for Starman Jones; it's checked against the book with all the others. It's about the difference between a rule and who gets to apply it. Code examples take their names from the same novel (STYLE.md, Section 4): the Asgard, Eldreth, and her spider puppy, Chipsie, all to be confirmed against the book.

Tested on 2026-12-25 with a prototype in Common Lisp, in SBCL 2.6.11 and, except for the parts that use LISA, Clozure CL 1.13: a production system of 236 lines with two matchers, one that starts again after every change and one that remembers, and twelve rules for fitting out a ship. Both matchers fire the same rules in the same order, and end with the same facts, through 1,800 random changes to 150 orders. With 80 passengers and 80 animals, adding one more crate takes 633,631 attempts to match a condition starting again, and 1,132 remembering.

LISA is maintained: version 4.1.0 (MIT) is in the Quicklisp dist of 2026-11-29, and loads and runs in SBCL 2.6.11. The same rules on LISA work out the same needs as the prototype after each of 600 random changes, once two things were allowed for, both of which readers will run into. In LISA, a conclusion with two reasons is withdrawn as soon as either one goes, so "there's a keeper while there are animals" can't be a LOGICAL rule. And outside of a rule, ASSERT takes a variable in a slot to be a symbol, unless it's inside of a form. Test both again when drafting, and show the workaround. The first one isn't being reported to LISA's developer, by the Phoeron's decision.

LISA comes with a diagnostic agent of its own, where a language model turns a clinician's words into facts for an expanded MYCIN rule base, so the design of this Project has been arrived at independently, by the engine's own author. Credit it, and build something else.

Not tested: anything with KnowledgeWorks, which needs the author's LispWorks; and anything with a language model, so nothing here says yet how well the experiment in Stage 8 comes out. The gate of Stage 7 was tested on proposals written by hand. -->

In 1980, Digital Equipment Corporation gave a program a job that its own people found hard to do without mistakes.  A VAX wasn't a box that you bought; it was an order for parts, and somebody had to work out what the customer had left out, which cabinet each part went in, and whether any of it could be plugged into the rest.  The program that took this over, called R1 by the people who wrote it and XCON by the people who paid for it, didn't have a plan, or a search, or anything that you could point to as the algorithm.  It had rules, each one a small piece of what an expert knew, and whichever one applied was the one that ran.

That's a **production system**: a working memory of facts, a set of rules that say what to do when certain facts are there, and a cycle that finds the rules that are ready, picks one, and does what it says.  You've already written rules that reason forward from facts, in Datalog, and rules that reason backward from a question, in Prolog.  These are different because they *act*.  They can change their minds, take a fact away, and depend on what order things happen in, which makes them as useful as they are dangerous.

In this chapter you'll build one, from the matcher up, and find out why the obvious way of doing it is hundreds of times too slow.  Then you'll use an industrial-strength one to fit out a starship from an order in plain English.  A language model reads the order.  It doesn't get to decide anything.

This chapter contains:

* Case Study 3.23.1: Ten Thousand Rules
* Project 3.23.2: Fitting Out the *Asgard*
* Example Implementation 3.23.3
* Extra Credit Project 3.23.4: Letting the Model Read the Manual

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the engine of Stages 1 to 3 is portable; the open-source variant uses SBCL with LISA, and the commercial variant uses LispWorks Enterprise 8.1 with KnowledgeWorks, with transcripts from LispWorks. Transcripts that include a language model's output follow whatever Chapter 3.22 decides. -->

## Case Study 3.23.1

**Ten Thousand Rules**

<!-- To check against the primary sources when drafting: McDermott, "R1: A Rule-Based Configurer of Computer Systems" (Artificial Intelligence 19, 1982); Bachant and McDermott, "R1 Revisited: Four Years in the Trenches" (AI Magazine 5(3), 1984); Soloway, Bachant and Jensen, "Assessing the Maintainability of XCON-in-RIME" (AAAI-87), whose abstract gives 6,200 rules, half of them changing every year; and Barker et al. (Communications of the ACM, 1989), cited by Wikipedia for 10,129 rules and savings of tens of millions of dollars a year. R1's first technical report says that it was written in OPS4, and later accounts say OPS5. -->

* The problem: an order with thousands of possible parts, incomplete by the time it arrives, where a mistake is only found when the customer opens the crate
* R1, from Carnegie Mellon, and what it did that a conventional program hadn't managed: it was never finished, and it was useful anyway, because you could add what it didn't know one rule at a time
* What it cost: 700 rules became 6,200, and half of them changed every year.  Why rules that are simple one by one aren't simple together, and RIME, the language that Digital made to get the structure back.
* The ideas behind it: Newell and Simon's production systems as a model of how people think, the OPS languages, and Forgy's **Rete** algorithm (1982), which made large sets of rules practical
* How a production system differs from the logic programming of Chapters 2.14 and 3.18: it acts instead of answering, order matters, facts can be withdrawn, and it never goes back to try something else
* Where they are today: business rules engines, for pricing, insurance, benefits and compliance, where the rules have to be read, changed and signed off by people who don't program
* Open source, in Lisp: **LISA** (MIT), by David E. Young, with Rete, CLOS objects as facts, and logical dependencies.  Third-party: **CLIPS**, from NASA, whose syntax still looks like Lisp, though it was written in C, and **Drools** (licences checked when drafting).
* Commercial, in Lisp: **KnowledgeWorks** (part of LispWorks Enterprise; licensed per user), with forward and backward chaining in the same program, and contexts and conflict resolution that you can define yourself
* An old question worth asking again: can a network and a set of rules be parts of one system?  Touretzky and Hinton's "A Distributed Connectionist Production System" (*Cognitive Science* 12, 1988) ran production rules on a neural network.  Sumers, Yao, Narasimhan and Griffiths' "Cognitive Architectures for Language Agents" (arXiv:2309.02427, whose third version is the camera-ready one for *Transactions on Machine Learning Research*) goes back to the same literature to organize agents built on language models.
* In the first person, for the second half: where expertise matters, which is in deciding what the parts of a system are allowed to do.  I've found that reading the old papers is less useful for their answers than for how they divided up the problem.  This one's division is worth testing: let the model do the reading, let the rules do the deciding, and measure whether that's any better than letting the model do both.

## Project 3.23.2

**Fitting Out the *Asgard***

An order comes in for passengers, animals and freight.  Your program works out what it needs and hasn't asked for, finds a place on the ship for everything, and says plainly what can't be done, and why.

### Requirements

* Keeps facts in a working memory, and rules that match them, act on them, and fire in an order that you can predict
* Completes an order: cages for animals, power for the large cages, somebody to look after them all, and air for everybody, including whoever it just added
* Puts every item in a hold that takes its kind and has room for it, and everybody in a cabin
* Reports what couldn't be placed, instead of leaving it out
* Changes along with the order: when an animal is taken off, its cage goes with it, the room is given back, and nothing else is disturbed
* Explains any conclusion, back to the words of the order
* Takes an order in plain English, through a language model that can only propose facts, and never lets it add a rule, a hold, or a conclusion
* Is measured on a set of orders with known answers, against a language model doing the whole job by itself
* Comes in two variants at the same level: one built on LISA, and one built on KnowledgeWorks

### Tools

* Any Common Lisp, for the engine of Stages 1 to 3, with FiveAM for the tests
* Open-source variant: SBCL with Quicklisp, ocicl or Ultralisp, and **LISA**
* Commercial variant: **LispWorks Enterprise 8.1** with **KnowledgeWorks**, with transcripts from LispWorks
* The way of calling a language model that you set up in Chapter 3.22, local or hosted

### Building It

#### Stage 1: Facts, Rules and a Match

* A fact as a list with a type and slots, and a pattern with variables in it (pointing back to Chapters 1.29 and 2.14)
* A rule as a list of conditions and a function, and the one thing that Datalog didn't let you do in a function
* Conditions that must *not* hold, and tests in plain Lisp

#### Stage 2: The Cycle

* Match, choose, act, and start again
* Choosing: priority first, then whichever rule knows the newest facts, and never the same rule on the same facts twice
* The first few rules of the *Asgard*, and a trace of what fired
* Counting how many times the engine tries to match a condition, and what happens to that number with twice as many passengers

#### Stage 3: Remembering

* Almost nothing changes between one cycle and the next, so why look at everything again?
* Keeping every partial match, and passing only what changed through them: the idea at the heart of Rete
* Conditions that must not hold, which are the hard part, because a new fact can take a match away
* Testing it against Stage 2: the same rules, in the same order, through thousands of random changes
* What it costs, which is memory, and when it isn't worth it: small sets of rules, and facts that all change at once
* What a full Rete does that yours doesn't: sharing the conditions that rules have in common

#### Stage 4: Fitting Out the Ship

* The same rules in LISA, and in KnowledgeWorks: templates, classes, salience and priority
* What the order left out, then where it goes, then what can't be done, and three ways to keep those apart: priorities, contexts, and a fact that says what step you're on, as R1 did
* Checking the engine that you wrote against the one that you installed

#### Stage 5: Changing Your Mind

* Taking the horse off the order, and everything that was only there because of the horse
* Conclusions that last only as long as their reasons (LISA and KnowledgeWorks both call this `logical`)
* What that can't do for you: a hold that had room taken from it doesn't get it back by itself, so you'll write the rule that unloads it
* Something with two reasons, such as the keeper, and how each engine treats it

#### Stage 6: Why?

* Keeping the reasons with the conclusions, and printing them back to the order
* Explaining what *didn't* happen: which condition a rule was still waiting for
* A crate that would have fit if another one had been loaded first.  Rules commit, and don't go back; when that isn't good enough, you want Chapter 3.16 or 3.21.

#### Stage 7: The Clerk

* A language model that reads the order and writes facts, and has no other way to touch the program
* The gate: only the kinds of facts that an order can hold, only the slots that they have, only values of the right type, and only names and numbers that appear in the order
* What still gets through: a real number attached to the wrong animal.  Showing the facts to whoever sent the order, before anything is decided from them.
* Turning the reasons from Stage 6 into a reply in plain English, with the original facts beside it

#### Stage 8: Is It Any Better?

* A set of orders with answers that you've worked out by hand, including some that can't be filled, some that leave things out, and some that try to talk the clerk into something
* Three ways of doing it: the model alone, the model with the rules written in its prompt, and the model as the clerk
* Counting wrong decisions, orders refused at the gate, and whether you get the same answer twice
* Deciding beforehand what result would change your mind, and reporting it whichever way it goes

## Example Implementation 3.23.3

*To be written with the chapter.*

## Extra Credit Project 3.23.4

**Letting the Model Read the Manual**

* The goal: to get past the problem that made XCON expensive, which was writing the rules down and keeping them up to date
* Asking a language model to turn a page of the ship's loading manual into rules, as lists, in the language that your engine already reads
* Treating them like code from a stranger: read them, check that they only use facts that exist, and never evaluate an action that you haven't looked at
* Running the old rules and the new ones over the same orders, and showing a person every order whose answer changed
* Rules that contradict each other, rules that can never fire, and pairs that go around in circles
* What's left for you to do, and whether it's less than writing the rules yourself

<ul class="pager">
  <li class="previous"><a href="/book/3-22-00-ai/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-24-00-gaming/">Next &raquo;</a><li>
</ul>
