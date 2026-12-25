<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Game Development</li>
</ol>

## Chapter 3.9

# Game Development

> "For modern man one of the most troubling aspects of eternity lies in getting used to the slippery quality of time."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). Screenshots follow STYLE.md, Section 5 (decided on 2026-12-25): each stage of a game as it grows, 2D and 3D alike. The Project is only a 3D game so far. The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

**Revision Note:** *Chapter 2.28 already includes an FFI library for the Oculus Rift, so this chapter can focus on integration into a Lisp game engine.*

Game development is a highly competitive industry; there are a lot of development platforms and technology-stacks available for the would-be game developer, and all of them have their own particular strengths and advantages.  If you want an out of the box solution, and are working with 3D artists to create your assets, you will get everything you need with popular frameworks such as the Unreal Engine, or Unity3D; but creating a commercial platformer is not the only reason developers get into game development.  Sometimes, you just want to create something for yourself and your friends---and you want the satisfaction of knowing you did it your own way.

Game development in Lisp has many options, and offers the unique strength that you can program everything---even the graphics and audio.  You don't need to work with a team of asset creators and audio engineers, you can do everything yourself with pure Lisp code.  Naturally, game development on any platform is still a lot of work---but building a 3D platformer in 100% Lisp source code requires no more effort than a game built in Unity3D, and as a programmer, you may find the pure source code approach more intuitive.  That being said, Lisp doesn't stop you from working with a 3D artist to create your assets; you can adopt the approach that works best for you.

To create the immersive worlds of today's platformer games, you will have to start thinking in terms of spatial geometry and perspective.  The goal is not to programmatically recreate the material world from the atomic level up---the goal is to create the *effect* of the material world with adequate simulations, using physics and animation to create your scenes.  Game development is very math-heavy, but if you paid close attention in the preceding material from Part Two of this book, you'll have all the tools you need.

In this chapter, we will be modelling a basic 3+1n Spacetime, to get you thinking in terms of the environments you will be building for your games, and transforming objects within them over time; reviewing the available libraries in Quicklisp for 3D game development; and creating a couple simple games---first, programmatically with procedurally generated environments and assets, and second, using assets created with the open-source 3D artwork platform, Blender.  As an extra credit exercise, we will also be writing a bridge to the Oculus Rift VR headset, so that you can create fully immersive virtual reality games.

This chapter contains:

* Case Study 3.9.1: Commercial Games in Lisp
* Project 3.9.2: A 3D Game
* Example Implementation 3.9.3

## Case Study 3.9.1

**Commercial Games in Lisp**

* The problem: building and shipping a commercial game
* Kandria and Eternia: Pet Whisperer, commercial games built on the Trial engine
* Open source: Trial; cl-sdl2

## Project 3.9.2

**A 3D Game**

### Requirements

* A playable 3D game with input, physics and audio
* Assets imported from standard formats
* Shipped as a standalone binary

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: Trial, cl-sdl2, Harmony

### Building It

#### OpenGL and SDL from Lisp

#### Getting Started with Trial

#### Physics Modelling in Lisp

#### Importing 3D Assets

#### Procedurally Generated 3D Environments

#### Shipping the Game

## Example Implementation 3.9.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-08-00-graphics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-00-audio/">Next &raquo;</a><li>
</ul>
