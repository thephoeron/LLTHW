<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Cryptography and Security</li>
</ol>

## Chapter 3.15

# Cryptography and Security

> TODO(epigraph): <em>Sixth Column</em>, Ch. 9, p. 113, "Any cipher can be broken".
> <footer>Robert A. Heinlein, <em>Sixth Column</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

The tools available in the ANSI Common Lisp standard for handling binary data and advanced mathematics, among other more-or-less hidden features of Common Lisp compilers, make it an ideal environment for implementing robust cryptographic utilities and secure software.  Naturally, cryptography is a highly specialized subject, and requires deep exploration to grok fully. No general purpose programming language is a magic bullet that allows a layperson to write cryptographic software without extensive training; but *if* you are interested in cryptographic security as a specialization, this chapter will---hopefully---at least point you in the right direction.

Most of the time, what breaks isn't the cipher.  It's a key that somebody could guess, a random number that wasn't random enough, or a message that was encrypted, but never checked to see whether it had been changed along the way.  Getting cryptography right mostly means taking your primitives from a library that other people have studied, and then being very careful about how you put them together.

In this chapter, you'll build a vault for your files, which encrypts them and detects any change to them, with a key that's derived from your password.  You'll review the mathematics that makes it work, and where to get cryptographically strong random numbers, before you put Ironclad's hashing, encryption and authentication to use, and follow the principles of secure coding throughout.  You'll finish with a look at post-quantum cryptography, and what changes once an attacker has one of the computers from Chapter 3.14.

This chapter contains:

* Case Study 3.15.1: Getting Cryptography Right
* Project 3.15.2: An Encrypted File Vault
* Example Implementation 3.15.3

## Case Study 3.15.1

**Getting Cryptography Right**

* The problem: protecting data in transit and at rest without rolling your own primitives
* Open source: Ironclad; cl+ssl

## Project 3.15.2

**An Encrypted File Vault**

### Requirements

* Encrypts and authenticates files
* Derives keys from passwords
* Follows secure coding principles

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Ironclad, cl+ssl

### Building It

#### The Math of Modern Cryptography

#### Cryptographically Strong Random Numbers

#### Ironclad: Hashing

#### Ironclad: Encryption

#### Ironclad: Authentication

#### Key Derivation

#### Secure Coding Principles

#### Post-Quantum Cryptography

## Example Implementation 3.15.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-14-00-quantum-computing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-16-00-state-space-search/">Next &raquo;</a><li>
</ul>
