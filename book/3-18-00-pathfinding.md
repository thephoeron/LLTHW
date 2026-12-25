<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Pathfinding: Routing on Real Roads</li>
</ol>

## Chapter 3.18

# Pathfinding: Routing on Real Roads

> "So you want to be an astrogator?"
> <footer>Robert A. Heinlein, <em>Starman Jones</em></footer>

<!-- Outline written on 2026-12-05 (STYLE.md, Section 9). Scope: pathfinding on road networks, built on Chapter 3.17, State-Space Search. Path queries in graph databases are left out by the Phoeron's decision; NPC pathfinding in the Chapter 3.9 game is the Extra Credit Project. -->

<!-- Epigraph to verify against the book: the line is attested for Starman Jones, chapter 2, by the citation for "astrogator" in the Historical Dictionary of Science Fiction (sfdictionary.com), but the speaker and the surrounding text have not been checked. Starman Jones is chosen because Max Jones's talent is finding the ship's way between the stars. Code examples take their names from Starman Jones (STYLE.md, Section 4), for example the Asgard, Halcyon and Garson's Planet; the names are confirmed against the book when the chapter is drafted. -->

Every time you ask your phone for directions, a computer searches a graph with millions of nodes and hands you an answer in well under a second.  The search itself is the same A\* you wrote in Chapter 3.17.  What makes it work on a whole continent is everything around the search: where the map comes from, how roads become a graph, what "shortest" actually means when there are speed limits and one-way streets, and how to do most of the work once, ahead of time, so that each question is cheap to answer.

In this chapter you'll build a router for real roads.  You'll download map data for a city from OpenStreetMap, turn it into a weighted graph, and find the shortest and fastest routes between any two points in it.  You'll start with Dijkstra's algorithm and A\*, then speed them up with bidirectional search, landmarks, and contraction hierarchies, the preprocessing trick that production routers use to answer continental queries in about a millisecond.  At the end you'll check your routes against a real routing engine.

This chapter contains:

* Case Study 3.18.1: Routing the World's Roads
* Project 3.18.2: A Road Router for OpenStreetMap Data
* Example Implementation 3.18.3
* Extra Credit Project 3.18.4: Pathfinding for Game Characters

## Case Study 3.18.1

**Routing the World's Roads**

* The problem: navigation apps, delivery and logistics fleets, ride-hailing and emergency services all need routes that are correct and fast to compute, on road networks with millions of junctions, answering many queries a second.
* Why plain A\* isn't enough at that scale, and how preprocessing changes the trade-off: contraction hierarchies (Geisberger et al., 2008) and multi-level Dijkstra answer continental queries quickly by doing most of the work before any query arrives.
* The data: OpenStreetMap, open map data under the Open Database License (ODbL), which requires attribution to OpenStreetMap and shares changes to the data under the same licence.  Extracts come as `.osm.pbf` files; Geofabrik stopped updating its `.osm.bz2` XML extracts at the end of 2024, so the Project fetches OSM XML for small areas from the Overpass API instead.
* Open source routers for OpenStreetMap data: **OSRM** (Simplified BSD; contraction hierarchies and multi-level Dijkstra); **GraphHopper** (Apache 2.0; Dijkstra, A\*, their bidirectional variants, and contraction hierarchies); **Valhalla** (MIT; tiled routing data and dynamic costing).
* Commercial routing services: **Google Maps Platform Routes API**, **HERE Routing**, and the **TomTom Routing API** (each pay-per-use under its vendor's terms), which add live traffic and their own map data.

## Project 3.18.2

**A Road Router for OpenStreetMap Data**

### Requirements

* Downloads the road network for a bounding box of OpenStreetMap data and builds a routable graph that respects one-way streets and access restrictions
* Snaps start and end coordinates to the nearest point on the road network
* Finds the shortest route by distance and the fastest route by travel time, for at least a car profile and a walking profile
* Routes with Dijkstra's algorithm, A\*, bidirectional search, A\* with landmarks (ALT), and contraction hierarchies, chosen by a keyword argument, reporting for each the nodes settled and the query time
* Returns the same route length from every algorithm, checked automatically against Dijkstra
* Honours simple turn restrictions from OpenStreetMap
* Writes each route as GeoJSON, with distance, travel time, and the OpenStreetMap attribution the ODbL requires
* Agrees, on a set of sample routes, with a reference router (OSRM or GraphHopper) to within the differences explained by their routing profiles

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The project is portable Common Lisp and runs unchanged on LispWorks.
* Open source: the HTTP client, XML parser and JSON library chosen in Chapter 3.11; **damn-fast-priority-queue** (MIT), as in Chapter 3.17
* Data: OpenStreetMap data (ODbL) from the Overpass API, for a city-sized bounding box (the public instance's usage policy is checked when drafting)
* For comparison: a public OSRM or GraphHopper demo server, or a local install of either

### Building It

#### Stage 1: Getting the Map

* The OpenStreetMap data model: nodes, ways, relations and tags
* Writing an Overpass query for the roads in a bounding box, and fetching it with the HTTP client from Chapter 3.11
* Caching the download, and what the ODbL asks of you when you use the data

#### Stage 2: From OSM XML to a Road Graph

* Parsing OSM XML with the XML parser from Chapter 3.11
* Which `highway` tags are routable, and how `oneway`, `access` and `maxspeed` change the graph
* Splitting ways into edges at junctions, and storing the graph in vectors and hash tables (pointing back to Chapter 1.7, Chapter 1.14, and graphs in Exercise 1.5.14)

#### Stage 3: Costs and Profiles

* Distance on the Earth's surface with the haversine formula (pointing back to trigonometry in Exercise 1.6.15)
* Travel time from `maxspeed`, or from default speeds for each kind of road
* Routing profiles for driving and walking, as data rather than code

#### Stage 4: Snapping Points to Roads

* Finding the nearest road to a coordinate
* A spatial index, a grid or a k-d tree, so that snapping doesn't scan every node (pointing back to binary trees in Exercises 1.5.11 and 1.5.12)

#### Stage 5: Dijkstra and A\*

* Dijkstra's algorithm as the best-first search of Chapter 3.17, ordered by the cost of the path so far, on a weighted graph
* A\* with great-circle distance as the heuristic, and why it stays admissible for travel time only when divided by the fastest speed in the profile
* Measuring nodes settled and query time across short, medium and long routes

#### Stage 6: Bidirectional Search and Landmarks

* Searching from both ends at once, and the stopping condition that keeps the result shortest
* ALT: choosing landmarks, precomputing distances to them, and using the triangle inequality as a better heuristic (Goldberg and Harrelson, 2005)

#### Stage 7: Contraction Hierarchies

* Ordering nodes by importance, contracting them, and adding shortcut edges
* The bidirectional upward search, and unpacking shortcuts back into roads
* The cost of preprocessing against the speed of queries, and why production routers pay it

#### Stage 8: Turn Restrictions

* Reading `restriction` relations from OpenStreetMap
* Handling simple no-turn restrictions in the search, and why production routers move to an edge-based graph for the general case

#### Stage 9: Results You Can See

* Writing routes as GeoJSON with the JSON library from Chapter 3.11, and viewing them in any map viewer that reads GeoJSON
* Comparing routes, distances and times with OSRM or GraphHopper, and explaining the differences

## Example Implementation 3.18.3

*To be written with the chapter.*

## Extra Credit Project 3.18.4

**Pathfinding for Game Characters**

* Returning to the game from Chapter 3.9 to give its characters somewhere to go
* Grids and navigation meshes as search graphs, with the heuristics that suit each (for example, octile distance on an eight-way grid)
* Smoothing paths so that characters don't walk in zigzags
* Budgeting search time per frame, sharing work between many characters, and replanning when the world changes
* Jump point search on uniform-cost grids (Harabor and Grastien, 2011) as reading, or as a further challenge

<ul class="pager">
  <li class="previous"><a href="/book/3-17-00-state-space-search/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-19-00-logic-programming/">Next &raquo;</a><li>
</ul>
