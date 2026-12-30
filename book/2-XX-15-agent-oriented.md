<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.15 has been written as one file per exercise, starting at <code>2-15-00-agent-oriented.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Agent-Oriented Programming</li>
</ol>

## Chapter 2.15

# Agent-Oriented Programming

> "A committee is a life form with six or more legs and no brain."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Athene, Ishtar, Galahad, and the planet Secundus), the family relations used in Exercise 2.15.15, and the ship names in Exercise 2.15.20 (the Andy J is a guess),, have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Agents built on large language models are left to Chapter 3.22.  Exercises 2.15.1 to 2.15.19 are regular; 2.15.20 and 2.15.21 are Extra Credit, and build only on this chapter. -->

In 1993, Yoav Shoham proposed *agent-oriented programming* as a specialization of object-oriented programming.  An object has state and methods; an *agent* is an object whose state is described in mental terms, its *beliefs*, *capabilities* and *commitments*, and which acts on its own, in a loop of perceiving its world, deciding and acting, rather than only when a method is called.  Agents talk to each other with messages whose kinds are borrowed from speech, such as *inform*, *request* and *agree*, and a system of many agents can do together what none could alone.

This chapter builds agents from the parts of earlier chapters: CLOS from Chapter 2.5 for the agents themselves, threads and queues from Chapter 2.9 for agents that run at the same time and send each other messages, and rules from Chapter 2.14 for agents that reason about what they believe.  It covers the classic designs: reactive agents that map situations to actions, the *belief-desire-intention* (BDI) model that most agent languages follow, and multi-agent systems that share out work, as the *contract net* does, with bids.  Agents built on large language models are a different story, which Chapter 3.22 tells.

The examples come from *Time Enough for Love*, where Minerva, the computer that runs the planet Secundus, and her fellow computers look after Lazarus Long and his family.  The chapter's language is an `agent` form that describes an agent's beliefs and plans in one place, and checks at macroexpansion time that every plan's actions are ones the agent can perform, and that every goal it might adopt has a plan.

This chapter will cover:

* Agents as a paradigm: Shoham's agent-oriented programming as a specialization of object-oriented programming
* The agent loop: perceiving, deciding and acting
* Reactive agents, and the subsumption architecture
* Beliefs, desires and intentions (BDI): goals, plans, commitment and reconsideration
* Agent communication: performatives, messages and conversations
* Multi-agent systems: agents in threads, the contract net and blackboards
* Agents that reason with rules
* A small DSL for agents, with checks at macroexpansion time

## Exercise 2.15.1

**Agent-Oriented Programming**

The paradigm: objects with mental state that act on their own, after Shoham.

## Exercise 2.15.2

**Agents as Objects**

An agent class in CLOS, with beliefs, and a generic function for each step of its loop.

## Exercise 2.15.3

**The Agent Loop**

Perceiving an environment, deciding and acting, turn by turn.

## Exercise 2.15.4

**Reactive Agents**

Agents that map what they perceive straight to actions, with condition-action rules.

## Exercise 2.15.5

**Layers of Behaviour**

Brooks's subsumption architecture: simple behaviours in layers, where higher layers override lower ones.

## Exercise 2.15.6

**Beliefs**

A belief base, updated from what the agent perceives, and queried when it decides.

## Exercise 2.15.7

**Desires and Intentions**

Goals the agent could pursue, and the ones it commits to.

## Exercise 2.15.8

**Plans**

A library of plans, each for a goal, with a context in which it applies, and steps.

## Exercise 2.15.9

**Commitment and Reconsideration**

When an agent should keep to an intention, and when it should drop it.

## Exercise 2.15.10

**Speech Acts**

Messages with performatives, such as inform, request, agree and refuse, after KQML and FIPA-ACL.

## Exercise 2.15.11

**Agents in Threads**

Each agent in a thread of its own, with a mailbox, from Chapter 2.9.

## Exercise 2.15.12

**Conversations**

Protocols: a request, an agreement or a refusal, and a report of the result.

## Exercise 2.15.13

**The Contract Net**

Announcing a task, collecting bids, and awarding the contract.

## Exercise 2.15.14

**Blackboards**

Agents that cooperate through a shared space of facts, rather than messages.

## Exercise 2.15.15

**Agents That Reason**

Rules over an agent's beliefs, after Chapter 2.14, that derive what the agent concludes.

## Exercise 2.15.16

**A Language of Agents**

The `agent` form: beliefs, goals and plans in one place.

## Exercise 2.15.17

**Checking Agents**

Refusing plans with unknown actions, and goals with no plan, at macroexpansion time.

## Exercise 2.15.18

**Secundus**

A small multi-agent system: Minerva and her fellow computers sharing out the work of a household by contract net.

## Exercise 2.15.19

**What Agents Cost**

Emergent behaviour, debugging many threads of decision, and when an agent is just an object.

## Extra Credit Exercise 2.15.20

**Auctions**

Allocating a resource with an English auction, as a protocol between agents.

## Extra Credit Exercise 2.15.21

**Learning from Experience**

An agent that keeps track of which plans succeed, and prefers them.

<ul class="pager">
  <li class="previous"><a href="/book/2-14-21-explaining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-16-improved-text-adventure-engine/">Next &raquo;</a><li>
</ul>
