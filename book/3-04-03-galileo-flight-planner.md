<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-04-00-gui/">Cross-Platform Desktop Applications</a></li>
  <li class="active">The Galileo Flight Planner</li>
</ol>

## Example Implementation 3.4.3

# The Galileo Flight Planner

<!-- Line counts measured on 2026-12-31, from the projects as they stand at the end of Extra Credit Project 3.4.4, blank lines and comments included.  The comparison with IUP, libui-ng and CAPI comes from the sources listed in Case Study 3.4.1, and libui-ng's controls from the uiNew functions in its ui.h. -->

The finished Project is two systems, and the line between them is the most important design decision in it.  `flight-planner` is the application: a core of about 220 lines, which knows the physics of the trip and the format of a plan and nothing about windows, and a window of about 190, written once against Galileo's front end.  `galileo` is the library: a front end and protocol of about 660 lines, and a backend for each platform, from about 470 lines for GTK4 to about 730 for Win32.  The application never mentions a platform, and the front end never calls one.

### The Front End

The front end is CLOS objects that remember their own state, as CAPI's are, so an interface can be built and changed before it's ever shown, and tested without being shown at all.  `display` gives every element a native counterpart, outside in, in the event loop's thread; `call-in-event-loop` lets the REPL reach that thread and wait for an answer; and every callback goes through `invoke-callback`, so that an error in the application is reported instead of unwinding through the platform's own code.  The layout engine is the one part of the front end that only some backends use: GTK arranges its own boxes, while Win32, Cocoa and the terminal leave every pane to the front end.

### The Protocol

The protocol is about two dozen generic functions, each specialized on a backend's class, and it's where every disagreement between the platforms is settled: native counterparts are made parents first; text is read from the screen once an element is shown; a pane's size and place are in pixels, with *y* going down; text is drawn from the top left of its first character; there's one colour, for lines, fills and text alike; an output pane's background is white; a dialog's answer always arrives at a callback; and a menu item's accelerator is a letter, to which each backend adds its platform's own modifier.  The null backend implements all of it, without a screen, which is what lets the planner's window be tested from start to finish, through its menus and its file dialogs.

### The Backends

Each backend is Lisp that calls one platform through CFFI, and each shows a different side of the problem.  The GTK4 backend is the shortest, since GTK does the most: it arranges its own boxes, owns its event loop, and builds menus from a model; Galileo only has to translate.  The Win32 backend is the longest, since Win32 does the least: it registers its own window classes, routes every message through Lisp window procedures, places every pane, makes and deletes pens and brushes, and even asks for the modern look of its own controls.  The Cocoa backend sits between them: it defines Objective-C classes at run time, flips its views so that *y* goes down, and moves About and Quit to where a Mac user expects them.

### The CAPI Version

The CAPI version of the window is about 160 lines, against Galileo's 190, and made of the same parts, which is the strongest evidence that the architecture works: a program written for one could be moved to the other mostly by renaming.  Where they differ, CAPI's toolkit is far larger, with titled panes, a grid layout, and kinds of pane that Galileo doesn't have yet.

### Compared with IUP, libui-ng and CAPI

| | Galileo | IUP | libui-ng | CAPI |
|---|---|---|---|---|
| Licence | MIT | MIT | MIT | Commercial |
| Native on | Linux (GTK4), Windows (Win32), macOS (Cocoa) | Linux (GTK), Windows (Win32), older Unix (Motif) | Linux (GTK 3), Windows (Win32), macOS (Cocoa) | Linux (GTK), Windows (Win32), macOS (Cocoa) |
| Controls | Labels, buttons, text fields, an output pane, menus, message and file dialogs | Many, from buttons to trees, with more in add-on libraries | About thirty, from buttons to a table, date pickers and colour buttons | Many, including lists, trees, tabs and an editor |
| Drawing | One protocol over Cairo, GDI and Core Graphics | Tecgraf's CD library, or OpenGL | A drawing interface of its own, in an area control | Graphics Ports |
| Written in | Lisp, through CFFI | C, scriptable from Lua | C | Lisp, in LispWorks |
| To build and ship | Lisp only, with GTK4 installed on Linux | A C library for each platform | A C library for each platform, built with Meson | LispWorks Delivery |
| Extended with | New classes and methods, in Lisp | C | C | New classes, in Lisp; no new host libraries |

### Suggestions for Improving It

* **More kinds of pane.**  A check box, a list, a choice of several options, and a multi-line text field would cover most small applications.  Each is a class in the front end, and a few methods in each backend; start with the null backend, so that the tests come first.
* **Titled panes, and a grid layout.**  The planner's labels and fields don't line up, on any platform.  CAPI has titles that belong to the panes, and a grid layout, which can line them up; the front end's layout engine can do the same for Win32, Cocoa and the terminal, and GTK4 has a grid of its own.
* **Keyboard navigation on Windows.**  Win32 only moves the focus between controls with Tab if the message loop passes each message to `IsDialogMessageW` first, which the backend doesn't yet.
* **High resolution displays.**  Win32 draws everything at 96 dots per inch unless a program declares that it's aware of the display's real resolution, and then scales its own sizes; GTK and Cocoa scale for you.
* **Accessibility.**  Every platform has an accessibility interface, which screen readers use to describe an application to someone who can't see it.  Native controls support it already, but an output pane's drawing is invisible to it, so the chart needs a description of its own.
* **Undo, and printing.**  An application that people rely on lets them undo a change to the plan, and print the chart, which on each platform goes through its own print dialog.
* **A modern file dialog on Windows.**  `GetOpenFileNameW` is the old dialog; Windows Vista and later have a newer one, through a COM interface, `IFileOpenDialog`.
* **An installer for each platform,** with an icon, as described at the end of Stage 9.

<ul class="pager">
  <li class="previous"><a href="/book/3-04-02-native-interface-layer/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-04-terminal-interface/">Next &raquo;</a><li>
</ul>
